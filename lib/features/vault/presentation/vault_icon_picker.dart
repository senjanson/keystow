import 'dart:async';
import 'dart:io' show File, Platform;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/layout/duo_layout.dart';
import '../../../core/security/auto_lock_hold.dart';
import '../../../core/theme/field_tap_target.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/screen_adapter.dart';
import '../../../core/theme/keys/key_palette.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/line_break.dart';
import '../data/brand_icons.dart';
import '../data/icon_storage.dart';
import '../domain/vault_item_model.dart';
import 'icon_crop_dialog.dart';
import 'widgets/vault_item_icon.dart';

class IconPickResult {
  final VaultIconType iconType;
  final String? iconValue;

  const IconPickResult({required this.iconType, this.iconValue});
}

/// [itemId] 只用来取条目的颜色，新条目不传。
Future<IconPickResult?> showIconPicker(
  BuildContext context, {
  required VaultIconType currentType,
  required String? currentValue,
  String? itemId,
}) {
  // 弹层里的 MediaQuery 去掉了顶部安全区，要在打开前取，否则面板会压到状态栏
  final topInset = MediaQuery.viewPaddingOf(context).top;
  return showModalBottomSheet<IconPickResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.skin.scrim,
    elevation: 0,
    builder: (_) => _IconPickerSheet(
      currentType: currentType,
      currentValue: currentValue,
      itemId: itemId,
      topInset: topInset,
    ),
  );
}

enum _Tab { brands, upload }

class _IconPickerSheet extends StatefulWidget {
  final VaultIconType currentType;
  final String? currentValue;
  final String? itemId;
  final double topInset;

  const _IconPickerSheet({
    required this.currentType,
    required this.currentValue,
    required this.itemId,
    required this.topInset,
  });

  @override
  State<_IconPickerSheet> createState() => _IconPickerSheetState();
}

class _IconPickerSheetState extends State<_IconPickerSheet> {
  late _Tab _tab;
  final _searchCtrl = TextEditingController();

  /// 键盘弹出时搜索框会换位置，靠它保住焦点
  final _searchKey = GlobalKey();
  String _query = '';
  bool _uploading = false;
  bool _picking = false;

  // pending selection（可在按 Done 时一次性提交）
  late VaultIconType _pendingType;
  late String? _pendingValue;

  // 本次打开期间存到磁盘的图标。文件名只有通过 Done 的返回值才会进入条目，
  // 所以这里面除了被选中的那个，都不可能被任何条目引用，关闭时可以放心删。
  final _savedThisSession = <String>{};
  String? _committedFilename;

  @override
  void initState() {
    super.initState();
    _tab =
        widget.currentType == VaultIconType.custom ? _Tab.upload : _Tab.brands;
    _pendingType = widget.currentType;
    _pendingValue = widget.currentValue;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    for (final filename in _savedThisSession) {
      if (filename != _committedFilename) {
        IconStorage.delete(filename).ignore();
      }
    }
    super.dispose();
  }

  List<BrandIconInfo> _filteredFor(AppLocalizations loc) {
    if (_query.isEmpty) return kBrandIcons;
    final q = _query.toLowerCase();
    return kBrandIcons
        .where((b) =>
            b.matches(q) ||
            // 韩文、日文文案里插了看不见的断行控制符，去掉才能和输入比较
            stripLineBreakHints(_brandCategoryLabel(loc, b.category))
                .toLowerCase()
                .contains(q))
        .toList();
  }

  String _brandCategoryLabel(AppLocalizations loc, BrandCategory cat) =>
      switch (cat) {
        BrandCategory.popular => loc.brandCatPopular,
        BrandCategory.cnSocial => loc.brandCatCnSocial,
        BrandCategory.cnShopping => loc.brandCatCnShopping,
        BrandCategory.cnFinance => loc.brandCatCnFinance,
        BrandCategory.globalTech => loc.brandCatGlobalTech,
        BrandCategory.globalSocial => loc.brandCatGlobalSocial,
        BrandCategory.globalFinance => loc.brandCatGlobalFinance,
        BrandCategory.globalShopping => loc.brandCatGlobalShopping,
        BrandCategory.globalMedia => loc.brandCatGlobalMedia,
        BrandCategory.travel => loc.brandCatTravel,
        BrandCategory.food => loc.brandCatFood,
        BrandCategory.cloud => loc.brandCatCloud,
        BrandCategory.email => loc.brandCatEmail,
        BrandCategory.gaming => loc.brandCatGaming,
        BrandCategory.security => loc.brandCatSecurity,
      };

  Future<void> _pickFromGallery() async {
    // 相册打开前连点第二下，原生层会报错（already_active），弹出“上传失败”
    if (_picking) return;
    _picking = true;
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    String? pickedPath;
    String? croppedPath;
    try {
      final picked = await AutoLockHold.during(
        () => ImagePicker().pickImage(source: ImageSource.gallery),
      );
      pickedPath = picked?.path;
      if (picked == null || !mounted) return;

      var readBytes = picked.readAsBytes;
      // image_cropper 没有电脑版，用自己的裁剪窗
      if (ScreenAdapter.isDesktop) {
        final original = await picked.readAsBytes();
        if (!mounted) return;
        final cropped = await showIconCropDialog(context, original);
        if (cropped == null || !mounted) return;
        readBytes = () async => cropped;
      } else {
        final cropped = await AutoLockHold.during(
          () => ImageCropper().cropImage(
            sourcePath: picked.path,
            // 最终只存 256x256。不限的话裁出来还是原图分辨率，saveImage 在界面线程
            // 解码几千万像素的图会卡住好几秒，低内存设备可能被系统杀掉
            maxWidth: 1024,
            maxHeight: 1024,
            aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
            // 默认是 JPEG，透明背景会变成实色
            compressFormat: ImageCompressFormat.png,
            uiSettings: [
              // TOCropViewController 没有颜色参数，iOS 裁剪页固定是系统深色界面
              IOSUiSettings(
                title: loc.vaultIconCropTitle,
                aspectRatioLockEnabled: true,
                aspectRatioPickerButtonHidden: true,
                rotateButtonsHidden: true,
                resetButtonHidden: true,
              ),
              AndroidUiSettings(
                toolbarTitle: loc.vaultIconCropTitle,
                lockAspectRatio: true,
                hideBottomControls: false,
                // 工具栏、背景、控件跟皮肤；状态栏和导航栏图标随明暗切换
                toolbarColor: skin.bg,
                toolbarWidgetColor: skin.textPrimary,
                backgroundColor: skin.bg,
                activeControlsWidgetColor: skin.accent,
                statusBarLight: !skin.isDark,
                navBarLight: !skin.isDark,
              ),
            ],
          ),
        );
        croppedPath = cropped?.path;
        if (cropped == null || !mounted) return;
        readBytes = cropped.readAsBytes;
      }

      setState(() => _uploading = true);
      final bytes = await readBytes();
      final filename = '${DateTime.now().millisecondsSinceEpoch}.png';
      _savedThisSession.add(filename);
      await IconStorage.saveImage(Uint8List.fromList(bytes), filename);
      if (mounted) {
        setState(() {
          _pendingType = VaultIconType.custom;
          _pendingValue = filename;
        });
      } else {
        // 保存期间弹窗已关闭，dispose 时文件还没写完，这里补删
        IconStorage.delete(filename).ignore();
      }
    } catch (e) {
      debugPrint('Icon pick failed: $e');
      if (mounted) {
        // PlatformException 的 toString 带整段原生堆栈，不适合展示
        final detail =
            e is PlatformException ? (e.message ?? e.code) : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.vaultIconUploadError(detail))),
        );
      }
    } finally {
      _picking = false;
      _deleteTempFile(pickedPath);
      _deleteTempFile(croppedPath);
      if (mounted) setState(() => _uploading = false);
    }
  }

  /// 删 image_picker / image_cropper 留下的临时副本。
  ///
  /// 只在移动端删：桌面端（本项目有 macOS）的 picker 返回的是用户的原文件。
  void _deleteTempFile(String? path) {
    if (path == null || !(Platform.isIOS || Platform.isAndroid)) return;
    File(path).delete().ignore();
  }

  void _done() {
    if (_pendingType == VaultIconType.custom) {
      _committedFilename = _pendingValue;
    }
    Navigator.pop(
      context,
      IconPickResult(iconType: _pendingType, iconValue: _pendingValue),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final mq = MediaQuery.of(context);
    final skin = context.skin;
    final keyboardUp = mq.viewInsets.bottom > 0;

    final currentIcon = _CurrentIconCard(
      type: _pendingType,
      value: _pendingValue,
      itemId: widget.itemId,
      onReset: () => setState(() {
        _pendingType = VaultIconType.auto;
        _pendingValue = null;
      }),
    );
    final search = _SearchField(
      key: _searchKey,
      controller: _searchCtrl,
      onChanged: (v) => setState(() => _query = v.trim()),
    );

    /// [short]：只有四百多高，当前图标跟着列表一起滚
    Widget content({bool short = false}) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(kHPadding, 18, kHPadding, 0),
              child: _TopBar(
                onCancel: () => Navigator.pop(context),
                onDone: _done,
              ),
            ),

            // 键盘弹起时收起当前图标，把地方让给搜索结果
            if (keyboardUp || short)
              const SizedBox.shrink()
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(kHPadding, 16, kHPadding, 0),
                child: currentIcon,
              ),

            Padding(
              padding: const EdgeInsets.fromLTRB(kHPadding, 12, kHPadding, 0),
              child: KeySegmented<_Tab>(
                options: [
                  (_Tab.brands, loc.vaultIconTabBrands),
                  (_Tab.upload, loc.vaultIconTabUpload),
                ],
                value: _tab,
                onChanged: (t) => setState(() => _tab = t),
              ),
            ),

            // 搜索框（仅品牌页签显示）
            if (_tab == _Tab.brands)
              Padding(
                padding: const EdgeInsets.fromLTRB(kHPadding, 10, kHPadding, 0),
                child: search,
              ),

            const SizedBox(height: 6),
            Expanded(
              child: _tab == _Tab.brands
                  ? _buildBrandsTab(loc, short ? currentIcon : null)
                  : _buildUploadTab(loc, short ? currentIcon : null),
            ),
          ],
        );

    if (DuoLayout.of(context).isDuo) {
      // 只占一页，键盘弹出时由外壳让开
      return KeySheet(
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 734,
          child: LayoutBuilder(
            builder: (context, c) =>
                keyboardUp && c.maxHeight < 420 && _tab == _Tab.brands
                    // 矮屏又弹出键盘：只留搜索框、完成和结果
                    ? Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: Row(
                              children: [
                                Expanded(child: search),
                                const SizedBox(width: 8),
                                _DoneButton(onDone: _done),
                              ],
                            ),
                          ),
                          Expanded(child: _buildBrandsTab(loc, null)),
                        ],
                      )
                    : content(short: c.maxHeight < 480),
          ),
        ),
      );
    }

    return Container(
      height: mq.size.height - math.max(widget.topInset, 20) - 12,
      decoration: BoxDecoration(
        color: skin.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
      ),
      child: content(),
    );
  }

  /// 弹层底下还要让出多少。Duo 上外壳已经让过了
  double _bottomInset(BuildContext context) {
    if (DuoLayout.of(context).isDuo) return 0;
    final mq = MediaQuery.of(context);
    return math.max(mq.viewInsets.bottom, mq.viewPadding.bottom);
  }

  /// [header] 跟着列表一起滚
  Widget _buildBrandsTab(AppLocalizations loc, Widget? header) {
    final filtered = _filteredFor(loc);
    final skin = context.skin;
    // 弹层不会跟着键盘缩短，底部要自己让出键盘的高度
    final bottom = _bottomInset(context);
    final Map<BrandCategory, List<BrandIconInfo>> grouped = {};
    for (final b in filtered) {
      grouped.putIfAbsent(b.category, () => []).add(b);
    }

    if (filtered.isEmpty) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(kHPadding, 40, kHPadding, bottom + 24),
        child: Center(
          child: Text(
            loc.vaultIconNoMatch,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: skin.textTertiary,
            ),
          ),
        ),
      );
    }

    // 按 kBrandIconCategoryOrder 顺序输出（避免 Map 迭代顺序依赖插入顺序导致
    // 搜索结果分组顺序看起来乱）
    final orderedCategories = [
      for (final c in kBrandIconCategoryOrder)
        if (grouped.containsKey(c)) c,
    ];

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(bottom: bottom + 24),
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(kHPadding, 6, kHPadding, 0),
            child: header,
          ),
        for (final cat in orderedCategories) ...[
          GlassSectionTitle(label: _brandCategoryLabel(loc, cat)),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: kHPadding),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 12,
              mainAxisExtent: 62,
            ),
            itemCount: grouped[cat]!.length,
            itemBuilder: (_, i) {
              final brand = grouped[cat]![i];
              final selected = _pendingType == VaultIconType.preset &&
                  _pendingValue == brand.key;
              return _BrandCell(
                brand: brand,
                selected: selected,
                onTap: () => setState(() {
                  _pendingType = VaultIconType.preset;
                  _pendingValue = brand.key;
                }),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildUploadTab(AppLocalizations loc, Widget? header) {
    final skin = context.skin;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          kHPadding,
          24,
          kHPadding,
          (DuoLayout.of(context).isDuo
                  ? 0
                  : MediaQuery.viewPaddingOf(context).bottom) +
              24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (header != null) ...[header, const SizedBox(height: 24)],
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: skin.fillSubtle,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                Icons.photo_library_outlined,
                size: 36,
                color: skin.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            FitTitle(
              loc.vaultIconPickFromGallery,
              textAlign: TextAlign.center,
              style: context.appTitle(22, color: skin.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              loc.vaultIconAutoCrop,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: skin.textTertiary,
              ),
            ),
            const SizedBox(height: 24),
            // 处理图片时只留转圈，避免重复点
            _uploading
                ? SizedBox(
                    height: 56,
                    child: Center(
                      child: SizedBox.square(
                        dimension: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: skin.textPrimary,
                        ),
                      ),
                    ),
                  )
                : Semantics(
                    container: true,
                    child: KeyButton(
                      label: loc.vaultIconSelectButton,
                      style: KeyButtonStyle.accent,
                      leading: const Icon(Icons.photo_outlined),
                      onPressed: _pickFromGallery,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

/// 取消、标题、完成
class _TopBar extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback onDone;
  const _TopBar({required this.onCancel, required this.onDone});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return Row(
      children: [
        GlassPill(
          onTap: onCancel,
          child: _PillLabel(loc.commonCancel, skin.textPrimary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                loc.vaultIconTitle,
                maxLines: 1,
                style: context.appTitle(18, color: skin.textPrimary),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _DoneButton(onDone: onDone),
      ],
    );
  }
}

class _DoneButton extends StatelessWidget {
  final VoidCallback onDone;
  const _DoneButton({required this.onDone});

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GlassPill(
      onTap: onDone,
      color: skin.strongFill,
      child: _PillLabel(
        AppLocalizations.of(context).commonDone,
        skin.onStrongFill,
      ),
    );
  }
}

/// 药丸里的一行字，太长时缩小。
class _PillLabel extends StatelessWidget {
  final String text;
  final Color color;
  const _PillLabel(this.text, this.color);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 96),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      );
}

/// 当前选中的图标，底色就是保存后条目色块的颜色。
class _CurrentIconCard extends StatelessWidget {
  final VaultIconType type;
  final String? value;
  final String? itemId;
  final VoidCallback onReset;

  const _CurrentIconCard({
    required this.type,
    required this.value,
    required this.itemId,
    required this.onReset,
  });

  static const double _size = 60;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final brand = type == VaultIconType.preset
        ? kBrandIcons.where((b) => b.key == value).firstOrNull
        : null;
    final id = itemId;
    final neutral = id == null && type != VaultIconType.preset;
    final palette = neutral
        ? KeyPalette.faded(skin.brightness)
        : KeyPalette.of(
            itemId: id ?? 'new-item',
            brandKey: type == VaultIconType.preset ? value : null,
          );
    final ink = palette.ink;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 92),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.ground,
        borderRadius: BorderRadius.circular(26),
      ),
      // 名字和按钮一行放不下时，按钮换到下一行
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (type == VaultIconType.auto)
                Container(
                  width: _size,
                  height: _size,
                  decoration: BoxDecoration(
                    color: tileButtonFill(ink),
                    borderRadius: BorderRadius.circular(_size * .3),
                  ),
                  child: Icon(Icons.image_outlined, size: 26, color: ink),
                )
              else
                VaultItemIcon(
                  iconType: type,
                  iconValue: value,
                  itemType: VaultItemType.login,
                  size: _size,
                  palette: palette,
                ),
              const SizedBox(width: 14),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      loc.vaultIconCurrentLabel,
                      style: brand == null
                          ? context.appTitle(20, color: ink)
                          : TextStyle(
                              fontSize: 13,
                              height: 17 / 13,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                    ),
                    if (brand != null)
                      Text(
                        brand.labelFor(Localizations.maybeLocaleOf(context)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.userTitle(22, color: ink, height: 1.25),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (type != VaultIconType.auto)
            Semantics(
              button: true,
              child: Material(
                color: tileButtonFill(ink),
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onReset,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: kMinTapTarget),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        loc.vaultIconResetToAuto,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _SearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return FieldTapTarget(
        child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: skin.fillSubtle,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 20, color: skin.textTertiary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              style: TextStyle(
                fontSize: 16,
                height: 22 / 16,
                fontWeight: FontWeight.w600,
                color: skin.textPrimary,
              ),
              decoration: InputDecoration(
                filled: false,
                fillColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                hintText: AppLocalizations.of(context).vaultIconSearchHint,
                hintStyle: TextStyle(
                  fontSize: 16,
                  height: 22 / 16,
                  fontWeight: FontWeight.w500,
                  color: skin.textTertiary,
                ),
              ),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    ));
  }
}

/// 一个品牌。格子里只放图标，名字由读屏读出，选中后显示在上面的卡片里。
class _BrandCell extends StatelessWidget {
  final BrandIconInfo brand;
  final bool selected;
  final VoidCallback onTap;

  const _BrandCell({
    required this.brand,
    required this.selected,
    required this.onTap,
  });

  static const double _size = 40;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GlassTapTarget(
      label: brand.labelFor(Localizations.maybeLocaleOf(context)),
      selected: selected,
      onTap: onTap,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? KeyPalette.of(itemId: 'new-item', brandKey: brand.key).ground
              : skin.fillSubtle,
          borderRadius: BorderRadius.circular(20),
          // 有的品牌色和没选中的灰底很接近，再加一圈边
          border: Border.all(
            color: selected ? skin.textPrimary : Colors.transparent,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_size * .3),
          child: Image.asset(
            brand.assetPath,
            width: _size,
            height: _size,
            cacheWidth: iconCacheExtent(context, _size),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, __, ___) => Icon(
              Icons.image_outlined,
              size: 22,
              color: skin.textDisabled,
            ),
          ),
        ),
      ),
    );
  }
}
