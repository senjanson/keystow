import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../categories/providers/category_provider.dart';
import '../../generator/presentation/generator_bottom_sheet.dart';
import '../data/icon_storage.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import 'vault_icon_picker.dart';
import 'widgets/vault_item_icon.dart';
import 'totp_scanner_screen.dart';

const _uuid = Uuid();

/// 英文标签加中文小字的双语样式只用于中文环境；其他语言只显示一种，不出现重复或中文。
bool _isZhLocale(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'zh';

class VaultItemEditScreen extends ConsumerStatefulWidget {
  /// null = 新建；非 null = 编辑
  final VaultItemDetail? existing;

  const VaultItemEditScreen({super.key, this.existing});

  @override
  ConsumerState<VaultItemEditScreen> createState() =>
      _VaultItemEditScreenState();
}

class _VaultItemEditScreenState extends ConsumerState<VaultItemEditScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  bool _isDirty = false;

  late VaultItemType _type;
  late TextEditingController _titleCtrl;
  String? _categoryId;
  VaultIconType _iconType = VaultIconType.auto;
  String? _iconValue;

  /// 这次编辑选过、还没写进条目的图标文件。放弃表单或再次换图后它们就没人引用了。
  final _unsavedIcons = <String>{};

  // Login
  final List<TextEditingController> _urlCtrls = [];
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _totpCtrl = TextEditingController();
  final _loginNotesCtrl = TextEditingController();
  bool _showPassword = false;

  // Card
  final _cardholderCtrl = TextEditingController();
  final _cardNumberCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _expMonthCtrl = TextEditingController();
  final _expYearCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  final _cardNotesCtrl = TextEditingController();

  // Identity
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _identityNotesCtrl = TextEditingController();

  // SecureNote
  final _noteCtrl = TextEditingController();
  bool _favorite = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _type = ex?.item.type ?? VaultItemType.login;
    _titleCtrl = TextEditingController(text: ex?.item.title ?? '');
    _categoryId = ex?.item.categoryId;
    _iconType = ex?.item.iconType ?? VaultIconType.auto;
    _iconValue = ex?.item.iconValue;
    _favorite = ex?.item.isFavorite ?? false;

    if (ex != null) {
      switch (ex.item.type) {
        case VaultItemType.login:
          final d = ex.loginData ?? const LoginData();
          for (final u in d.urls.isEmpty ? [''] : d.urls) {
            _urlCtrls.add(TextEditingController(text: u));
          }
          _usernameCtrl.text = d.username ?? '';
          _passwordCtrl.text = d.password ?? '';
          _totpCtrl.text = d.totp ?? '';
          _loginNotesCtrl.text = d.notes ?? '';
        case VaultItemType.card:
          final d = ex.cardData ?? const CardData();
          _cardholderCtrl.text = d.cardholderName ?? '';
          _cardNumberCtrl.text = d.number ?? '';
          _brandCtrl.text = d.brand ?? '';
          _expMonthCtrl.text = d.expMonth ?? '';
          _expYearCtrl.text = d.expYear ?? '';
          _cvvCtrl.text = d.cvv ?? '';
          _cardNotesCtrl.text = d.notes ?? '';
        case VaultItemType.identity:
          final d = ex.identityData ?? const IdentityData();
          _firstNameCtrl.text = d.firstName ?? '';
          _lastNameCtrl.text = d.lastName ?? '';
          _emailCtrl.text = d.email ?? '';
          _phoneCtrl.text = d.phone ?? '';
          _addressCtrl.text = d.address ?? '';
          _identityNotesCtrl.text = d.notes ?? '';
        case VaultItemType.secureNote:
          _noteCtrl.text = ex.secureNoteData?.notes ?? '';
      }
    }
    if (_urlCtrls.isEmpty) _urlCtrls.add(TextEditingController());

    for (final c in _urlCtrls) {
      _watchEdits(c);
    }
    for (final c in [
      _titleCtrl, _usernameCtrl, _passwordCtrl, _totpCtrl, _loginNotesCtrl,
      _cardholderCtrl, _cardNumberCtrl, _brandCtrl, _expMonthCtrl, _expYearCtrl,
      _cvvCtrl, _cardNotesCtrl, _firstNameCtrl, _lastNameCtrl, _emailCtrl,
      _phoneCtrl, _addressCtrl, _identityNotesCtrl, _noteCtrl,
    ]) {
      _watchEdits(c);
    }
  }

  /// 控制器在光标、选区变化时也会通知，只点一下输入框不能算改过
  void _watchEdits(TextEditingController c) {
    var lastText = c.text;
    c.addListener(() {
      if (c.text == lastText) return;
      lastText = c.text;
      _markDirty();
    });
  }

  void _markDirty() {
    if (!_isDirty && mounted) setState(() => _isDirty = true);
  }

  Future<bool> _showDiscardDialog() async {
    final loc = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x52141416),
      builder: (ctx) => GlassDialog(
        maxWidth: 290,
        radius: 20,
        headerIconBg: const Color(0x1ADC5A3C),
        headerIconRadius: 100,
        headerIcon: const Icon(
          Icons.error_outline_rounded,
          size: 22,
          color: GlassColors.warn,
        ),
        title: loc.vaultEditDiscardTitle,
        body: Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
          child: Column(
            children: [
              Text(
                loc.vaultEditDiscardContent,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: GlassColors.ink55,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                loc.vaultEditDiscardSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: GlassColors.ink30,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        actions: [
          GlassDialogAction(
            label: loc.vaultEditDiscardKeepEditing,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          GlassDialogAction(
            label: loc.vaultEditDiscardConfirm,
            emphasized: true,
            color: GlassColors.warn,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  void dispose() {
    for (final c in _urlCtrls) {
      c.dispose();
    }
    for (final c in [
      _titleCtrl, _usernameCtrl, _passwordCtrl, _totpCtrl, _loginNotesCtrl,
      _cardholderCtrl, _cardNumberCtrl, _brandCtrl, _expMonthCtrl, _expYearCtrl,
      _cvvCtrl, _cardNotesCtrl, _firstNameCtrl, _lastNameCtrl, _emailCtrl,
      _phoneCtrl, _addressCtrl, _identityNotesCtrl, _noteCtrl,
    ]) {
      c.dispose();
    }
    // 保存还没出结果时不能删，可能正要写进条目，由 _save 收尾
    if (!_saving) _deleteUnsavedIcons();
    super.dispose();
  }

  void _deleteUnsavedIcons() {
    for (final filename in _unsavedIcons) {
      IconStorage.delete(filename).ignore();
    }
    _unsavedIcons.clear();
  }

  Future<void> _pickIcon() async {
    final result = await showIconPicker(
      context,
      currentType: _iconType,
      currentValue: _iconValue,
    );
    if (result == null || !mounted) return;
    final filename = result.iconValue;
    if (result.iconType == VaultIconType.custom &&
        filename != null &&
        filename != widget.existing?.item.iconValue) {
      _unsavedIcons.add(filename);
    }
    // 没换图直接点 Done 不算改动
    final changed = result.iconType != _iconType || filename != _iconValue;
    setState(() {
      _iconType = result.iconType;
      _iconValue = filename;
      if (changed) _isDirty = true;
    });
  }

  /// Form.validate() 只校验已构建的字段：必填项滚出 ListView 缓存区后已被卸载，
  /// 校验会跳过它，所以这里按控制器内容再查一次。
  String? _missingRequiredField(AppLocalizations loc) {
    if (_titleCtrl.text.trim().isEmpty) return loc.vaultEditFieldTitleRequired;
    if (_type == VaultItemType.secureNote && _noteCtrl.text.trim().isEmpty) {
      return loc.vaultEditNoteRequired;
    }
    return null;
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState!.validate();
    final missing = _missingRequiredField(AppLocalizations.of(context));
    if (missing != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(missing)),
      );
      return;
    }
    if (!formValid) return;
    setState(() => _saving = true);

    try {
      final repo = ref.read(vaultRepositoryProvider);
      if (repo == null) throw Exception('vault locked');

      final ex = widget.existing;
      final now = DateTime.now().millisecondsSinceEpoch;

      String? subtitle;
      String plainJson;
      switch (_type) {
        case VaultItemType.login:
          subtitle = _usernameCtrl.text.trim().isEmpty
              ? null
              : _usernameCtrl.text.trim();
          final loginData = LoginData(
            urls: _urlCtrls
                .map((c) => c.text.trim())
                .where((s) => s.isNotEmpty)
                .toList(),
            username: _usernameCtrl.text.trim().isEmpty
                ? null
                : _usernameCtrl.text.trim(),
            password:
                _passwordCtrl.text.isEmpty ? null : _passwordCtrl.text,
            totp: _totpCtrl.text.trim().isEmpty
                ? null
                : _totpCtrl.text.trim(),
            notes: _loginNotesCtrl.text.trim().isEmpty
                ? null
                : _loginNotesCtrl.text.trim(),
            // 编辑页没有自定义字段的 UI，必须原样带回，否则保存就清空了
            customFields: ex?.loginData?.customFields ?? const [],
          );
          plainJson = VaultItemDetail(
            item: VaultItemModel(
              id: '',
              type: VaultItemType.login,
              title: '',
              isFavorite: false,
              createdAt: now,
              updatedAt: now,
              useCount: 0,
            ),
            loginData: loginData,
          ).toEncryptedJson();
        case VaultItemType.card:
          subtitle = _cardholderCtrl.text.trim().isEmpty
              ? null
              : _cardholderCtrl.text.trim();
          final cardData = CardData(
            cardholderName: _cardholderCtrl.text.trim().isEmpty
                ? null
                : _cardholderCtrl.text.trim(),
            number: _cardNumberCtrl.text.trim().isEmpty
                ? null
                : _cardNumberCtrl.text.trim(),
            brand: _brandCtrl.text.trim().isEmpty
                ? null
                : _brandCtrl.text.trim(),
            expMonth: _expMonthCtrl.text.trim().isEmpty
                ? null
                : _expMonthCtrl.text.trim(),
            expYear: _expYearCtrl.text.trim().isEmpty
                ? null
                : _expYearCtrl.text.trim(),
            cvv: _cvvCtrl.text.isEmpty ? null : _cvvCtrl.text,
            notes: _cardNotesCtrl.text.trim().isEmpty
                ? null
                : _cardNotesCtrl.text.trim(),
          );
          plainJson = VaultItemDetail(
            item: VaultItemModel(
              id: '',
              type: VaultItemType.card,
              title: '',
              isFavorite: false,
              createdAt: now,
              updatedAt: now,
              useCount: 0,
            ),
            cardData: cardData,
          ).toEncryptedJson();
        case VaultItemType.identity:
          subtitle = [
            _firstNameCtrl.text.trim(),
            _lastNameCtrl.text.trim(),
          ].where((s) => s.isNotEmpty).join(' ');
          if (subtitle.isEmpty) subtitle = null;
          final identityData = IdentityData(
            firstName: _firstNameCtrl.text.trim().isEmpty
                ? null
                : _firstNameCtrl.text.trim(),
            lastName: _lastNameCtrl.text.trim().isEmpty
                ? null
                : _lastNameCtrl.text.trim(),
            email: _emailCtrl.text.trim().isEmpty
                ? null
                : _emailCtrl.text.trim(),
            phone: _phoneCtrl.text.trim().isEmpty
                ? null
                : _phoneCtrl.text.trim(),
            address: _addressCtrl.text.trim().isEmpty
                ? null
                : _addressCtrl.text.trim(),
            notes: _identityNotesCtrl.text.trim().isEmpty
                ? null
                : _identityNotesCtrl.text.trim(),
          );
          plainJson = VaultItemDetail(
            item: VaultItemModel(
              id: '',
              type: VaultItemType.identity,
              title: '',
              isFavorite: false,
              createdAt: now,
              updatedAt: now,
              useCount: 0,
            ),
            identityData: identityData,
          ).toEncryptedJson();
        case VaultItemType.secureNote:
          subtitle = null;
          final noteData = SecureNoteData(notes: _noteCtrl.text);
          plainJson = VaultItemDetail(
            item: VaultItemModel(
              id: '',
              type: VaultItemType.secureNote,
              title: '',
              isFavorite: false,
              createdAt: now,
              updatedAt: now,
              useCount: 0,
            ),
            secureNoteData: noteData,
          ).toEncryptedJson();
      }

      final model = VaultItemModel(
        id: ex?.item.id ?? _uuid.v4(),
        categoryId: _categoryId,
        type: _type,
        title: _titleCtrl.text.trim(),
        subtitle: subtitle,
        isFavorite: _favorite,
        createdAt: ex?.item.createdAt ?? now,
        updatedAt: now,
        lastUsedAt: ex?.item.lastUsedAt,
        useCount: ex?.item.useCount ?? 0,
        iconType: _iconType,
        iconValue: _iconValue,
      );

      if (ex == null) {
        await repo.create(model, plainJson);
      } else {
        await repo.update(model, plainJson);
      }
      // 要在用 ref 之前：页面已关闭时 ref 会抛异常，finally 会把刚存进条目的图标也删掉
      _unsavedIcons.remove(model.iconValue);
      _deleteUnsavedIcons();
      if (!mounted) return;

      if (ex != null) ref.invalidate(vaultItemDetailProvider(model.id));
      context.pop();
    } catch (e) {
      if (mounted) {
        final loc = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.vaultEditSaveFailed(e.toString()))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      } else {
        // 页面在保存途中关闭，dispose 跳过了清理：这里只剩没写进条目的文件
        _deleteUnsavedIcons();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isNew = widget.existing == null;
    final baseTheme = Theme.of(context);

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _showDiscardDialog();
        if (discard && mounted) {
          // ignore: use_build_context_synchronously
          context.pop();
        }
      },
      child: Theme(
        // 全局 InputDecorationTheme 默认 filled:true / 白底，会让本页面所有
        // 输入框带上一条白色横条；本页面输入直接落在玻璃卡上，必须透明。
        data: baseTheme.copyWith(
          inputDecorationTheme: const InputDecorationTheme(
            filled: false,
            fillColor: Colors.transparent,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: true,
        body: GlassBackground(
          child: SafeArea(
            bottom: false,
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // 顶栏：Cancel / 标题（中文 + NEW ITEM 副标题） / Save
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        kHPadding, 8, kHPadding, 6),
                    child: Row(
                      children: [
                        GlassPill(
                          onTap: () async {
                            if (_isDirty) {
                              final ok = await _showDiscardDialog();
                              if (ok && context.mounted) context.pop();
                            } else {
                              context.pop();
                            }
                          },
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            loc.vaultEditNavCancel,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: GlassColors.ink60,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isNew
                                  ? loc.vaultEditNavTitleNew
                                  : loc.vaultEditNavTitleEdit,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                                color: GlassColors.ink,
                              ),
                            ),
                            if (_isZhLocale(context)) ...[
                              const SizedBox(height: 1),
                              Text(
                                isNew ? 'NEW ITEM' : 'EDIT',
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  color: GlassColors.ink40,
                                  letterSpacing: 0.8,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const Spacer(),
                        _BlackPill(
                          onTap: _saving ? null : _save,
                          loading: _saving,
                          label: loc.vaultEditNavSave,
                          active: _isDirty,
                        ),
                      ],
                    ),
                  ),

                  // Type segment（仅新建时可切换）
                  if (isNew)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          kHPadding, 14, kHPadding, 2),
                      child: _TypeSegment(
                        value: _type,
                        onChanged: (t) => setState(() {
                          if (t != _type) _isDirty = true;
                          _type = t;
                        }),
                      ),
                    ),

                  // 内容滚动区
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(0, 14, 0, 24),
                      children: [
                        // 图标 + 标题卡
                        GlassCard(
                          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: _pickIcon,
                                child: _iconType == VaultIconType.auto
                                    ? const _IconPlaceholder()
                                    : VaultItemIcon(
                                        iconType: _iconType,
                                        iconValue: _iconValue,
                                        itemType: _type,
                                        size: 56,
                                      ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _BiFieldLabel(
                                      en: 'TITLE',
                                      zh: loc.vaultEditFieldTitle,
                                    ),
                                    const SizedBox(height: 4),
                                    TextFormField(
                                      controller: _titleCtrl,
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.4,
                                        color: GlassColors.ink,
                                        height: 1.15,
                                      ),
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                        hintText: loc.vaultEditFieldTitleHint,
                                        hintStyle: const TextStyle(
                                          fontSize: 15.5,
                                          color: GlassColors.ink30,
                                          fontWeight: FontWeight.w400,
                                          letterSpacing: -0.3,
                                          height: 1.15,
                                        ),
                                      ),
                                      validator: (v) =>
                                          (v?.trim().isEmpty ?? true)
                                              ? loc.vaultEditFieldTitleRequired
                                              : null,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 类型字段
                        ..._buildTypeFields(loc),

                        // Organise 段
                        _BiSectionHeader(
                          zh: loc.vaultEditSectionOrganise,
                          en: 'ORGANISE',
                        ),
                        GlassCard(
                          child: Column(
                            children: [
                              _CategoryRow(
                                value: _categoryId,
                                onChanged: (v) => setState(() {
                                  if (v != _categoryId) _isDirty = true;
                                  _categoryId = v;
                                }),
                              ),
                              GlassRow(
                                customLeading: Icon(
                                  _favorite
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 18,
                                  color: GlassColors.ink45,
                                ),
                                label: loc.vaultEditFieldFavorite,
                                isLast: true,
                                trailing: GlassSwitch(
                                  value: _favorite,
                                  onChanged: (v) => setState(() {
                                    _favorite = v;
                                    _isDirty = true;
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }

  List<Widget> _buildTypeFields(AppLocalizations loc) {
    switch (_type) {
      case VaultItemType.login:
        return [
          _BiSectionHeader(
            zh: loc.vaultEditSectionCredentials,
            en: 'CREDENTIALS',
          ),
          GlassCard(
            child: Column(
              children: [
                for (int i = 0; i < _urlCtrls.length; i++)
                  _LabeledFieldRow(
                    icon: Icons.link_rounded,
                    en: 'URL',
                    zh: loc.vaultEditLabelUrl,
                    isLast: false,
                    controller: _urlCtrls[i],
                    hint: 'https://example.com',
                    keyboard: TextInputType.url,
                    mono: true,
                    trailing: _urlCtrls.length > 1
                        ? _CompactIcon(
                            icon: Icons.remove_circle_outline_rounded,
                            color: GlassColors.warn,
                            onTap: () => setState(() {
                              _urlCtrls[i].dispose();
                              _urlCtrls.removeAt(i);
                              _isDirty = true;
                            }),
                          )
                        : null,
                  ),
                _AddRow(
                  label: loc.vaultEditAddUrl,
                  onTap: () => setState(() {
                    final ctrl = TextEditingController();
                    _watchEdits(ctrl);
                    _urlCtrls.add(ctrl);
                    _isDirty = true;
                  }),
                ),
                _LabeledFieldRow(
                  icon: Icons.person_outline_rounded,
                  en: 'USERNAME',
                  zh: loc.vaultEditFieldUsername,
                  controller: _usernameCtrl,
                  hint: 'user@example.com',
                  mono: true,
                ),
                _LabeledFieldRow(
                  icon: Icons.lock_outline_rounded,
                  en: 'PASSWORD',
                  zh: loc.vaultEditFieldPassword,
                  controller: _passwordCtrl,
                  hint: loc.vaultEditPasswordHintAutoGenerate,
                  mono: true,
                  obscure: !_showPassword,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _InlineIcon(
                        icon: _showPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        onTap: () =>
                            setState(() => _showPassword = !_showPassword),
                      ),
                      const SizedBox(width: 10),
                      _InlineIcon(
                        icon: Icons.refresh_rounded,
                        onTap: () async {
                          final pwd =
                              await GeneratorBottomSheet.show(context);
                          if (pwd != null) _passwordCtrl.text = pwd;
                        },
                      ),
                    ],
                  ),
                ),
                _LabeledFieldRow(
                  icon: Icons.timer_outlined,
                  en: 'TOTP',
                  zh: loc.vaultEditLabelTotp,
                  controller: _totpCtrl,
                  hint: loc.vaultEditTotpHint,
                  mono: true,
                  isLast: true,
                  trailing: _CompactIcon(
                    icon: Icons.qr_code_scanner_rounded,
                    onTap: () async {
                      final result = await Navigator.of(context)
                          .push<TotpScanResult>(
                        MaterialPageRoute(
                          builder: (_) => const TotpScannerScreen(),
                        ),
                      );
                      if (result != null) {
                        _totpCtrl.text = result.secret;
                        if (_titleCtrl.text.trim().isEmpty) {
                          _titleCtrl.text =
                              result.issuer ?? result.account ?? '';
                        }
                        if (_usernameCtrl.text.trim().isEmpty &&
                            result.account != null) {
                          _usernameCtrl.text = result.account!;
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          _BiSectionHeader(
            zh: loc.vaultEditSectionNotes,
            en: 'NOTES',
          ),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: _PlainNoteField(
              controller: _loginNotesCtrl,
              hint: loc.vaultEditNotesHint,
            ),
          ),
        ];

      case VaultItemType.card:
        return [
          _BiSectionHeader(
            zh: loc.vaultEditSectionCard,
            en: 'CARD',
          ),
          GlassCard(
            child: Column(
              children: [
                _LabeledFieldRow(
                  icon: Icons.person_outline_rounded,
                  en: 'CARDHOLDER',
                  zh: loc.vaultEditFieldCardholder,
                  controller: _cardholderCtrl,
                  hint: loc.vaultEditHintCardholderName,
                ),
                _LabeledFieldRow(
                  icon: Icons.credit_card_rounded,
                  en: 'CARD NUMBER',
                  zh: loc.vaultEditFieldCardNumber,
                  controller: _cardNumberCtrl,
                  hint: loc.vaultEditHintCardNumber,
                  keyboard: TextInputType.number,
                  mono: true,
                ),
                _LabeledFieldRow(
                  icon: Icons.payment_rounded,
                  en: 'BRAND',
                  zh: loc.vaultEditFieldCardBrand,
                  controller: _brandCtrl,
                  hint: loc.vaultEditHintCardBrand,
                ),
                _LabeledFieldRow(
                  icon: Icons.calendar_today_outlined,
                  en: 'EXP MONTH',
                  zh: loc.vaultEditFieldExpMonth,
                  controller: _expMonthCtrl,
                  hint: loc.vaultEditHintExpMonth,
                  keyboard: TextInputType.number,
                  mono: true,
                ),
                _LabeledFieldRow(
                  icon: Icons.calendar_today_outlined,
                  en: 'EXP YEAR',
                  zh: loc.vaultEditFieldExpYear,
                  controller: _expYearCtrl,
                  hint: loc.vaultEditHintExpYear,
                  keyboard: TextInputType.number,
                  mono: true,
                ),
                _LabeledFieldRow(
                  icon: Icons.security_rounded,
                  en: 'CVV',
                  zh: loc.vaultEditLabelCvv,
                  controller: _cvvCtrl,
                  hint: loc.vaultEditHintCvv,
                  keyboard: TextInputType.number,
                  obscure: true,
                  mono: true,
                  isLast: true,
                ),
              ],
            ),
          ),
          _BiSectionHeader(
            zh: loc.vaultEditSectionNotes,
            en: 'NOTES',
          ),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: _PlainNoteField(
              controller: _cardNotesCtrl,
              hint: loc.vaultEditNotesHint,
            ),
          ),
        ];

      case VaultItemType.identity:
        return [
          _BiSectionHeader(
            zh: loc.vaultEditSectionIdentity,
            en: 'IDENTITY',
          ),
          GlassCard(
            child: Column(
              children: [
                _LabeledFieldRow(
                  icon: Icons.badge_outlined,
                  en: 'FIRST NAME',
                  zh: loc.vaultEditFieldFirstName,
                  controller: _firstNameCtrl,
                  hint: '',
                ),
                _LabeledFieldRow(
                  icon: Icons.badge_outlined,
                  en: 'LAST NAME',
                  zh: loc.vaultEditFieldLastName,
                  controller: _lastNameCtrl,
                  hint: '',
                ),
                _LabeledFieldRow(
                  icon: Icons.alternate_email_rounded,
                  en: 'EMAIL',
                  zh: loc.vaultEditFieldEmail,
                  controller: _emailCtrl,
                  keyboard: TextInputType.emailAddress,
                  hint: 'user@example.com',
                  mono: true,
                ),
                _LabeledFieldRow(
                  icon: Icons.phone_outlined,
                  en: 'PHONE',
                  zh: loc.vaultEditFieldPhone,
                  controller: _phoneCtrl,
                  keyboard: TextInputType.phone,
                  hint: '',
                  mono: true,
                  isLast: true,
                ),
              ],
            ),
          ),
          _BiSectionHeader(
            zh: loc.vaultEditSectionAddress,
            en: 'ADDRESS',
          ),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: _PlainNoteField(
              controller: _addressCtrl,
              hint: loc.vaultEditHintOptional,
            ),
          ),
          _BiSectionHeader(
            zh: loc.vaultEditSectionNotes,
            en: 'NOTES',
          ),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: _PlainNoteField(
              controller: _identityNotesCtrl,
              hint: loc.vaultEditNotesHint,
            ),
          ),
        ];

      case VaultItemType.secureNote:
        return [
          _BiSectionHeader(
            zh: loc.vaultEditSectionNoteContent,
            en: 'NOTE',
          ),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: TextFormField(
              controller: _noteCtrl,
              maxLines: 12,
              minLines: 6,
              style: const TextStyle(
                fontSize: 14,
                color: GlassColors.ink,
                height: 1.55,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintText: AppLocalizations.of(context).vaultEditHintSecureNote,
                hintStyle: const TextStyle(color: GlassColors.ink30),
              ),
              validator: (v) => (v?.trim().isEmpty ?? true)
                  ? AppLocalizations.of(context).vaultEditNoteRequired
                  : null,
            ),
          ),
        ];
    }
  }
}

// ── Type segment（4 段：Login / Card / Identity / Note） ──────────────

class _TypeSegment extends StatelessWidget {
  final VaultItemType value;
  final ValueChanged<VaultItemType> onChanged;

  const _TypeSegment({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final items = <(VaultItemType, String)>[
      (VaultItemType.login, loc.vaultEditTypeLogin),
      (VaultItemType.card, loc.vaultEditTypeCard),
      (VaultItemType.identity, loc.vaultEditTypeIdentity),
      (VaultItemType.secureNote, loc.vaultEditTypeNote),
    ];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: GlassColors.ink05,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          for (final (t, label) in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(t),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: value == t ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: value == t
                        ? const [
                            BoxShadow(
                              color: Color(0x0F000000),
                              blurRadius: 2,
                              offset: Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.1,
                        color: value == t
                            ? GlassColors.ink
                            : GlassColors.ink50,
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

// ── 双语段标题：中文为主 + 小号 · ENGLISH ───────────────────────────

class _BiSectionHeader extends StatelessWidget {
  final String zh;
  final String en;
  const _BiSectionHeader({required this.zh, required this.en});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding + 8, 20, kHPadding + 8, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            zh,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: GlassColors.ink45,
              letterSpacing: 0.6,
            ),
          ),
          if (_isZhLocale(context)) ...[
            const SizedBox(width: 6),
            Text(
              '· $en',
              style: const TextStyle(
                fontSize: 10,
                color: GlassColors.ink30,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── 双语字段 label：英文大写 + 中文小字 ─────────────────────────────

class _BiFieldLabel extends StatelessWidget {
  final String en;
  final String zh;
  const _BiFieldLabel({required this.en, required this.zh});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          en,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: GlassColors.ink45,
            letterSpacing: 0.6,
          ),
        ),
        if (_isZhLocale(context)) ...[
          const SizedBox(width: 5),
          Text(
            zh,
            style: const TextStyle(
              fontSize: 10,
              color: GlassColors.ink30,
              letterSpacing: 0.04,
            ),
          ),
        ],
      ],
    );
  }
}

// ── 字段行：icon 居中靠左 + 右侧 label-上 / value-下 + trailing ───────

class _LabeledFieldRow extends StatelessWidget {
  final IconData icon;
  final String en;
  final String zh;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboard;
  final bool mono;
  final bool obscure;
  final bool isLast;
  final Widget? trailing;

  const _LabeledFieldRow({
    required this.icon,
    required this.en,
    required this.zh,
    required this.controller,
    required this.hint,
    this.keyboard,
    this.mono = false,
    this.obscure = false,
    this.isLast = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Icon(icon, size: 16, color: GlassColors.ink35),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BiFieldLabel(en: en, zh: zh),
                    const SizedBox(height: 3),
                    TextFormField(
                      controller: controller,
                      obscureText: obscure,
                      keyboardType: keyboard,
                      // 等宽字段是账号、密码、密钥、卡号这类内容：明文显示时
                      // 不能被自动更正改写，也不能进键盘词库
                      autocorrect: !mono,
                      enableSuggestions: !mono,
                      textAlignVertical: TextAlignVertical.center,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: GlassColors.ink,
                        fontFamily: mono ? kMonoFamily : null,
                        letterSpacing: mono ? 0.1 : -0.1,
                        height: 1.2,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        hintText: hint,
                        hintStyle: const TextStyle(
                          fontSize: 14.5,
                          color: GlassColors.ink30,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: trailing!,
                ),
              ],
            ],
          ),
        ),
        if (!isLast)
          const Positioned(
            left: 42,
            right: 14,
            bottom: 0,
            child: SizedBox(
              height: 0.5,
              child: ColoredBox(color: GlassColors.ink06),
            ),
          ),
      ],
    );
  }
}

// ── 简洁备注框：无 icon、纯多行输入 ─────────────────────────────────

class _PlainNoteField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const _PlainNoteField({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: 4,
      minLines: 1,
      style: const TextStyle(
        fontSize: 13.5,
        color: GlassColors.ink,
        height: 1.55,
      ),
      decoration: InputDecoration(
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.zero,
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 13.5,
          color: GlassColors.ink30,
          height: 1.55,
        ),
      ),
    );
  }
}

class _AddRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _AddRow({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(42, 8, 14, 12),
            child: Row(
              children: [
                const Icon(Icons.add_rounded,
                    size: 14, color: GlassColors.ink55),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: GlassColors.ink55,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Positioned(
          left: 42,
          right: 14,
          bottom: 0,
          child: SizedBox(
            height: 0.5,
            child: ColoredBox(color: GlassColors.ink06),
          ),
        ),
      ],
    );
  }
}

// ── 28×28 圆角灰底图标按钮（用于 TOTP 扫码等强调场景）───────────────

class _CompactIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  const _CompactIcon({
    required this.icon,
    required this.onTap,
    this.color = GlassColors.ink55,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: GlassColors.ink05,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }
}

// ── 内联无底图标（用于密码可见/重新生成）─────────────────────────

class _InlineIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _InlineIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Icon(icon, size: 16, color: GlassColors.ink50),
    );
  }
}

// ── 分类选择行 ────────────────────────────────────────────────────────

/// Picker 选中结果。`null` = 取消（dismissed），`_PickResult(null)` = 选 None
class _PickResult {
  final String? id;
  const _PickResult(this.id);
}

class _CategoryRow extends ConsumerWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  const _CategoryRow({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final catsAsync = ref.watch(categoryListProvider);
    return catsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (cats) {
        final effective =
            (value != null && cats.any((c) => c.id == value)) ? value : null;
        if (effective != value) {
          WidgetsBinding.instance.addPostFrameCallback((_) => onChanged(null));
        }
        final selected = effective == null
            ? null
            : cats.firstWhere((c) => c.id == effective);
        final detail = selected?.name ?? loc.vaultEditCategoryNone;

        return GlassRow(
          customLeading: const Icon(
            Icons.folder_outlined,
            size: 18,
            color: GlassColors.ink45,
          ),
          label: loc.vaultEditFieldCategory,
          detail: detail,
          showChevron: true,
          onTap: () async {
            final result = await showModalBottomSheet<_PickResult>(
              context: context,
              backgroundColor: Colors.transparent,
              builder: (_) =>
                  _CategoryPickerSheet(cats: cats, current: value),
            );
            if (result != null) onChanged(result.id);
          },
        );
      },
    );
  }
}

class _CategoryPickerSheet extends StatelessWidget {
  final List<dynamic> cats;
  final String? current;
  const _CategoryPickerSheet({required this.cats, required this.current});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xF5F8F8FA),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 5,
              decoration: BoxDecoration(
                color: GlassColors.ink22,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              loc.vaultEditCategoryPickerTitle,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: GlassColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            // 弹窗最高只有屏幕的 9/16，分类多了必须能滚动，否则后面的选不到
            Flexible(
              // ListTile 的水波纹画在最近的 Material 上，外层彩色 Container 会挡住
              child: Material(
                type: MaterialType.transparency,
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.block_rounded,
                          size: 20, color: GlassColors.ink60),
                      title: Text(loc.vaultEditCategoryPickerNone),
                      trailing: current == null
                          ? const Icon(Icons.check_rounded,
                              size: 18, color: GlassColors.ink)
                          : null,
                      onTap: () =>
                          Navigator.pop(context, const _PickResult(null)),
                    ),
                    ...cats.map((c) {
                      return ListTile(
                        leading: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: GlassColors.ink06,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Icon(c.iconData,
                              size: 16, color: GlassColors.ink),
                        ),
                        title: Text(c.name),
                        trailing: current == c.id
                            ? const Icon(Icons.check_rounded,
                                size: 18, color: GlassColors.ink)
                            : null,
                        onTap: () => Navigator.pop(
                            context, _PickResult(c.id as String)),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 标题"+"图标占位符（iconType==auto 时使用，与设计稿一致） ──────────
// 56×56 虚线边框 + 中央加号；与填写后的 BrandTile 保持同尺寸。

class _IconPlaceholder extends StatelessWidget {
  const _IconPlaceholder();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRoundedRectPainter(
        color: GlassColors.ink22,
        radius: 16,
        strokeWidth: 1,
        dashWidth: 4,
        dashGap: 3,
      ),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: GlassColors.ink05,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: const Icon(
          Icons.add_rounded,
          size: 22,
          color: GlassColors.ink30,
        ),
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashWidth;
  final double dashGap;

  _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashWidth,
    required this.dashGap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final dashed = Path();
    for (final metric in path.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        final next = dist + dashWidth;
        dashed.addPath(
          metric.extractPath(dist, next.clamp(0, metric.length)),
          Offset.zero,
        );
        dist = next + dashGap;
      }
    }
    canvas.drawPath(dashed, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth ||
      old.dashWidth != dashWidth ||
      old.dashGap != dashGap;
}

// ── 黑色 Save pill：dirty 时为黑底白字，否则灰底（视觉提示尚未可保存）──

class _BlackPill extends StatelessWidget {
  final VoidCallback? onTap;
  final bool loading;
  final String label;
  final bool active;
  const _BlackPill({
    required this.onTap,
    required this.loading,
    required this.label,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final bg = onTap == null
        ? GlassColors.ink50
        : (active ? GlassColors.ink : GlassColors.ink22);
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kPillRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(kPillRadius),
            ),
            alignment: Alignment.center,
            child: loading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
