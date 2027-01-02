import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show RenderSliverMultiBoxAdaptor, SliverMultiBoxAdaptorParentData;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/crypto/totp.dart';
import '../../../core/layout/book_tile.dart';
import '../../../core/layout/desktop_keys.dart';
import '../../../core/layout/duo_layout.dart';
import '../../../core/security/edit_draft_store.dart';
import '../../../core/security/secret_copy.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/field_tap_target.dart';
import '../../../core/theme/fit_label.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../core/theme/keys/key_art.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../categories/domain/category_model.dart';
import '../../categories/providers/category_provider.dart';
import '../../generator/presentation/generator_bottom_sheet.dart';
import '../data/icon_storage.dart';
import '../domain/person_name.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_editor_provider.dart';
import '../providers/vault_providers.dart';
import 'vault_icon_picker.dart';
import 'vault_item_detail_screen.dart' show moveToTrash;
import 'widgets/card_number.dart';
import 'widgets/vault_item_icon.dart';
import 'totp_image.dart';
import 'totp_scanner_screen.dart';

part 'vault_item_edit_desktop.dart';

const _uuid = Uuid();

/// 草稿里记的、当初打开编辑页时的条目。草稿是新建的就没有。
VaultItemDetail? vaultItemFromDraft(String id, Map<String, dynamic> form) {
  if (form['base'] case final Map<String, dynamic> m) {
    return VaultItemDetail.fromDecryptedJson(
      VaultItemModel(
        id: id,
        type: VaultItemType.values.byName(m['type'] as String),
        title: m['title'] as String,
        categoryId: m['categoryId'] as String?,
        iconType: VaultIconType.values.byName(m['iconType'] as String),
        iconValue: m['iconValue'] as String?,
        isFavorite: m['favorite'] as bool,
        createdAt: m['createdAt'] as int,
        updatedAt: m['updatedAt'] as int,
        lastUsedAt: m['lastUsedAt'] as int?,
        useCount: m['useCount'] as int,
      ),
      m['plain'] as String,
    );
  }
  return null;
}

class VaultItemEditScreen extends ConsumerStatefulWidget {
  /// null = 新建；非 null = 编辑
  final VaultItemDetail? existing;

  /// 新建时先填上的密码
  final String? password;

  /// 不为空时嵌在电脑窗口的右页里，关掉时调用，参数是刚保存的条目。
  /// 为空时是单独的页面，关掉就是返回。
  final ValueChanged<VaultItemModel?>? onClose;

  const VaultItemEditScreen({
    super.key,
    this.existing,
    this.password,
    this.onClose,
  });

  @override
  ConsumerState<VaultItemEditScreen> createState() =>
      _VaultItemEditScreenState();
}

class _VaultItemEditScreenState extends ConsumerState<VaultItemEditScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  bool _dirty = false;
  bool get _isDirty => _dirty;

  /// 嵌在右页里时要登记，切换条目、关窗口前才知道要问
  set _isDirty(bool value) {
    _dirty = value;
    if (value && _embedded) _unsaved.mark(this, _showDiscardDialog);
  }

  /// 打开编辑页时的完整内容。编辑期间条目可能被同步改过，保存时靠它看出用户改了哪些。
  late VaultItemDetail? _base = widget.existing;

  late final UnsavedEdits _unsaved;
  bool get _embedded => widget.onClose != null;
  final _scrollCtrl = ScrollController();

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
  final _passwordCtrl = _PasswordController();
  final _totpCtrl = TextEditingController();

  /// 扫码页点“手动输入密钥”回来时聚焦到这里
  final _totpFocus = FocusNode();
  final _loginNotesCtrl = TextEditingController();
  bool _showPassword = false;

  /// 已经存着的、扫码填进来的密钥先遮住；原来没有时是要手动输入，看得见才好核对
  late bool _showTotp;
  final List<_CustomFieldDraft> _customFields = [];

  // Card
  final _cardholderCtrl = TextEditingController();
  final _cardNumberCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _expMonthCtrl = TextEditingController();
  final _expYearCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  final _cardNotesCtrl = TextEditingController();

  /// 卡号、有效期、CVV 用的是数字键盘。iOS 的数字键盘没有回车键，这几个框聚焦时
  /// 在键盘上方加一条“下一项 / 完成”。
  final _cardNumberFocus = FocusNode();
  final _expMonthFocus = FocusNode();
  final _expYearFocus = FocusNode();
  final _cvvFocus = FocusNode();
  List<FocusNode> get _numericFocusNodes =>
      [_cardNumberFocus, _expMonthFocus, _expYearFocus, _cvvFocus];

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
    _unsaved = ref.read(unsavedEditsProvider);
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
          for (final f in d.customFields) {
            _customFields.add(_CustomFieldDraft.from(f));
          }
        case VaultItemType.card:
          final d = ex.cardData ?? const CardData();
          _cardholderCtrl.text = d.cardholderName ?? '';
          _cardNumberCtrl.text = groupCardNumber(d.number ?? '');
          _brandCtrl.text = d.brand ?? '';
          _expMonthCtrl.text = d.expMonth ?? '';
          _expYearCtrl.text = d.expYear ?? '';
          _cvvCtrl.text = d.cvv ?? '';
          _cardNotesCtrl.text = d.notes ?? '';
          _customFields.addAll(d.customFields.map(_CustomFieldDraft.from));
        case VaultItemType.identity:
          final d = ex.identityData ?? const IdentityData();
          _firstNameCtrl.text = d.firstName ?? '';
          _lastNameCtrl.text = d.lastName ?? '';
          _emailCtrl.text = d.email ?? '';
          _phoneCtrl.text = d.phone ?? '';
          _addressCtrl.text = d.address ?? '';
          _identityNotesCtrl.text = d.notes ?? '';
          _customFields.addAll(d.customFields.map(_CustomFieldDraft.from));
        case VaultItemType.secureNote:
          _noteCtrl.text = ex.secureNoteData?.notes ?? '';
          _customFields.addAll(
            (ex.secureNoteData?.customFields ?? const <CustomField>[])
                .map(_CustomFieldDraft.from),
          );
      }
    }
    if (_urlCtrls.isEmpty) _urlCtrls.add(TextEditingController());
    _showTotp = _totpCtrl.text.isEmpty;

    for (final c in _urlCtrls) {
      _watchEdits(c);
    }
    for (final f in _customFields) {
      _watchEdits(f.name);
      _watchEdits(f.value);
    }
    for (final n in _numericFocusNodes) {
      n.addListener(_onNumericFocusChanged);
    }
    for (final c in [
      _titleCtrl,
      _usernameCtrl,
      _passwordCtrl,
      _totpCtrl,
      _loginNotesCtrl,
      _cardholderCtrl,
      _cardNumberCtrl,
      _brandCtrl,
      _expMonthCtrl,
      _expYearCtrl,
      _cvvCtrl,
      _cardNotesCtrl,
      _firstNameCtrl,
      _lastNameCtrl,
      _emailCtrl,
      _phoneCtrl,
      _addressCtrl,
      _identityNotesCtrl,
      _noteCtrl,
    ]) {
      _watchEdits(c);
    }

    _openedText = _formText();
    _draftStore = ref.read(editDraftStoreProvider)..register(_snapshotDraft);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // 从生成器带过来的密码还没存到任何地方，算作有未保存的内容
      if (widget.password case final password?) _passwordCtrl.text = password;
      _restoreDraft();
    });
  }

  // ── iPhone Duo 折叠、展开、转屏 ─────────────────────────────────

  /// 表单列表和标题框在不同形态里放的位置不一样，靠这两个 key 整个搬过去，
  /// 里面的焦点、光标、输入法状态都不丢
  final _listKey = GlobalKey();
  final _titleKey = GlobalKey<FormFieldState<String>>();

  DuoForm? _form;

  /// 换形态前屏幕最上面是第几行、这一行滚过去了多少
  (int, double)? _anchor;

  /// 上次换形态后停在哪。内容短到不用滚时位置会被截成 0，
  /// 用户没再滚过的话，换回去时还用原来的 [_anchor]
  double? _landed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final form = DuoLayout.of(context).form;
    final changed = _form != null && _form != form;
    _form = form;
    if (changed) _keepPlace();
  }

  Iterable<(int, double, double)> _builtRows() sync* {
    RenderSliverMultiBoxAdaptor? sliver;
    void visit(RenderObject o) {
      if (sliver != null) return;
      if (o is RenderSliverMultiBoxAdaptor) {
        sliver = o;
      } else {
        o.visitChildren(visit);
      }
    }

    final list = _listKey.currentContext?.findRenderObject();
    if (list == null) return;
    visit(list);
    for (var row = sliver?.firstChild;
        row != null;
        row = sliver!.childAfter(row)) {
      final data = row.parentData! as SliverMultiBoxAdaptorParentData;
      yield (data.index!, data.layoutOffset ?? 0, row.size.height);
    }
  }

  /// 这时还没按新尺寸排版，先记下旧位置，排完再滚回同一行。
  void _keepPlace() {
    if (_scrollCtrl.hasClients) {
      final offset = _scrollCtrl.offset;
      final landed = _landed;
      if (landed == null || (offset - landed).abs() > 1) {
        // 停在最顶上就一直停在最顶上。新建时展开后第一行是高度为 0 的空位，
        // 按“露在最上面的一行”找会跳过它，合上后标题就被滚走了
        _anchor = offset <= 0 ? (0, 0) : null;
        for (final (index, top, height) in _builtRows()) {
          if (_anchor != null) break;
          if (top + height > offset) {
            _anchor = (index, math.max(0, offset - top));
          }
        }
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_anchor case (final index, final past) when _scrollCtrl.hasClients) {
        for (final (i, top, height) in _builtRows()) {
          if (i != index) continue;
          _scrollCtrl.jumpTo(
            (top + math.min(past, height))
                .clamp(0.0, _scrollCtrl.position.maxScrollExtent),
          );
        }
        _landed = _scrollCtrl.offset;
      }
      // 上面那一下滚动要先排完版，才量得准光标在哪
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => _revealFocused())
        ..scheduleFrame();
    });
  }

  /// 正在输入的框滚到看得见的地方。
  void _revealFocused() {
    if (!mounted) return;
    final field = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (field == null || !field.mounted) return;
    final before = _scrollCtrl.hasClients ? _scrollCtrl.offset : 0.0;
    final editable = field.renderEditable;
    final caret = field.textEditingValue.selection;
    editable.showOnScreen(
      rect: field.widget.scrollPadding.inflateRect(
        caret.isValid
            ? editable.getLocalRectForCaret(caret.extent)
            : Offset.zero & editable.size,
      ),
    );
    // 为了露出输入框而滚的不算用户滚的
    if (_scrollCtrl.hasClients && _landed == before) {
      _landed = _scrollCtrl.offset;
    }
  }

  // ── 锁定时暂存草稿 ──────────────────────────────────────────────

  late final EditDraftStore _draftStore;

  /// 锁定前由 [EditDraftStore] 调用。没改过就不留草稿。
  EditDraftSnapshot? _snapshotDraft() {
    if (!_isDirty || _saving) return null;
    // 这次选的、还没写进条目的图标交给草稿：编辑页随锁定销毁时不能删
    final icon = _iconValue;
    final iconOwnedByDraft = icon != null && _unsavedIcons.remove(icon);
    return (
      itemId: widget.existing?.item.id,
      form: {..._draftForm(), 'opened': _openedText},
      unsavedIcon: iconOwnedByDraft ? icon : null,
    );
  }

  /// 打开时输入框里的文字。从草稿恢复的，是锁定前打开时的，和 [_base] 一致
  late String _openedText;

  /// 分类和收藏不算文字：只改它们不能当成内容改过。多加的空行也不算
  String _formText() => jsonEncode(
        _draftForm()
          ..remove('categoryId')
          ..remove('favorite')
          ..remove('base')
          ..['urls'] = [
            for (final c in _urlCtrls)
              if (c.text.isNotEmpty) c.text,
          ]
          ..['customFields'] = [
            for (final f in _customFields)
              if (f.name.text.isNotEmpty || f.value.text.isNotEmpty)
                [f.name.text, f.value.text, f.hidden],
          ],
      );

  /// 表单原样记下来（不 trim），恢复时原样填回。
  Map<String, dynamic> _draftForm() => {
        'type': _type.name,
        'title': _titleCtrl.text,
        'categoryId': _categoryId,
        'iconType': _iconType.name,
        'iconValue': _iconValue,
        'favorite': _favorite,
        'urls': [for (final c in _urlCtrls) c.text],
        'username': _usernameCtrl.text,
        'password': _passwordCtrl.text,
        'totp': _totpCtrl.text,
        'loginNotes': _loginNotesCtrl.text,
        'customFields': [
          for (final f in _customFields)
            {
              'name': f.name.text,
              'value': f.value.text,
              'hidden': f.hidden,
              if (f.extra.isNotEmpty) 'extra': f.extra,
            },
        ],
        'cardholder': _cardholderCtrl.text,
        'cardNumber': _cardNumberCtrl.text,
        'brand': _brandCtrl.text,
        'expMonth': _expMonthCtrl.text,
        'expYear': _expYearCtrl.text,
        'cvv': _cvvCtrl.text,
        'cardNotes': _cardNotesCtrl.text,
        'firstName': _firstNameCtrl.text,
        'lastName': _lastNameCtrl.text,
        'email': _emailCtrl.text,
        'phone': _phoneCtrl.text,
        'address': _addressCtrl.text,
        'identityNotes': _identityNotesCtrl.text,
        'note': _noteCtrl.text,
        // 锁定期间条目可能又变了，恢复时还要和当初打开的那份比
        if (_base case final base?)
          'base': {
            'type': base.item.type.name,
            'title': base.item.title,
            'categoryId': base.item.categoryId,
            'iconType': base.item.iconType.name,
            'iconValue': base.item.iconValue,
            'favorite': base.item.isFavorite,
            'createdAt': base.item.createdAt,
            'updatedAt': base.item.updatedAt,
            'lastUsedAt': base.item.lastUsedAt,
            'useCount': base.item.useCount,
            'plain': base.toEncryptedJson(),
          },
      };

  Future<void> _restoreDraft() async {
    if (!mounted) return;
    final draft = await _draftStore.take(
      widget.existing?.item.id,
      ref.read(sessionManagerProvider).fieldKey,
    );
    if (draft == null) return;
    final icon = draft.unsavedIcon;
    if (!mounted) {
      if (icon != null) IconStorage.delete(icon).ignore();
      return;
    }
    setState(() {
      _applyDraft(draft.form);
      if (draft.form['opened'] case final String text) _openedText = text;
      if (icon != null) _unsavedIcons.add(icon);
      _isDirty = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).vaultEditDraftRestored),
      ),
    );
  }

  void _applyDraft(Map<String, dynamic> f) {
    String text(String key) => f[key] as String? ?? '';

    _type = VaultItemType.values.asNameMap()[f['type']] ?? _type;
    _titleCtrl.text = text('title');
    _categoryId = f['categoryId'] as String?;
    _iconType = VaultIconType.values.asNameMap()[f['iconType']] ?? _iconType;
    _iconValue = f['iconValue'] as String?;
    _favorite = f['favorite'] as bool? ?? _favorite;
    if (widget.existing?.item.id case final id?) {
      _base = vaultItemFromDraft(id, f) ?? _base;
    }

    for (final c in _urlCtrls) {
      c.dispose();
    }
    _urlCtrls
      ..clear()
      ..addAll([
        for (final u in (f['urls'] as List? ?? const []).cast<String>())
          TextEditingController(text: u),
      ]);
    if (_urlCtrls.isEmpty) _urlCtrls.add(TextEditingController());
    _urlCtrls.forEach(_watchEdits);

    _usernameCtrl.text = text('username');
    _passwordCtrl.text = text('password');
    _totpCtrl.text = text('totp');
    _showTotp = _totpCtrl.text.isEmpty;
    _loginNotesCtrl.text = text('loginNotes');

    for (final c in _customFields) {
      c.dispose();
    }
    _customFields.clear();
    for (final raw in (f['customFields'] as List? ?? const [])) {
      final m = (raw as Map).cast<String, dynamic>();
      final draft = _CustomFieldDraft.from(CustomField(
        name: m['name'] as String? ?? '',
        value: m['value'] as String? ?? '',
        hidden: m['hidden'] as bool? ?? false,
        extra: (m['extra'] as Map?)?.cast<String, Object?>() ?? const {},
      ));
      _watchEdits(draft.name);
      _watchEdits(draft.value);
      _customFields.add(draft);
    }

    _cardholderCtrl.text = text('cardholder');
    _cardNumberCtrl.text = text('cardNumber');
    _brandCtrl.text = text('brand');
    _expMonthCtrl.text = text('expMonth');
    _expYearCtrl.text = text('expYear');
    _cvvCtrl.text = text('cvv');
    _cardNotesCtrl.text = text('cardNotes');
    _firstNameCtrl.text = text('firstName');
    _lastNameCtrl.text = text('lastName');
    _emailCtrl.text = text('email');
    _phoneCtrl.text = text('phone');
    _addressCtrl.text = text('address');
    _identityNotesCtrl.text = text('identityNotes');
    _noteCtrl.text = text('note');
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

  void _onNumericFocusChanged() {
    if (mounted) setState(() {});
  }

  /// 有改动时先问要不要放弃，再离开页面。
  Future<void> _confirmDiscardAndPop() async {
    final discard = await _showDiscardDialog();
    if (discard && mounted) _close();
  }

  void _cancel() {
    if (_isDirty) {
      _confirmDiscardAndPop();
    } else {
      _close();
    }
  }

  /// 离开编辑，[savedId] 是刚保存的条目。
  void _close([VaultItemModel? saved]) {
    final onClose = widget.onClose;
    if (onClose == null) return context.pop();
    _unsaved.clear(this);
    onClose(saved);
  }

  Future<bool> _showDiscardDialog() async {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final result = await showDialog<bool>(
      context: context,
      barrierColor: skin.scrim,
      builder: (ctx) => GlassDialog(
        headerIconBg: skin.warning.withValues(alpha: 0.1),
        headerIconRadius: 100,
        headerIcon: Icon(
          Icons.error_outline_rounded,
          size: 22,
          color: skin.warning,
        ),
        title: loc.vaultEditDiscardTitle,
        // 标题已经问过“放弃更改？”，正文只说明后果，不再重复询问。
        body: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            loc.vaultEditDiscardContent,
            style: TextStyle(
              fontSize: 16,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: skin.textSecondary,
            ),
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
            color: skin.warning,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  void dispose() {
    _draftStore.unregister(_snapshotDraft);
    // 销毁途中不能通知别的部件重建
    scheduleMicrotask(() => _unsaved.clear(this));
    for (final c in _urlCtrls) {
      c.dispose();
    }
    for (final f in _customFields) {
      f.dispose();
    }
    for (final n in _numericFocusNodes) {
      n.dispose();
    }
    _totpFocus.dispose();
    _scrollCtrl.dispose();
    for (final c in [
      _titleCtrl,
      _usernameCtrl,
      _passwordCtrl,
      _totpCtrl,
      _loginNotesCtrl,
      _cardholderCtrl,
      _cardNumberCtrl,
      _brandCtrl,
      _expMonthCtrl,
      _expYearCtrl,
      _cvvCtrl,
      _cardNotesCtrl,
      _firstNameCtrl,
      _lastNameCtrl,
      _emailCtrl,
      _phoneCtrl,
      _addressCtrl,
      _identityNotesCtrl,
      _noteCtrl,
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
      itemId: widget.existing?.item.id,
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
    if (_type == VaultItemType.secureNote) return _noteError(loc);
    return null;
  }

  /// 安全备注的正文必填。内容在自定义字段里的（比如导入的 SSH 密钥）、导入时正文就是
  /// 空的可以不填，不能因此连标题都改不了。
  String? _noteError(AppLocalizations loc) {
    if (_noteCtrl.text.trim().isNotEmpty || _filledCustomFields.isNotEmpty) {
      return null;
    }
    final old = widget.existing?.secureNoteData;
    if (old != null && old.notes.trim().isEmpty) return null;
    return loc.vaultEditNoteRequired;
  }

  List<CustomField> get _filledCustomFields => [
        for (final f in _customFields)
          // 值不能 trim：多行的值和首尾空格都是内容的一部分
          if (f.name.text.trim().isNotEmpty || f.value.text.isNotEmpty)
            CustomField(
              name: f.name.text.trim(),
              value: f.value.text,
              hidden: f.hidden,
              extra: f.extra,
            ),
      ];

  /// 手动输入的 TOTP 密钥算不出验证码。不拦的话保存成功，到详情页才显示“无效密钥”。
  /// 没改过的旧值放行：导入的条目可能带着不支持的格式，不能因此连别的字段都改不了。
  bool _hasNewInvalidTotp() {
    if (_type != VaultItemType.login) return false;
    final totp = _totpCtrl.text.trim();
    if (totp.isEmpty) return false;
    if (totp == (widget.existing?.loginData?.totp ?? '').trim()) return false;
    return TotpConfig.tryParse(totp) == null;
  }

  /// 有效期填了不存在的月份或位数不对的年份时返回提示。没改过的旧值放行：
  /// 导入的条目可能带着别的写法，不能因此连别的字段都改不了。
  String? _invalidCardExpiry(AppLocalizations loc) {
    if (_type != VaultItemType.card) return null;
    final old = widget.existing?.cardData;
    final month = _expMonthCtrl.text.trim();
    if (month.isNotEmpty && month != (old?.expMonth ?? '').trim()) {
      final value = int.tryParse(month);
      if (value == null || value < 1 || value > 12) {
        return loc.vaultEditExpMonthInvalid;
      }
    }
    final year = _expYearCtrl.text.trim();
    if (year.isNotEmpty && year != (old?.expYear ?? '').trim()) {
      if (!RegExp(r'^(\d{2}|\d{4})$').hasMatch(year)) {
        return loc.vaultEditExpYearInvalid;
      }
    }
    return null;
  }

  /// 新建时换过类型，填在别的类型里、这个类型放不下的那几项的名字
  List<String> _leftoverFields(AppLocalizations loc) {
    if (widget.existing != null) return const [];
    final fields = [
      if (_type != VaultItemType.login) ...[
        (loc.vaultEditFieldUsername, _usernameCtrl),
        (loc.vaultEditFieldPassword, _passwordCtrl),
        for (final url in _urlCtrls) (loc.vaultEditLabelUrl, url),
        (loc.vaultEditLabelTotp, _totpCtrl),
      ],
      if (_type != VaultItemType.card) ...[
        (loc.vaultEditFieldCardholder, _cardholderCtrl),
        (loc.vaultEditFieldCardNumber, _cardNumberCtrl),
        (loc.vaultEditFieldCardBrand, _brandCtrl),
        (loc.vaultEditFieldExpMonth, _expMonthCtrl),
        (loc.vaultEditFieldExpYear, _expYearCtrl),
        (loc.vaultEditLabelCvv, _cvvCtrl),
      ],
      if (_type != VaultItemType.identity) ...[
        (loc.vaultEditFieldFirstName, _firstNameCtrl),
        (loc.vaultEditFieldLastName, _lastNameCtrl),
        (loc.vaultEditFieldEmail, _emailCtrl),
        (loc.vaultEditFieldPhone, _phoneCtrl),
        (loc.vaultEditSectionAddress, _addressCtrl),
      ],
    ];
    return {
      for (final (label, ctrl) in fields)
        if (ctrl.text.trim().isNotEmpty) label,
    }.toList();
  }

  Future<bool> _confirmLeftover(List<String> fields) async {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final style = TextStyle(
      fontSize: 16,
      height: 1.45,
      fontWeight: FontWeight.w500,
      color: skin.textSecondary,
    );
    final result = await showDialog<bool>(
      context: context,
      barrierColor: skin.scrim,
      builder: (ctx) => GlassDialog(
        headerIconBg: GlassDialogIcon.warn.bgOf(skin),
        headerIconRadius: GlassDialogIcon.warn.radius,
        headerIcon: GlassDialogIcon.warn.iconOf(skin),
        title: loc.vaultEditLeftoverTitle,
        body: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(loc.vaultEditLeftoverBody, style: style),
              const SizedBox(height: 6),
              Text(
                fields.join(' · '),
                style: style.copyWith(
                  fontWeight: FontWeight.w700,
                  color: skin.textPrimary,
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
            label: loc.vaultEditLeftoverSave,
            emphasized: true,
            color: skin.warning,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _save() async {
    // 上一次没存成的原因不留到这一次
    ScaffoldMessenger.of(context).clearSnackBars();
    final formValid = _formKey.currentState!.validate();
    final missing = _missingRequiredField(AppLocalizations.of(context)) ??
        _invalidCardExpiry(AppLocalizations.of(context));
    if (missing != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(missing)),
      );
      return;
    }
    if (!formValid) return;
    if (_hasNewInvalidTotp()) {
      final loc = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('TOTP: ${loc.vaultDetailTotpInvalidKey}')),
      );
      return;
    }
    final leftover = _leftoverFields(AppLocalizations.of(context));
    if (leftover.isNotEmpty) {
      if (!await _confirmLeftover(leftover) || !mounted) return;
    }
    setState(() => _saving = true);

    try {
      final repo = ref.read(vaultRepositoryProvider);
      if (repo == null) throw Exception('vault locked');

      final ex = widget.existing;
      final now = DateTime.now().millisecondsSinceEpoch;

      final customFields = _filledCustomFields;

      String? subtitle;
      String plainJson;
      switch (_type) {
        case VaultItemType.login:
          subtitle = _usernameCtrl.text.trim().isEmpty
              ? null
              : _usernameCtrl.text.trim();
          final newPassword =
              _passwordCtrl.text.isEmpty ? null : _passwordCtrl.text;
          final loginData = LoginData(
            urls: _urlCtrls
                .map((c) => c.text.trim())
                .where((s) => s.isNotEmpty)
                .toList(),
            username: _usernameCtrl.text.trim().isEmpty
                ? null
                : _usernameCtrl.text.trim(),
            password: newPassword,
            totp: _totpCtrl.text.trim().isEmpty ? null : _totpCtrl.text.trim(),
            notes: _loginNotesCtrl.text.trim().isEmpty
                ? null
                : _loginNotesCtrl.text.trim(),
            customFields: customFields,
            // 密码历史在保存时按库里的内容更新，见 mergeVaultItemEdit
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
                : ungroupCardNumber(_cardNumberCtrl.text),
            brand:
                _brandCtrl.text.trim().isEmpty ? null : _brandCtrl.text.trim(),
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
            customFields: customFields,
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
          subtitle = formatPersonName(_firstNameCtrl.text, _lastNameCtrl.text);
          if (subtitle.isEmpty) subtitle = null;
          final identityData = IdentityData(
            firstName: _firstNameCtrl.text.trim().isEmpty
                ? null
                : _firstNameCtrl.text.trim(),
            lastName: _lastNameCtrl.text.trim().isEmpty
                ? null
                : _lastNameCtrl.text.trim(),
            email:
                _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
            phone:
                _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
            address: _addressCtrl.text.trim().isEmpty
                ? null
                : _addressCtrl.text.trim(),
            notes: _identityNotesCtrl.text.trim().isEmpty
                ? null
                : _identityNotesCtrl.text.trim(),
            customFields: customFields,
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
          final noteData = SecureNoteData(
            notes: _noteCtrl.text,
            customFields: customFields,
          );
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

      var model = VaultItemModel(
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
        final saved = await repo.update(
          model,
          plainJson,
          base: _base,
          textChanged: _formText() != _openedText,
        );
        if (saved == null || saved.deletedAt != null) {
          // 没改过，条目也已经在别的设备上删掉了：不能当成刚保存的再显示出来
          _deleteUnsavedIcons();
          if (!mounted) return;
          ref.invalidate(vaultItemDetailProvider(model.id));
          return _close();
        }
        model = saved;
      }
      // 要在用 ref 之前：页面已关闭时 ref 会抛异常，finally 会把刚存进条目的图标也删掉
      _unsavedIcons.remove(model.iconValue);
      _deleteUnsavedIcons();
      if (!mounted) return;

      if (ex != null) ref.invalidate(vaultItemDetailProvider(model.id));
      _close(model);
    } catch (e, st) {
      if (mounted) {
        final loc = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              loc.vaultEditSaveFailed(
                userErrorMessage(loc, e, st, 'save item'),
              ),
            ),
          ),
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
    final skin = context.skin;
    final palette = _palette(skin);
    final ground = skin.isDark && !isNew
        ? Color.alphaBlend(const Color(0x14000000), palette.ground)
        : palette.ground;
    final main = _mainSections(loc, ground, palette.ink);
    // 全局 InputDecorationTheme 默认 filled:true / 白底，会让本页面所有
    // 输入框带上一条白色横条；本页面输入直接落在页面底色上，必须透明。
    final formTheme = baseTheme.copyWith(
      inputDecorationTheme: InputDecorationTheme(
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
        errorMaxLines: 3,
        errorStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: skin.danger,
        ),
      ),
    );
    final duo = DuoLayout.of(context);
    final book = duo.isBook;
    // 展开后状态栏竖在表单那一页上，其余形态都压在色块上
    final statusOnPage = book &&
        duo.stripOnRight == (Directionality.of(context) == TextDirection.ltr);
    final darkStatus = statusOnPage ? skin.isDark : palette.isDark;
    final shape = isNew ? _blankKey : KeyShape.forId(widget.existing!.item.id);
    final look = _HeroLook.of(duo.form);
    final icon = _iconType == VaultIconType.auto
        ? null
        : VaultItemIcon(
            iconType: _iconType,
            iconValue: _iconValue,
            itemType: _type,
            size: _embedded ? 64 : look.iconSize,
          );
    final onSave = _saving ? null : _save;
    final navTitle =
        isNew ? loc.vaultEditNavTitleNew : loc.vaultEditNavTitleEdit;

    // 展开竖放时表单居中，最宽 560。形态之间的层级要一样，否则换形态时行会重建
    Widget row(Widget child) => duo.isDuo
        ? Align(
            key: child.key == null ? null : ValueKey(child.key),
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: duo.isTall ? 560 + kHPadding * 2 : double.infinity,
              ),
              child: child,
            ),
          )
        : child;

    final list = ListView(
      key: _listKey,
      controller: _scrollCtrl,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 24,
      ),
      children: [
        // 展开后头图搬到左页，这里留一个空位，后面各行的序号不变
        if (book)
          isNew ? const SizedBox(height: 0) : row(main[0])
        else
          ListenableBuilder(
            listenable: _scrollCtrl,
            // 滚到顶栏下面时淡出，不留半截标题
            builder: (context, child) => _Hero(
              ground: ground,
              opacity: (1 - (_scrollOffset - 16) / 60).clamp(0.0, 1.0),
              panelTop: isNew ? 18 : 0,
              panel: row(isNew ? _typeSwitch(loc) : main[0]),
              child: child!,
            ),
            child: _HeroContent(
              shape: shape,
              palette: palette,
              look: look,
              titleCtrl: _titleCtrl,
              titleKey: _titleKey,
              icon: icon,
              onPickIcon: _pickIcon,
            ),
          ),
        for (final child in [
          ...isNew ? main : main.skip(1),
          ..._organiseSection(loc),
          ..._notesSection(loc),
          ..._customFieldsSection(loc),
        ])
          row(child),
      ],
    );

    final keyboardBar = defaultTargetPlatform == TargetPlatform.iOS &&
            MediaQuery.viewInsetsOf(context).bottom > 0 &&
            _numericFocusNodes.any((n) => n.hasFocus)
        ? _KeyboardBar(
            nextLabel: loc.vaultEditKeyboardNext,
            doneLabel: loc.vaultEditKeyboardDone,
            onNext: () => FocusScope.of(context).nextFocus(),
            onDone: () => FocusScope.of(context).unfocus(),
          )
        : null;

    final Widget body;
    if (book) {
      body = BookPages(
        startColor: ground,
        endColor: skin.bg,
        // 两页各自一组，“下一项”不会从表单跳到左页的按钮上
        start: FocusTraversalGroup(
          child: _BookCover(
            ground: ground,
            palette: palette,
            shape: shape,
            navTitle: navTitle,
            titleCtrl: _titleCtrl,
            titleKey: _titleKey,
            icon: icon,
            onPickIcon: _pickIcon,
            typeSwitch: isNew
                ? _CoverTypes(
                    options: _typeOptions(loc),
                    value: _type,
                    ink: palette.ink,
                    onChanged: _setType,
                  )
                : null,
            saving: _saving,
            dirty: _isDirty,
            onCancel: _cancel,
            onSave: onSave,
          ),
        ),
        end: FocusTraversalGroup(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(child: list),
                if (keyboardBar != null) keyboardBar,
              ],
            ),
          ),
        ),
      );
    } else {
      final column = Column(
        children: [
          _TopBar(
            ground: ground,
            ink: palette.ink,
            title: navTitle,
            saving: _saving,
            dirty: _isDirty,
            side: duo.isTall ? 28 : kHPadding,
            onCancel: _cancel,
            onSave: onSave,
          ),
          Expanded(
            child: Stack(
              children: [
                // 下拉回弹时顶栏和头图之间会露出缝，用同一个颜色补上
                ListenableBuilder(
                  listenable: _scrollCtrl,
                  builder: (context, _) => SizedBox(
                    width: double.infinity,
                    height: math.max(0, 1 - _scrollOffset),
                    child: ColoredBox(color: ground),
                  ),
                ),
                list,
              ],
            ),
          ),
          if (keyboardBar != null) keyboardBar,
        ],
      );
      body = duo.isDuo
          // 状态栏那一条和头图同色，表单像一页纸放在色块上
          ? ColoredBox(
              color: ground,
              child: Padding(
                padding: EdgeInsets.only(
                  left: duo.safe.left,
                  right: duo.safe.right,
                ),
                child: MediaQuery.removePadding(
                  context: context,
                  removeLeft: true,
                  removeRight: true,
                  child: ColoredBox(color: skin.bg, child: column),
                ),
              ),
            )
          : column;
    }

    if (_embedded) {
      return DesktopKeys(
        bindings: {
          desktopKey(LogicalKeyboardKey.keyS): () {
            if (!_saving) _save();
            return true;
          },
          const SingleActivator(LogicalKeyboardKey.escape): () {
            _cancel();
            return true;
          },
        },
        child: Theme(
          data: formTheme,
          child: Form(
            key: _formKey,
            child: _desktopPage(
              loc,
              ground: ground,
              palette: palette,
              shape: shape,
              icon: icon,
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscardAndPop();
      },
      child: Theme(
        data: formTheme,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          // 状态栏压在色块上，图标颜色跟色块深浅走
          value: AppTheme.overlayStyleFor(skin).copyWith(
            statusBarIconBrightness:
                darkStatus ? Brightness.light : Brightness.dark,
            statusBarBrightness:
                darkStatus ? Brightness.dark : Brightness.light,
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            resizeToAvoidBottomInset: true,
            body: _EdgeSwipeBack(
              // 有改动时 canPop 为 false，iOS 的左边缘返回手势整个失效，连确认框都不弹
              enabled: _isDirty && defaultTargetPlatform == TargetPlatform.iOS,
              onSwipe: _confirmDiscardAndPop,
              child: GlassBackground(
                child: Form(key: _formKey, child: body),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double get _scrollOffset => _scrollCtrl.hasClients ? _scrollCtrl.offset : 0;

  /// 新条目还没有编号，用这把固定的钥匙
  static final _blankKey = KeyShape.build(KeyBow.ring, 'new-item');

  /// 颜色只由编号和图标名决定，绝不能用标题、密码等内容。
  /// 新条目选了品牌图标就用品牌色，没选时是灰的。
  KeyPalette _palette(AppSkin skin) {
    final brand = _iconType == VaultIconType.preset ? _iconValue : null;
    final id = widget.existing?.item.id;
    if (id == null && brand == null) return KeyPalette.faded(skin.brightness);
    return KeyPalette.of(itemId: id ?? 'new-item', brandKey: brand);
  }

  /// 类型只有新建时能切换
  Widget _typeSwitch(AppLocalizations loc) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: kHPadding),
        child: KeySegmented<VaultItemType>(
          options: _typeOptions(loc),
          value: _type,
          onChanged: _setType,
        ),
      );

  List<(VaultItemType, String)> _typeOptions(AppLocalizations loc) => [
        (VaultItemType.login, loc.vaultEditTypeLogin),
        (VaultItemType.card, loc.vaultEditTypeCard),
        (VaultItemType.identity, loc.vaultEditTypeIdentity),
        (VaultItemType.secureNote, loc.vaultEditTypeNote),
      ];

  void _setType(VaultItemType t) => setState(() {
        // 新建时只换了类型、什么都没填，取消时不用问
        if (t != _type && widget.existing != null) _isDirty = true;
        final from = _notesOf(_type);
        final to = _notesOf(t);
        if (from != to && from.text.isNotEmpty) {
          to.text = to.text.isEmpty ? from.text : '${to.text}\n${from.text}';
          from.clear();
        }
        _type = t;
      });

  /// 各类型的备注，安全备注是正文。换类型时文字跟着走
  TextEditingController _notesOf(VaultItemType type) => switch (type) {
        VaultItemType.login => _loginNotesCtrl,
        VaultItemType.card => _cardNotesCtrl,
        VaultItemType.identity => _identityNotesCtrl,
        VaultItemType.secureNote => _noteCtrl,
      };

  void _setCategory(String? id) => setState(() {
        if (id != _categoryId) _isDirty = true;
        _categoryId = id;
      });

  void _setFavorite(bool value) => setState(() {
        _favorite = value;
        _isDirty = true;
      });

  void _toggleShowPassword() => setState(() => _showPassword = !_showPassword);

  /// 密码、验证码密钥框里的眼睛
  Widget _eye(AppLocalizations loc, bool shown, VoidCallback onTap) =>
      _FieldIcon(
        icon: shown ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        label: shown ? loc.vaultA11yHide : loc.vaultA11yShow,
        onTap: onTap,
      );

  Widget _totpEye(AppLocalizations loc) => _eye(
        loc,
        _showTotp,
        () => setState(() => _showTotp = !_showTotp),
      );

  Future<void> _generatePassword() async {
    final pwd = await GeneratorBottomSheet.show(context);
    if (pwd != null && mounted) _passwordCtrl.text = pwd;
  }

  void _addUrl() => setState(() {
        final ctrl = TextEditingController();
        _watchEdits(ctrl);
        _urlCtrls.add(ctrl);
        _isDirty = true;
      });

  void _removeUrl(int i) => setState(() {
        _urlCtrls[i].dispose();
        _urlCtrls.removeAt(i);
        _isDirty = true;
      });

  void _addCustomField() => setState(() {
        final field = _CustomFieldDraft();
        _watchEdits(field.name);
        _watchEdits(field.value);
        _customFields.add(field);
        _isDirty = true;
      });

  Widget _customFieldRow(
    AppLocalizations loc,
    int i,
    _CustomFieldDraft field, {
    double side = kHPadding,
  }) =>
      _CustomFieldRow(
        key: ObjectKey(field),
        field: field,
        isFirst: i == 0,
        side: side,
        nameHint: loc.vaultEditCustomFieldNameHint,
        valueHint: loc.vaultEditCustomFieldValueHint,
        onToggleHidden: () => setState(() {
          field.hidden = !field.hidden;
          _isDirty = true;
        }),
        onRemove: () => setState(() {
          _customFields.remove(field);
          field.dispose();
          _isDirty = true;
        }),
      );

  /// 用摄像头扫动态码的二维码
  Future<void> _scanTotp() async {
    final result = await Navigator.of(context).push<TotpScanResult>(
      MaterialPageRoute(builder: (_) => const TotpScannerScreen()),
    );
    if (!mounted || result == null) return;
    if (result.manualEntry) {
      _totpFocus.requestFocus();
    } else {
      _applyTotp(result);
    }
  }

  /// 从图片文件里读动态码的二维码
  Future<void> _totpFromImage() async {
    final loc = AppLocalizations.of(context);
    final (:picked, :result) = await pickTotpImage();
    if (!mounted || !picked) return;
    if (result != null) return _applyTotp(result);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.desktopTotpNoCode)),
    );
  }

  /// 从剪贴板里的图片（比如刚截的图）读动态码的二维码
  Future<void> _totpFromClipboard() async {
    final loc = AppLocalizations.of(context);
    final (:picked, :result) = await pasteTotpImage();
    if (!mounted) return;
    if (result != null) return _applyTotp(result);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          picked ? loc.desktopTotpNoCode : loc.shellClipboardNoImage,
        ),
      ),
    );
  }

  void _applyTotp(TotpScanResult result) {
    _totpCtrl.text = result.secret;
    setState(() => _showTotp = false);
    if (_titleCtrl.text.trim().isEmpty) {
      _titleCtrl.text = result.issuer ?? result.account ?? '';
    }
    if (_usernameCtrl.text.trim().isEmpty && result.account != null) {
      _usernameCtrl.text = result.account!;
    }
  }

  /// 归类：四种条目共用
  List<Widget> _organiseSection(AppLocalizations loc) {
    return [
      GlassSectionTitle(label: loc.vaultEditSectionOrganise),
      _CategoryRow(
        value: _categoryId,
        onChanged: _setCategory,
      ),
      MergeSemantics(
        child: Semantics(
          toggled: _favorite,
          child: _OptionRow(
            label: loc.vaultEditFieldFavorite,
            trailing: GlassSwitch(
              value: _favorite,
              onChanged: _setFavorite,
            ),
          ),
        ),
      ),
    ];
  }

  /// 备注：安全备注的正文就是备注，没有这一段
  List<Widget> _notesSection(AppLocalizations loc) {
    if (_type == VaultItemType.secureNote) return const [];
    final controller = _notesOf(_type);
    return [
      GlassSectionTitle(label: loc.vaultEditSectionNotes),
      _NoteBox(
        key: ObjectKey(controller),
        controller: controller,
        hint: loc.vaultEditNotesHint,
        secret: true,
      ),
    ];
  }

  /// 自定义字段段：四种条目共用
  List<Widget> _customFieldsSection(AppLocalizations loc) {
    return [
      GlassSectionTitle(label: loc.vaultDetailSectionCustom),
      for (final (i, field) in _customFields.indexed)
        _customFieldRow(loc, i, field),
      _AddRow(
        label: loc.vaultEditAddCustomField,
        onTap: _addCustomField,
      ),
    ];
  }

  /// 各类型自己的字段。[ground]、[ink] 是头图的颜色，给生成密码的按钮用。
  List<Widget> _mainSections(AppLocalizations loc, Color ground, Color ink) {
    switch (_type) {
      case VaultItemType.login:
        return [
          GlassSectionTitle(label: loc.vaultEditSectionCredentials),
          _LabeledFieldRow(
            label: loc.vaultEditFieldUsername,
            controller: _usernameCtrl,
            hint: 'user@example.com',
            literal: true,
            isFirst: true,
          ),
          _LabeledFieldRow(
            label: loc.vaultEditFieldPassword,
            controller: _passwordCtrl,
            hint: loc.vaultEditPasswordHintAutoGenerate,
            literal: true,
            mono: true,
            obscure: !_showPassword,
            inputFormatters: [_noCarriageReturn],
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _eye(loc, _showPassword, _toggleShowPassword),
                _FieldIcon(
                  icon: Icons.auto_awesome_outlined,
                  label: loc.vaultA11yGeneratePassword,
                  fill: ground,
                  color: ink,
                  onTap: _generatePassword,
                ),
              ],
            ),
          ),
          for (int i = 0; i < _urlCtrls.length; i++)
            _LabeledFieldRow(
              label: loc.vaultEditLabelUrl,
              controller: _urlCtrls[i],
              hint: 'https://example.com',
              keyboard: TextInputType.url,
              literal: true,
              trailing: _urlCtrls.length > 1
                  ? _FieldIcon(
                      icon: Icons.remove_rounded,
                      label: loc.vaultA11yRemove,
                      onTap: () => _removeUrl(i),
                    )
                  : null,
            ),
          _AddRow(
            label: loc.vaultEditAddUrl,
            onTap: _addUrl,
          ),
          _LabeledFieldRow(
            label: loc.vaultEditLabelTotp,
            controller: _totpCtrl,
            focusNode: _totpFocus,
            hint: loc.vaultEditTotpHint,
            literal: true,
            mono: true,
            obscure: !_showTotp,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _totpEye(loc),
                _FieldIcon(
                  icon: Icons.qr_code_scanner_rounded,
                  label: loc.vaultA11yScanQr,
                  fill: context.skin.fillSubtle,
                  color: context.skin.textPrimary,
                  onTap: _scanTotp,
                ),
              ],
            ),
          ),
        ];

      case VaultItemType.card:
        return [
          GlassSectionTitle(label: loc.vaultEditSectionCard),
          _LabeledFieldRow(
            label: loc.vaultEditFieldCardholder,
            controller: _cardholderCtrl,
            hint: loc.vaultEditHintCardholderName,
            isFirst: true,
          ),
          _LabeledFieldRow(
            label: loc.vaultEditFieldCardNumber,
            controller: _cardNumberCtrl,
            hint: loc.vaultEditHintCardNumber,
            keyboard: TextInputType.number,
            literal: true,
            mono: true,
            focusNode: _cardNumberFocus,
            inputFormatters: [CardNumberFormatter()],
          ),
          _LabeledFieldRow(
            label: loc.vaultEditFieldCardBrand,
            controller: _brandCtrl,
            hint: loc.vaultEditHintCardBrand,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kHPadding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _LabeledFieldRow(
                    label: loc.vaultEditFieldExpMonth,
                    controller: _expMonthCtrl,
                    hint: loc.vaultEditHintExpMonth,
                    keyboard: TextInputType.number,
                    literal: true,
                    mono: true,
                    side: 0,
                    focusNode: _expMonthFocus,
                    inputFormatters: digitFormatters(2),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _LabeledFieldRow(
                    label: loc.vaultEditFieldExpYear,
                    controller: _expYearCtrl,
                    hint: loc.vaultEditHintExpYear,
                    keyboard: TextInputType.number,
                    literal: true,
                    mono: true,
                    side: 0,
                    focusNode: _expYearFocus,
                    inputFormatters: digitFormatters(4),
                  ),
                ),
              ],
            ),
          ),
          _LabeledFieldRow(
            label: loc.vaultEditLabelCvv,
            controller: _cvvCtrl,
            hint: loc.vaultEditHintCvv,
            keyboard: TextInputType.number,
            obscure: true,
            literal: true,
            mono: true,
            focusNode: _cvvFocus,
            inputFormatters: digitFormatters(4),
          ),
        ];

      case VaultItemType.identity:
        return [
          GlassSectionTitle(label: loc.vaultEditSectionIdentity),
          _LabeledFieldRow(
            label: loc.vaultEditFieldFirstName,
            controller: _firstNameCtrl,
            hint: '',
            isFirst: true,
          ),
          _LabeledFieldRow(
            label: loc.vaultEditFieldLastName,
            controller: _lastNameCtrl,
            hint: '',
          ),
          _LabeledFieldRow(
            label: loc.vaultEditFieldEmail,
            controller: _emailCtrl,
            keyboard: TextInputType.emailAddress,
            hint: 'user@example.com',
            literal: true,
          ),
          _LabeledFieldRow(
            label: loc.vaultEditFieldPhone,
            controller: _phoneCtrl,
            keyboard: TextInputType.phone,
            hint: '',
            literal: true,
          ),
          GlassSectionTitle(label: loc.vaultEditSectionAddress),
          _NoteBox(controller: _addressCtrl, hint: loc.vaultEditHintOptional),
        ];

      case VaultItemType.secureNote:
        return [
          GlassSectionTitle(label: loc.vaultEditSectionNoteContent),
          _NoteBox(
            controller: _noteCtrl,
            hint: loc.vaultEditHintSecureNote,
            secret: true,
            minLines: 6,
            maxLines: 12,
            validator: (_) => _noteError(AppLocalizations.of(context)),
          ),
        ];
    }
  }
}

/// 输入框下方多留一些：中文键盘的候选栏、数字键盘上方的“完成”栏都会盖住
/// 紧贴键盘的那一行
///
/// 合上横放时键盘上方只剩一百来高，留太多反而把输入框自己顶出去
EdgeInsets _scrollPadding(BuildContext context) =>
    DuoLayout.of(context).form == DuoForm.closedWide
        ? const EdgeInsets.fromLTRB(20, 20, 20, 16)
        : const EdgeInsets.fromLTRB(20, 20, 20, 80);

/// 头图在各种屏幕上的大小
class _HeroLook {
  /// 图标按钮的边长
  final double iconSize;
  final double titleSize;
  final double top;
  final double bottom;

  /// 钥匙放大几倍
  final double key;

  const _HeroLook({
    this.iconSize = 62,
    this.titleSize = 31,
    this.top = 14,
    this.bottom = 22,
    this.key = 1,
  });

  static _HeroLook of(DuoForm form) => switch (form) {
        DuoForm.phone => const _HeroLook(),
        DuoForm.closed => const _HeroLook(iconSize: 58, top: 4, bottom: 16),
        DuoForm.closedWide =>
          const _HeroLook(iconSize: 50, titleSize: 28, top: 0, bottom: 12),
        DuoForm.open ||
        DuoForm.desktop =>
          const _HeroLook(iconSize: 72, titleSize: 46),
        DuoForm.tall => const _HeroLook(
            iconSize: 84,
            titleSize: 44,
            top: 30,
            bottom: 38,
            key: 1.75,
          ),
      };
}

/// 内容面板的圆角
const double _kPanelRadius = 30;

// ── 顶栏和头图 ────────────────────────────────────────────────────────

/// 固定在顶上的取消、标题、保存，和下面的头图同色连成一块。
class _TopBar extends StatelessWidget {
  final Color ground;
  final Color ink;
  final String title;
  final bool saving;
  final bool dirty;
  final VoidCallback onCancel;
  final VoidCallback? onSave;
  final double side;

  const _TopBar({
    required this.ground,
    required this.ink,
    required this.title,
    required this.saving,
    required this.dirty,
    required this.onCancel,
    required this.onSave,
    this.side = kHPadding,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    // 有改动或保存中：深色实底；没改动：浅底，提示还没有可保存的内容
    final solid = dirty || saving;
    final saveInk = !solid
        ? ink
        : ink.computeLuminance() > .5
            ? ground
            : Colors.white;

    return ColoredBox(
      color: ground,
      child: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.only(top: 10),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, 0, side, 8),
            child: Row(
              children: [
                GlassPill(
                  onTap: onCancel,
                  color: tileButtonFill(ink),
                  child: _PillLabel(
                    loc.vaultEditNavCancel,
                    TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // 标题在两颗药丸之间居中，放不下时缩小
                Expanded(
                  child: Semantics(
                    header: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        maxLines: 1,
                        style: context.appTitle(17, color: ink),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GlassPill(
                  onTap: onSave,
                  color: solid ? ink : tileButtonFill(ink),
                  child: saving
                      ? SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: saveInk,
                          ),
                        )
                      : _PillLabel(
                          loc.vaultEditNavSave,
                          context.appTitle(15, color: saveInk),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 药丸里的一行字，太长时缩小。
class _PillLabel extends StatelessWidget {
  final String text;
  final TextStyle style;
  const _PillLabel(this.text, this.style);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 96),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(text, maxLines: 1, style: style),
        ),
      );
}

/// 头图的色块，下面接着内容面板的圆角上沿和面板里的第一块内容。
class _Hero extends StatelessWidget {
  final Color ground;
  final double opacity;
  final double panelTop;
  final Widget panel;
  final Widget child;

  const _Hero({
    required this.ground,
    required this.opacity,
    required this.panelTop,
    required this.panel,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // 钥匙伸出头图的部分由后画的面板盖住，再长的裁掉
    return ClipRect(
      child: ColoredBox(
        color: ground,
        child: Column(
          children: [
            Opacity(opacity: opacity, child: child),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: _kPanelRadius),
              padding: EdgeInsets.only(top: panelTop),
              decoration: BoxDecoration(
                color: context.skin.bg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(_kPanelRadius),
                ),
              ),
              child: panel,
            ),
          ],
        ),
      ),
    );
  }
}

/// 头图里的钥匙、图标按钮和标题输入框。
class _HeroContent extends StatelessWidget {
  final KeyShape shape;
  final KeyPalette palette;
  final _HeroLook look;
  final TextEditingController titleCtrl;
  final Key titleKey;

  /// 选好的图标，null 时显示占位的图片标志
  final Widget? icon;
  final VoidCallback onPickIcon;

  const _HeroContent({
    required this.shape,
    required this.palette,
    required this.look,
    required this.titleCtrl,
    required this.titleKey,
    required this.icon,
    required this.onPickIcon,
  });

  static const double _gap = 14;

  @override
  Widget build(BuildContext context) {
    // 标题本身已经很大，再放大到两三倍会占满整屏
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Builder(builder: _build),
    );
  }

  Widget _build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final styles = _TitleField.stylesOf(context, palette.ink, look.titleSize);

    return LayoutBuilder(
      builder: (context, c) {
        // 展开竖放时和下面居中的表单对齐
        final side = DuoLayout.of(context).isTall
            ? math.max(kHPadding, (c.maxWidth - 560) / 2)
            : kHPadding;
        return Stack(
          children: [
            Positioned.fill(
              child: ListenableBuilder(
                listenable: titleCtrl,
                builder: (context, _) => _HeroKey(
                  shape: shape,
                  palette: palette,
                  size: look.key,
                  titleStart: side + look.iconSize + _gap,
                  title: titleCtrl.text.isEmpty
                      ? TextSpan(
                          text: loc.vaultEditFieldTitleHint,
                          style: styles.hint,
                        )
                      : TextSpan(text: titleCtrl.text, style: styles.text),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(side, look.top, side, look.bottom),
              child: Row(
                children: [
                  _IconButton(
                    size: look.iconSize,
                    ink: palette.ink,
                    icon: icon,
                    onTap: onPickIcon,
                  ),
                  const SizedBox(width: _gap),
                  Expanded(
                    child: _TitleField(
                      fieldKey: titleKey,
                      controller: titleCtrl,
                      ink: palette.ink,
                      size: look.titleSize,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 头图里的图标按钮。
class _IconButton extends StatelessWidget {
  final double size;
  final Color ink;
  final Widget? icon;
  final VoidCallback onTap;

  const _IconButton({
    required this.size,
    required this.ink,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: GlassTapTarget(
        label: AppLocalizations.of(context).vaultIconTitle,
        onTap: onTap,
        child: icon ??
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: tileButtonFill(ink),
                borderRadius: BorderRadius.circular(size * 20 / 62),
              ),
              child: Icon(
                Icons.image_outlined,
                size: size * 26 / 62,
                color: ink,
              ),
            ),
      ),
    );
  }
}

/// 色块上的标题输入框，上面一行小字。
class _TitleField extends StatelessWidget {
  /// 换形态时输入框整个搬到另一处，焦点和光标不丢
  final Key fieldKey;
  final TextEditingController controller;
  final Color ink;
  final double size;
  final int maxLines;
  final bool autofocus;

  const _TitleField({
    required this.fieldKey,
    required this.controller,
    required this.ink,
    required this.size,
    this.maxLines = 1,
    this.autofocus = false,
  });

  static ({TextStyle text, TextStyle hint}) stylesOf(
    BuildContext context,
    Color ink,
    double size,
  ) =>
      (
        text: context.userTitle(
          size,
          color: ink,
          height: 38 / 31,
          letterSpacing: size * -.6 / 31,
        ),
        hint: context.appTitle(
          size,
          color: ink.withValues(alpha: .5),
          height: 38 / 31,
          letterSpacing: size * -.6 / 31,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final styles = stylesOf(context, ink, size);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          loc.vaultEditFieldTitle,
          style: TextStyle(
            fontSize: 13,
            height: 17 / 13,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
        TextFormField(
          key: fieldKey,
          controller: controller,
          autofocus: autofocus,
          scrollPadding: _scrollPadding(context),
          style: styles.text,
          minLines: 1,
          maxLines: maxLines,
          // 能显示两行时也还是一行内容：回车是“完成”，粘贴进来的换行去掉
          keyboardType: TextInputType.text,
          textInputAction: maxLines > 1 ? TextInputAction.done : null,
          inputFormatters: maxLines > 1
              ? [FilteringTextInputFormatter.singleLineFormatter]
              : null,
          decoration: InputDecoration(
            hint: FitHint(loc.vaultEditFieldTitleHint, style: styles.hint),
            // 色块上用红字看不清，跟着色块的文字色
            errorStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          validator: (v) => (v?.trim().isEmpty ?? true)
              ? loc.vaultEditFieldTitleRequired
              : null,
        ),
      ],
    );
  }
}

/// 色块上的类型切换：样子和 [KeySegmented] 一样，槽的颜色跟着色块走，
/// 否则新条目的灰色色块上看不出槽在哪。
class _CoverTypes extends StatelessWidget {
  final List<(VaultItemType, String)> options;
  final VaultItemType value;
  final Color ink;
  final ValueChanged<VaultItemType> onChanged;

  const _CoverTypes({
    required this.options,
    required this.value,
    required this.ink,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final lightInk = ink.computeLuminance() > .5;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          for (final (v, label) in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: v == value,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(v),
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    height: KeySegmented.itemHeight(context),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v != value
                          ? Colors.transparent
                          : lightInk
                              ? ink.withValues(alpha: .2)
                              : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: FitLabel(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: v == value ? ink : ink.withValues(alpha: .72),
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

/// 展开后的左页：整页色块，大钥匙在上，图标、标题、类型和保存在下面拇指够得到的地方。
class _BookCover extends StatelessWidget {
  final Color ground;
  final KeyPalette palette;
  final KeyShape shape;
  final String navTitle;
  final TextEditingController titleCtrl;
  final Key titleKey;
  final Widget? icon;
  final VoidCallback onPickIcon;

  /// 只有新建时能换类型
  final Widget? typeSwitch;
  final bool saving;
  final bool dirty;
  final VoidCallback onCancel;
  final VoidCallback? onSave;

  const _BookCover({
    required this.ground,
    required this.palette,
    required this.shape,
    required this.navTitle,
    required this.titleCtrl,
    required this.titleKey,
    required this.icon,
    required this.onPickIcon,
    required this.typeSwitch,
    required this.saving,
    required this.dirty,
    required this.onCancel,
    required this.onSave,
  });

  static const double _side = 28;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(builder: _build),
        ),
      );

  Widget _build(BuildContext context, BoxConstraints c) {
    final loc = AppLocalizations.of(context);
    final ink = palette.ink;
    // 键盘弹出后只剩一半高：图标和标题并排，钥匙横过来缩小，再矮就收起
    final short = c.maxHeight < 480;
    final showKey = c.maxHeight >= (typeSwitch == null ? 350 : 420);
    final look = _HeroLook.of(short ? DuoForm.closed : DuoForm.open);
    final solid = dirty || saving;

    final iconButton = _IconButton(
      size: look.iconSize,
      ink: ink,
      icon: icon,
      onTap: onPickIcon,
    );
    final title = _TitleField(
      fieldKey: titleKey,
      controller: titleCtrl,
      ink: ink,
      size: look.titleSize,
      maxLines: short ? 1 : 2,
    );
    // 各种柄宽窄不同，按柄宽折算，画出来差不多大
    final halfWidth = shape.body.getBounds().width / 2;
    final keySize =
        (typeSwitch == null ? 1.32 : 1.16) * (41 / halfWidth).clamp(.8, 1.1);

    return Stack(
      children: [
        Positioned.fill(
          child: ClipRect(
            child: AnimatedOpacity(
              opacity: showKey ? 1 : 0,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 160),
              child: KeyArt(
                shape: shape,
                palette: palette,
                pose: short
                    ? KeyPose(c.maxWidth - 108, 112, 74, keySize * .78)
                    : KeyPose(c.maxWidth - 128, 104, 54, keySize),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(_side, 6, _side, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  GlassPill(
                    onTap: onCancel,
                    color: tileButtonFill(ink),
                    child: _PillLabel(
                      loc.vaultEditNavCancel,
                      TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          navTitle,
                          maxLines: 1,
                          style: context.appTitle(17, color: ink),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                // 字号调大、键盘又弹出时放不下，可以滚
                child: Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: SingleChildScrollView(
                    reverse: true,
                    child: short
                        ? Row(
                            children: [
                              iconButton,
                              const SizedBox(width: 14),
                              Expanded(child: title),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: iconButton,
                              ),
                              const SizedBox(height: 14),
                              title,
                            ],
                          ),
                  ),
                ),
              ),
              if (typeSwitch != null) ...[
                SizedBox(height: short ? 10 : 18),
                typeSwitch!,
              ],
              SizedBox(height: short ? 10 : 14),
              KeyButton(
                label: loc.vaultEditNavSave,
                busy: saving,
                minHeight: short ? 50 : 58,
                // 没改动时是浅底，提示还没有可保存的内容
                fill: solid ? ink : tileButtonFill(ink),
                foreground: !solid
                    ? ink
                    : ink.computeLuminance() > .5
                        ? ground
                        : Colors.white,
                onPressed: onSave,
              ),
              SizedBox(
                height: short
                    ? 12
                    : math.max(28, MediaQuery.paddingOf(context).bottom),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 头图右侧斜放的钥匙。标题变长快碰到它时往外让，字不会压在钥匙上。
class _HeroKey extends StatelessWidget {
  final KeyShape shape;
  final KeyPalette palette;
  final double titleStart;

  /// 整体放大几倍
  final double size;

  /// 柄的中心离行尾、离上沿多远，不传就按 [size] 算
  final double? end;
  final double? top;

  /// 只用来量宽度，钥匙的形状和颜色与它无关
  final TextSpan title;

  const _HeroKey({
    required this.shape,
    required this.palette,
    required this.titleStart,
    required this.size,
    this.end,
    this.top,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style,
        children: [title],
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final textEnd = titleStart + painter.width;
    painter.dispose();

    // 各种柄宽窄不同，按柄宽折算，画出来差不多大
    final halfWidth = shape.body.getBounds().width / 2;
    final scale = (41 / halfWidth).clamp(.75, 1.0);

    return LayoutBuilder(
      builder: (context, c) {
        final x = c.maxWidth - (end ?? 88 * size);
        // 钥匙放低时，伸到标题旁边的是钥匙杆，比柄宽
        final reach = top == null ? 46 * size : 150.0;
        final shift = (textEnd + 14 - (x - reach)).clamp(0.0, 240.0 * size);
        // 电脑窗口窄时，柄会被标题推到“保存”按钮后面，靠近按钮就往下让
        double drop(double toEnd) =>
            top == null ? 0 : ((200 - toEnd) / 60).clamp(0.0, 1.0) * 42;
        return TweenAnimationBuilder<double>(
          tween: Tween(end: shift),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          builder: (context, dx, _) => KeyArt(
            shape: shape,
            palette: palette,
            pose: KeyPose(
              x + dx,
              (top ?? 45 * size) + drop(c.maxWidth - x - dx),
              58,
              scale * size,
            ),
            size: c.biggest,
          ),
        );
      },
    );
  }
}

// ── 字段 label ──────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        height: 17 / 13,
        fontWeight: FontWeight.w600,
        color: context.skin.textTertiary,
      ),
    );
  }
}

/// 字段的一行：和上一行之间一条细线，内容最矮 64。
class _RowFrame extends StatelessWidget {
  final bool isFirst;
  final double side;
  final double minHeight;
  final Widget child;

  const _RowFrame({
    this.isFirst = false,
    this.side = kHPadding,
    this.minHeight = 64,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: side),
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: isFirst
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: context.skin.divider)),
            ),
      child: child,
    );
  }
}

// ── 字段行：label 在上，输入框在下，右侧是按钮 ────────────────────────

class _LabeledFieldRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboard;

  /// 账号、密码、密钥、网址、卡号这类要逐字照抄的内容：不能被自动更正改写，
  /// 也不能进键盘词库；从右往左的语言里仍从左往右写
  final bool literal;

  /// 用等宽字体，只给密码、密钥、卡号
  final bool mono;
  final bool obscure;
  final bool isFirst;
  final double side;
  final Widget? trailing;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;

  const _LabeledFieldRow({
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboard,
    this.literal = false,
    this.mono = false,
    this.obscure = false,
    this.isFirst = false,
    this.side = kHPadding,
    this.trailing,
    this.focusNode,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final direction = Directionality.of(context);
    return _RowFrame(
      isFirst: isFirst,
      side: side,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 11),
                _FieldLabel(label),
                SecretCopy(
                  enabled: mono,
                  child: TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    inputFormatters: inputFormatters,
                    contextMenuBuilder: SecretCopy.menu,
                    obscureText: obscure,
                    keyboardType: keyboard,
                    scrollPadding: _scrollPadding(context),
                    autocorrect: !literal,
                    enableSuggestions: !literal,
                    smartDashesType: literal ? SmartDashesType.disabled : null,
                    smartQuotesType: literal ? SmartQuotesType.disabled : null,
                    textDirection: literal ? TextDirection.ltr : null,
                    textAlign: literal && direction == TextDirection.rtl
                        ? TextAlign.right
                        : TextAlign.start,
                    style: TextStyle(
                      fontSize: 16,
                      height: 22 / 16,
                      fontWeight: FontWeight.w700,
                      color: skin.textPrimary,
                      fontFamily: mono ? kMonoFamily : null,
                    ),
                    decoration: InputDecoration(
                      // 上下的留白也算输入框，好点中
                      contentPadding: const EdgeInsets.only(top: 1, bottom: 11),
                      hintText: hint,
                      hintTextDirection: direction,
                      hintMaxLines: 2,
                      hintStyle: TextStyle(
                        // 提示是普通句子，等宽字体又宽又难读
                        fontFamily: context.uiFamily,
                        fontSize: 16,
                        height: 22 / 16,
                        fontWeight: FontWeight.w500,
                        color: skin.textTertiary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Windows 上复制的一整行末尾是 `\r\n`。单行输入框只去掉 `\n`，留下的 `\r` 看不见，
/// 存进密码就登录不上。首尾空格可能是密码的一部分，不动。
final _noCarriageReturn = FilteringTextInputFormatter.deny('\r');

/// 明文显示时数字和符号用不同颜色，和详情页一致，方便核对。
class _PasswordController extends TextEditingController {
  static final _digit = RegExp(r'\d');
  static final _symbol = RegExp(r'[^\p{L}\p{M}\d\s•]', unicode: true);

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    // 输入法正在组字时要画下划线，交给默认实现
    if (withComposing && value.isComposingRangeValid) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final skin = context.skin;
    return TextSpan(
      style: style,
      children: [
        for (final ch in text.characters)
          TextSpan(
            text: ch,
            style: _digit.hasMatch(ch)
                ? TextStyle(color: skin.passwordDigit)
                : _symbol.hasMatch(ch)
                    ? TextStyle(color: skin.passwordSymbol)
                    : null,
          ),
      ],
    );
  }
}

// ── 多行输入框：备注、地址、安全备注正文 ─────────────────────────────

class _NoteBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int minLines;
  final int maxLines;
  final FormFieldValidator<String>? validator;

  /// 备注里常放恢复代码，复制后要从剪贴板清掉；地址不用
  final bool secret;

  const _NoteBox({
    super.key,
    required this.controller,
    required this.hint,
    this.minLines = 1,
    this.maxLines = 4,
    this.validator,
    this.secret = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Container(
      margin: const EdgeInsets.fromLTRB(kHPadding, 4, kHPadding, 0),
      decoration: BoxDecoration(
        color: skin.fillSubtle,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SecretCopy(
        enabled: secret,
        child: TextFormField(
          controller: controller,
          contextMenuBuilder: SecretCopy.menu,
          minLines: minLines,
          maxLines: maxLines,
          scrollPadding: _scrollPadding(context),
          style: TextStyle(
            fontSize: 16,
            height: 25 / 16,
            fontWeight: FontWeight.w500,
            color: skin.textPrimary,
          ),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: 16,
              height: 25 / 16,
              fontWeight: FontWeight.w500,
              color: skin.textTertiary,
            ),
          ),
          validator: validator,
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
    final color = context.skin.accentText;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(
            horizontal: kHPadding,
            vertical: 8,
          ),
          child: Row(
            children: [
              Icon(Icons.add_rounded, size: 20, color: color),
              const SizedBox(width: 8),
              Flexible(
                child: Text(label, style: context.appTitle(15, color: color)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 自定义字段 ────────────────────────────────────────────────────────

/// 编辑中的一个自定义字段。
class _CustomFieldDraft {
  final TextEditingController name;
  final TextEditingController value;

  /// 详情页里是否默认隐藏内容
  bool hidden;

  /// 这个版本不认识的部分，原样留着：名称和值都改了的话，保存时就对不上原来那一个了
  final Map<String, Object?> extra;

  _CustomFieldDraft()
      : name = TextEditingController(),
        value = TextEditingController(),
        hidden = false,
        extra = const {};

  _CustomFieldDraft.from(CustomField field)
      : name = TextEditingController(text: field.name),
        value = TextEditingController(text: field.value),
        hidden = field.hidden,
        extra = field.extra;

  void dispose() {
    name.dispose();
    value.dispose();
  }
}

class _CustomFieldRow extends StatefulWidget {
  final _CustomFieldDraft field;
  final bool isFirst;
  final double side;
  final String nameHint;
  final String valueHint;
  final VoidCallback onToggleHidden;
  final VoidCallback onRemove;

  const _CustomFieldRow({
    super.key,
    required this.field,
    required this.isFirst,
    this.side = kHPadding,
    required this.nameHint,
    required this.valueHint,
    required this.onToggleHidden,
    required this.onRemove,
  });

  @override
  State<_CustomFieldRow> createState() => _CustomFieldRowState();
}

class _CustomFieldRowState extends State<_CustomFieldRow> {
  final _valueFocus = FocusNode();

  /// 点眼睛临时看一下，不影响存下来的 `hidden`
  bool _shown = false;

  _CustomFieldDraft get field => widget.field;
  String get nameHint => widget.nameHint;
  String get valueHint => widget.valueHint;
  VoidCallback get onRemove => widget.onRemove;

  @override
  void initState() {
    super.initState();
    _valueFocus.addListener(_onFocusChange);
  }

  void _onFocusChange() => setState(() {});

  void _toggleShown(bool obscured) {
    setState(() => _shown = obscured);
    // 光标在里面时一直是明文，要遮住得先离开
    if (!obscured) _valueFocus.unfocus();
  }

  void _toggleHidden() {
    _shown = false;
    widget.onToggleHidden();
  }

  @override
  void dispose() {
    _valueFocus
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 遮挡只能用单行密码框，而单行输入框会去掉换行：粘贴进来的恢复码、私钥会被
    // 悄悄拼成一行。所以编辑时一律用多行明文，离开输入框才遮挡；本来就有多行的
    // 值（比如导入的）也不遮挡，否则显示时同样会丢换行。
    final canObscure = field.hidden && !field.value.text.contains('\n');
    final obscure = canObscure && !_shown && !_valueFocus.hasFocus;
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    return _RowFrame(
      isFirst: widget.isFirst,
      side: widget.side,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: field.name,
                      textInputAction: TextInputAction.next,
                      scrollPadding: _scrollPadding(context),
                      style: TextStyle(
                        fontSize: 13,
                        height: 17 / 13,
                        fontWeight: FontWeight.w700,
                        color: skin.textSecondary,
                      ),
                      decoration: InputDecoration(
                        contentPadding:
                            const EdgeInsets.only(top: 11, bottom: 3),
                        hintText: nameHint,
                        hintStyle: TextStyle(
                          fontSize: 13,
                          height: 17 / 13,
                          fontWeight: FontWeight.w500,
                          color: skin.textTertiary,
                        ),
                      ),
                    ),
                    SecretCopy(
                      enabled: field.hidden,
                      child: TextField(
                        controller: field.value,
                        focusNode: _valueFocus,
                        contextMenuBuilder: SecretCopy.menu,
                        obscureText: obscure,
                        autofillHints: null,
                        maxLines: obscure ? 1 : null,
                        autocorrect: false,
                        enableSuggestions: false,
                        smartDashesType: SmartDashesType.disabled,
                        smartQuotesType: SmartQuotesType.disabled,
                        scrollPadding: _scrollPadding(context),
                        style: TextStyle(
                          fontSize: 16,
                          height: 22 / 16,
                          fontWeight: FontWeight.w700,
                          color: skin.textPrimary,
                          fontFamily: kMonoFamily,
                        ),
                        decoration: InputDecoration(
                          contentPadding:
                              const EdgeInsets.only(top: 3, bottom: 11),
                          hintText: valueHint,
                          hintStyle: TextStyle(
                            fontFamily: context.uiFamily,
                            fontSize: 16,
                            height: 22 / 16,
                            fontWeight: FontWeight.w500,
                            color: skin.textTertiary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // 算在输入框里：电脑上点别处会先失焦，那样“遮住”会变成“显示”
              if (canObscure)
                TextFieldTapRegion(
                  child: _FieldIcon(
                    icon: obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    label: obscure ? loc.vaultA11yShow : loc.vaultA11yHide,
                    onTap: () => _toggleShown(obscure),
                  ),
                ),
              _FieldIcon(
                icon: Icons.remove_rounded,
                label: loc.vaultA11yRemove,
                onTap: onRemove,
              ),
            ],
          ),
          MergeSemantics(
            child: Semantics(
              toggled: field.hidden,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggleHidden,
                child: Container(
                  constraints: const BoxConstraints(minHeight: kMinTapTarget),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          loc.vaultEditCustomFieldHide,
                          style: TextStyle(
                            fontSize: 13,
                            height: 17 / 13,
                            fontWeight: FontWeight.w600,
                            color: skin.textTertiary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GlassSwitch(
                        value: field.hidden,
                        onChanged: (_) => _toggleHidden(),
                      ),
                    ],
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

// ── 数字键盘上方的操作栏 ──────────────────────────────────────────────

class _KeyboardBar extends StatelessWidget {
  final String nextLabel;
  final String doneLabel;
  final VoidCallback onNext;
  final VoidCallback onDone;

  const _KeyboardBar({
    required this.nextLabel,
    required this.doneLabel,
    required this.onNext,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    Widget button(String label, VoidCallback onTap, {bool bold = false}) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: kMinTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: bold ? skin.textPrimary : skin.textTertiary,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: skin.bg,
        border: Border(top: BorderSide(color: skin.divider)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          button(nextLabel, onNext),
          button(doneLabel, onDone, bold: true),
        ],
      ),
    );
  }
}

/// 页面行首边缘往里滑的手势。只在系统的返回手势失效时启用（见调用处）。
class _EdgeSwipeBack extends StatefulWidget {
  final bool enabled;
  final VoidCallback onSwipe;
  final Widget child;

  const _EdgeSwipeBack({
    required this.enabled,
    required this.onSwipe,
    required this.child,
  });

  @override
  State<_EdgeSwipeBack> createState() => _EdgeSwipeBackState();
}

class _EdgeSwipeBackState extends State<_EdgeSwipeBack> {
  double _dragged = 0;

  @override
  Widget build(BuildContext context) {
    // 从右往左的语言里返回手势在右边缘，方向相反
    final sign = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return Stack(
      children: [
        widget.child,
        if (widget.enabled)
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: 20,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: (_) => _dragged = 0,
              onHorizontalDragUpdate: (d) => _dragged += d.delta.dx * sign,
              onHorizontalDragEnd: (d) {
                if (_dragged > 60 || (d.primaryVelocity ?? 0) * sign > 300) {
                  widget.onSwipe();
                }
              },
            ),
          ),
      ],
    );
  }
}

// ── 字段行右侧的图标按钮，44 见方 ────────────────────────────────────

class _FieldIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// 底色，不传就没有底
  final Color? fill;
  final Color? color;

  const _FieldIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.fill,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    // 自成一个读屏节点，否则会和同一行的字段名并在一起读
    return Semantics(
      container: true,
      child: GlassTapTarget(
        label: label,
        onTap: onTap,
        child: Container(
          width: kMinTapTarget,
          height: kMinTapTarget,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            size: 21,
            color: color ?? context.skin.textTertiary,
          ),
        ),
      ),
    );
  }
}

// ── 归类里的一行：分类、收藏 ──────────────────────────────────────────

class _OptionRow extends StatelessWidget {
  final String label;
  final Widget trailing;
  final bool isFirst;
  const _OptionRow({
    required this.label,
    required this.trailing,
    this.isFirst = false,
  });

  @override
  Widget build(BuildContext context) {
    return _RowFrame(
      isFirst: isFirst,
      minHeight: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        // 标签按自身宽度排（最多占六成），剩下的给右边的值。以前标签固定只分到
        // 三分之一，俄语“Категория”会被拆成“Категори / я”
        child: LayoutBuilder(
          builder: (context, c) => Row(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: c.maxWidth * .6),
                child: FitLabel(
                  label,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontSize: 16,
                    height: 22 / 16,
                    fontWeight: FontWeight.w700,
                    color: context.skin.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: trailing,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
        final skin = context.skin;
        final color = selected?.color;

        return Semantics(
          button: true,
          child: InkWell(
            onTap: () async {
              final result = await showModalBottomSheet<_PickResult>(
                context: context,
                backgroundColor: Colors.transparent,
                barrierColor: skin.scrim,
                elevation: 0,
                isScrollControlled: true,
                builder: (_) =>
                    _CategoryPickerSheet(cats: cats, current: value),
              );
              if (result != null) onChanged(result.id);
            },
            child: _OptionRow(
              label: loc.vaultEditFieldCategory,
              isFirst: true,
              trailing: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (color != null) ...[
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      selected?.name ?? loc.vaultEditCategoryNone,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: selected == null
                            ? skin.textTertiary
                            : skin.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: skin.textTertiary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryPickerSheet extends StatelessWidget {
  final List<CategoryModel> cats;
  final String? current;
  const _CategoryPickerSheet({required this.cats, required this.current});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;

    Widget row(String? id, String name, IconData icon, Color? color) {
      final selected = current == id;
      return Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: () => Navigator.pop(context, _PickResult(id)),
          child: _RowFrame(
            isFirst: id == null,
            minHeight: 60,
            side: 24,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(icon, size: 23, color: color ?? skin.textTertiary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: skin.textPrimary,
                      ),
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 10),
                    Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: skin.textPrimary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return KeySheet(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 6),
            child: Semantics(
              header: true,
              child: FitTitle(
                loc.vaultEditCategoryPickerTitle,
                style: context.appTitle(26, color: skin.textPrimary),
              ),
            ),
          ),
          // 分类多了必须能滚动，否则后面的选不到
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                row(
                  null,
                  loc.vaultEditCategoryPickerNone,
                  Icons.block_rounded,
                  null,
                ),
                for (final c in cats) row(c.id, c.name, c.iconData, c.color),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
