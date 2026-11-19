import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/crypto/totp.dart';
import '../../../core/security/edit_draft_store.dart';
import '../../../core/locale/user_error.dart';
import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../categories/providers/category_provider.dart';
import '../../generator/presentation/generator_bottom_sheet.dart';
import '../data/icon_storage.dart';
import '../domain/person_name.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import 'vault_icon_picker.dart';
import 'widgets/card_number.dart';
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

  /// 扫码页点“手动输入密钥”回来时聚焦到这里
  final _totpFocus = FocusNode();
  final _loginNotesCtrl = TextEditingController();
  bool _showPassword = false;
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
      _titleCtrl, _usernameCtrl, _passwordCtrl, _totpCtrl, _loginNotesCtrl,
      _cardholderCtrl, _cardNumberCtrl, _brandCtrl, _expMonthCtrl, _expYearCtrl,
      _cvvCtrl, _cardNotesCtrl, _firstNameCtrl, _lastNameCtrl, _emailCtrl,
      _phoneCtrl, _addressCtrl, _identityNotesCtrl, _noteCtrl,
    ]) {
      _watchEdits(c);
    }

    _draftStore = ref.read(editDraftStoreProvider)..register(_snapshotDraft);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreDraft());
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
      form: _draftForm(),
      unsavedIcon: iconOwnedByDraft ? icon : null,
    );
  }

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
            {'name': f.name.text, 'value': f.value.text, 'hidden': f.hidden},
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
    if (discard && mounted) context.pop();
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
    _draftStore.unregister(_snapshotDraft);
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

  Future<void> _save() async {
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
    setState(() => _saving = true);

    try {
      final repo = ref.read(vaultRepositoryProvider);
      if (repo == null) throw Exception('vault locked');

      final ex = widget.existing;
      final now = DateTime.now().millisecondsSinceEpoch;

      final customFields = [
        for (final f in _customFields)
          // 值不能 trim：多行的值和首尾空格都是内容的一部分
          if (f.name.text.trim().isNotEmpty || f.value.text.isNotEmpty)
            CustomField(
              name: f.name.text.trim(),
              value: f.value.text,
              hidden: f.hidden,
            ),
      ];

      String? subtitle;
      String plainJson;
      switch (_type) {
        case VaultItemType.login:
          subtitle = _usernameCtrl.text.trim().isEmpty
              ? null
              : _usernameCtrl.text.trim();
          final newPassword =
              _passwordCtrl.text.isEmpty ? null : _passwordCtrl.text;
          final oldLogin = ex?.item.type == VaultItemType.login
              ? ex?.loginData
              : null;
          final loginData = LoginData(
            urls: _urlCtrls
                .map((c) => c.text.trim())
                .where((s) => s.isNotEmpty)
                .toList(),
            username: _usernameCtrl.text.trim().isEmpty
                ? null
                : _usernameCtrl.text.trim(),
            password: newPassword,
            totp: _totpCtrl.text.trim().isEmpty
                ? null
                : _totpCtrl.text.trim(),
            notes: _loginNotesCtrl.text.trim().isEmpty
                ? null
                : _loginNotesCtrl.text.trim(),
            customFields: customFields,
            // 密码改了就把旧密码记进历史，改错了或者新密码在别处还没生效时能找回来
            passwordHistory: pushPasswordHistory(
              oldLogin?.passwordHistory ?? const [],
              oldPassword: oldLogin?.password,
              newPassword: newPassword,
              now: now,
            ),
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

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscardAndPop();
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
        body: _EdgeSwipeBack(
          // 有改动时 canPop 为 false，iOS 的左边缘返回手势整个失效，连确认框都不弹
          enabled: _isDirty && defaultTargetPlatform == TargetPlatform.iOS,
          onSwipe: _confirmDiscardAndPop,
          child: GlassBackground(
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
                          onTap: () {
                            if (_isDirty) {
                              _confirmDiscardAndPop();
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
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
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
                  if (defaultTargetPlatform == TargetPlatform.iOS &&
                      MediaQuery.viewInsetsOf(context).bottom > 0 &&
                      _numericFocusNodes.any((n) => n.hasFocus))
                    _KeyboardBar(
                      nextLabel: loc.vaultEditKeyboardNext,
                      doneLabel: loc.vaultEditKeyboardDone,
                      onNext: () => FocusScope.of(context).nextFocus(),
                      onDone: () => FocusScope.of(context).unfocus(),
                    ),
                ],
              ),
            ),
          ),
        ),
        ),
        ),
      ),
    );
  }

  /// 自定义字段段：四种条目共用
  List<Widget> _customFieldsSection(AppLocalizations loc) {
    return [
      _BiSectionHeader(
        zh: loc.vaultDetailSectionCustom,
        en: 'CUSTOM FIELDS',
      ),
      GlassCard(
        child: Column(
          children: [
            for (final field in _customFields)
              _CustomFieldRow(
                key: ObjectKey(field),
                field: field,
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
              ),
            _AddRow(
              label: loc.vaultEditAddCustomField,
              isLast: true,
              onTap: () => setState(() {
                final field = _CustomFieldDraft();
                _watchEdits(field.name);
                _watchEdits(field.value);
                _customFields.add(field);
                _isDirty = true;
              }),
            ),
          ],
        ),
      ),
    ];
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
                            label: loc.vaultA11yRemove,
                            top: 14,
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
                        label: _showPassword
                            ? loc.vaultA11yHide
                            : loc.vaultA11yShow,
                        top: _InlineIcon.inputLineTop,
                        onTap: () =>
                            setState(() => _showPassword = !_showPassword),
                      ),
                      _InlineIcon(
                        icon: Icons.refresh_rounded,
                        label: loc.vaultA11yGeneratePassword,
                        top: _InlineIcon.inputLineTop,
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
                  focusNode: _totpFocus,
                  hint: loc.vaultEditTotpHint,
                  mono: true,
                  isLast: true,
                  trailing: _CompactIcon(
                    icon: Icons.qr_code_scanner_rounded,
                    label: loc.vaultA11yScanQr,
                    top: 14,
                    onTap: () async {
                      final result = await Navigator.of(context)
                          .push<TotpScanResult>(
                        MaterialPageRoute(
                          builder: (_) => const TotpScannerScreen(),
                        ),
                      );
                      if (!context.mounted || result == null) return;
                      if (result.manualEntry) {
                        _totpFocus.requestFocus();
                      } else {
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
          ..._customFieldsSection(loc),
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
                  focusNode: _cardNumberFocus,
                  inputFormatters: [CardNumberFormatter()],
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
                  focusNode: _expMonthFocus,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                ),
                _LabeledFieldRow(
                  icon: Icons.calendar_today_outlined,
                  en: 'EXP YEAR',
                  zh: loc.vaultEditFieldExpYear,
                  controller: _expYearCtrl,
                  hint: loc.vaultEditHintExpYear,
                  keyboard: TextInputType.number,
                  mono: true,
                  focusNode: _expYearFocus,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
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
                  focusNode: _cvvFocus,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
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
          ..._customFieldsSection(loc),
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
          ..._customFieldsSection(loc),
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
          ..._customFieldsSection(loc),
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
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;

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
    this.focusNode,
    this.inputFormatters,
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
                      focusNode: focusNode,
                      inputFormatters: inputFormatters,
                      obscureText: obscure,
                      keyboardType: keyboard,
                      // 输入框下方多留一些：中文键盘的候选栏、数字键盘上方的
                      // “完成”栏都会盖住紧贴键盘的那一行
                      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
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
              // trailing 是图标按钮，自带点按区留白和对齐输入行的上边距
              if (trailing != null) trailing!,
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
  final bool isLast;
  const _AddRow({
    required this.label,
    required this.onTap,
    this.isLast = false,
  });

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

// ── 自定义字段 ────────────────────────────────────────────────────────

/// 编辑中的一个自定义字段。
class _CustomFieldDraft {
  final TextEditingController name;
  final TextEditingController value;

  /// 详情页里是否默认隐藏内容
  bool hidden;

  _CustomFieldDraft()
      : name = TextEditingController(),
        value = TextEditingController(),
        hidden = false;

  _CustomFieldDraft.from(CustomField field)
      : name = TextEditingController(text: field.name),
        value = TextEditingController(text: field.value),
        hidden = field.hidden;

  void dispose() {
    name.dispose();
    value.dispose();
  }
}

class _CustomFieldRow extends StatefulWidget {
  final _CustomFieldDraft field;
  final String nameHint;
  final String valueHint;
  final VoidCallback onToggleHidden;
  final VoidCallback onRemove;

  const _CustomFieldRow({
    super.key,
    required this.field,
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

  _CustomFieldDraft get field => widget.field;
  String get nameHint => widget.nameHint;
  String get valueHint => widget.valueHint;
  VoidCallback get onToggleHidden => widget.onToggleHidden;
  VoidCallback get onRemove => widget.onRemove;

  @override
  void initState() {
    super.initState();
    _valueFocus.addListener(_onFocusChange);
  }

  void _onFocusChange() => setState(() {});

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
    final obscure = field.hidden &&
        !_valueFocus.hasFocus &&
        !field.value.text.contains('\n');
    final loc = AppLocalizations.of(context);
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.tune_rounded,
                  size: 16, color: GlassColors.ink35),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: field.name,
                      textInputAction: TextInputAction.next,
                      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: GlassColors.ink55,
                        height: 1.2,
                      ),
                      decoration: InputDecoration(
                        hintText: nameHint,
                        hintStyle: const TextStyle(
                          fontSize: 11.5,
                          color: GlassColors.ink30,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: field.value,
                      focusNode: _valueFocus,
                      obscureText: obscure,
                      maxLines: obscure ? 1 : null,
                      autocorrect: false,
                      enableSuggestions: false,
                      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: GlassColors.ink,
                        fontFamily: kMonoFamily,
                        letterSpacing: 0.1,
                        height: 1.2,
                      ),
                      decoration: InputDecoration(
                        hintText: valueHint,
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
              _InlineIcon(
                icon: field.hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                label: field.hidden ? loc.vaultA11yShow : loc.vaultA11yHide,
                onTap: onToggleHidden,
              ),
              _CompactIcon(
                icon: Icons.remove_circle_outline_rounded,
                label: loc.vaultA11yRemove,
                color: GlassColors.warn,
                onTap: onRemove,
              ),
            ],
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
    Widget button(String label, VoidCallback onTap, {bool bold = false}) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
              color: GlassColors.ink,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xF2F8F8FA),
        border: Border(top: BorderSide(color: GlassColors.ink08, width: 0.5)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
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

/// 页面左边缘的右滑手势。只在系统的返回手势失效时启用（见调用处）。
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
    return Stack(
      children: [
        widget.child,
        if (widget.enabled)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 20,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: (_) => _dragged = 0,
              onHorizontalDragUpdate: (d) => _dragged += d.delta.dx,
              onHorizontalDragEnd: (d) {
                if (_dragged > 60 || (d.primaryVelocity ?? 0) > 300) {
                  widget.onSwipe();
                }
              },
            ),
          ),
      ],
    );
  }
}

// ── 28×28 圆角灰底图标按钮（用于 TOTP 扫码等强调场景）───────────────

class _CompactIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  /// 灰底方块上方的留白。点按区宽 40，高至少 40；默认上下居中。
  final double top;

  const _CompactIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = GlassColors.ink55,
    this.top = (kMinTapTarget - 28) / 2,
  });

  @override
  Widget build(BuildContext context) {
    return GlassTapTarget(
      label: label,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(
          top: top,
          bottom: top >= kMinTapTarget - 28 ? 0 : kMinTapTarget - 28 - top,
        ),
        child: SizedBox(
          width: kMinTapTarget,
          child: Center(
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: GlassColors.ink05,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 14, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

// ── 内联无底图标（用于密码可见/重新生成）─────────────────────────

class _InlineIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// 图标上方的留白，点按区 40×40；默认上下居中。
  final double top;

  /// 字段行里和左侧图标对齐到输入行时用的 [top]：左侧图标块（14 + 16）和这个
  /// 40 高的点按区都在行里上下居中，图标要落在同一高度。
  static const double inputLineTop = 19;

  const _InlineIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.top = (kMinTapTarget - 16) / 2,
  });

  @override
  Widget build(BuildContext context) {
    return GlassTapTarget(
      label: label,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(top: top, bottom: kMinTapTarget - 16 - top),
        child: SizedBox(
          width: kMinTapTarget,
          child: Icon(icon, size: 16, color: GlassColors.ink50),
        ),
      ),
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
