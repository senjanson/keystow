import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/glass.dart';
import '../../categories/providers/category_provider.dart';
import '../../generator/presentation/generator_bottom_sheet.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import 'vault_icon_picker.dart';
import 'widgets/vault_item_icon.dart';
import 'totp_scanner_screen.dart';

const _uuid = Uuid();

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
      c.addListener(_markDirty);
    }
    for (final c in [
      _titleCtrl, _usernameCtrl, _passwordCtrl, _totpCtrl, _loginNotesCtrl,
      _cardholderCtrl, _cardNumberCtrl, _brandCtrl, _expMonthCtrl, _expYearCtrl,
      _cvvCtrl, _cardNotesCtrl, _firstNameCtrl, _lastNameCtrl, _emailCtrl,
      _phoneCtrl, _addressCtrl, _identityNotesCtrl, _noteCtrl,
    ]) {
      c.addListener(_markDirty);
    }
  }

  void _markDirty() {
    if (!_isDirty && mounted) setState(() => _isDirty = true);
  }

  Future<bool> _showDiscardDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('放弃更改？'),
        content: const Text('您有未保存的内容，确定要放弃并返回吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('继续编辑'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('放弃',
                style: TextStyle(color: GlassColors.warn)),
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
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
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
        ref.invalidate(vaultItemDetailProvider(model.id));
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;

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
                  // 顶栏：Cancel / 标题 / Save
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
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: GlassColors.ink60,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Column(
                          children: [
                            Text(
                              isNew ? 'New item' : 'Edit',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: GlassColors.ink,
                              ),
                            ),
                            Text(
                              isNew ? '新建条目' : '编辑',
                              style: const TextStyle(
                                fontSize: 10,
                                color: GlassColors.ink40,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        _BlackPill(
                          onTap: _saving ? null : _save,
                          loading: _saving,
                          label: 'Save',
                        ),
                      ],
                    ),
                  ),

                  // Type segment（仅新建时可切换）
                  if (isNew)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          kHPadding, 12, kHPadding, 0),
                      child: _TypeSegment(
                        value: _type,
                        onChanged: (t) => setState(() {
                          _type = t;
                          _isDirty = true;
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
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  final result = await showIconPicker(
                                    context,
                                    currentType: _iconType,
                                    currentValue: _iconValue,
                                  );
                                  if (result != null) {
                                    setState(() {
                                      _iconType = result.iconType;
                                      _iconValue = result.iconValue;
                                      _isDirty = true;
                                    });
                                  }
                                },
                                child: VaultItemIcon(
                                  iconType: _iconType,
                                  iconValue: _iconValue,
                                  itemType: _type,
                                  size: 48,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: const [
                                        Text(
                                          'TITLE',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            color: GlassColors.ink40,
                                            letterSpacing: 0.6,
                                            height: 1.0,
                                          ),
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          '标题',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            color: GlassColors.ink30,
                                            height: 1.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    TextFormField(
                                      controller: _titleCtrl,
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: GlassColors.ink,
                                        height: 1.2,
                                      ),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                        hintText: 'e.g. GitHub',
                                        hintStyle: TextStyle(
                                          color: GlassColors.ink30,
                                          fontWeight: FontWeight.w400,
                                          height: 1.2,
                                        ),
                                      ),
                                      validator: (v) =>
                                          (v?.trim().isEmpty ?? true)
                                              ? '请输入标题'
                                              : null,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 类型字段
                        ..._buildTypeFields(),

                        // Organise 段
                        const _SectionHeader(en: 'Organise', cn: '归类'),
                        GlassCard(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Column(
                            children: [
                              _CategoryRow(
                                value: _categoryId,
                                onChanged: (v) => setState(() {
                                  _categoryId = v;
                                  _isDirty = true;
                                }),
                              ),
                              GlassRow(
                                icon: Icons.star_outline_rounded,
                                en: 'Favorite',
                                cn: '收藏',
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
    );
  }

  List<Widget> _buildTypeFields() {
    switch (_type) {
      case VaultItemType.login:
        return [
          const _SectionHeader(en: 'Credentials', cn: '凭据'),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                for (int i = 0; i < _urlCtrls.length; i++)
                  _LabeledFieldRow(
                    icon: Icons.link_rounded,
                    en: 'URL',
                    cn: '网址',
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
                  label: 'Add URL',
                  cn: '添加网址',
                  onTap: () => setState(() {
                    final ctrl = TextEditingController();
                    ctrl.addListener(_markDirty);
                    _urlCtrls.add(ctrl);
                    _isDirty = true;
                  }),
                ),
                _LabeledFieldRow(
                  icon: Icons.person_outline_rounded,
                  en: 'Username',
                  cn: '用户名',
                  controller: _usernameCtrl,
                  hint: 'user@example.com',
                  mono: true,
                ),
                _LabeledFieldRow(
                  icon: Icons.lock_outline_rounded,
                  en: 'Password',
                  cn: '密码',
                  controller: _passwordCtrl,
                  hint: '••••••••',
                  mono: true,
                  obscure: !_showPassword,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CompactIcon(
                        icon: _showPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        onTap: () =>
                            setState(() => _showPassword = !_showPassword),
                      ),
                      _CompactIcon(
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
                  cn: '动态码',
                  controller: _totpCtrl,
                  hint: 'Optional · 可选',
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
          const _SectionHeader(en: 'Notes', cn: '备注'),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _MultilineFieldRow(
              icon: Icons.note_outlined,
              en: 'Note',
              cn: '备注',
              controller: _loginNotesCtrl,
              hint: 'Optional · 可选',
            ),
          ),
        ];

      case VaultItemType.card:
        return [
          const _SectionHeader(en: 'Card', cn: '卡片'),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                _LabeledFieldRow(
                  icon: Icons.person_outline_rounded,
                  en: 'Cardholder',
                  cn: '持卡人',
                  controller: _cardholderCtrl,
                  hint: 'Name on card',
                ),
                _LabeledFieldRow(
                  icon: Icons.credit_card_rounded,
                  en: 'Number',
                  cn: '卡号',
                  controller: _cardNumberCtrl,
                  hint: '0000 0000 0000 0000',
                  keyboard: TextInputType.number,
                  mono: true,
                ),
                _LabeledFieldRow(
                  icon: Icons.payment_rounded,
                  en: 'Brand',
                  cn: '品牌',
                  controller: _brandCtrl,
                  hint: 'Visa / MasterCard…',
                ),
                _LabeledFieldRow(
                  icon: Icons.calendar_today_outlined,
                  en: 'Exp month',
                  cn: '有效月',
                  controller: _expMonthCtrl,
                  hint: 'MM',
                  keyboard: TextInputType.number,
                  mono: true,
                ),
                _LabeledFieldRow(
                  icon: Icons.calendar_today_outlined,
                  en: 'Exp year',
                  cn: '有效年',
                  controller: _expYearCtrl,
                  hint: 'YYYY',
                  keyboard: TextInputType.number,
                  mono: true,
                ),
                _LabeledFieldRow(
                  icon: Icons.security_rounded,
                  en: 'CVV',
                  cn: '安全码',
                  controller: _cvvCtrl,
                  hint: '•••',
                  keyboard: TextInputType.number,
                  obscure: true,
                  mono: true,
                  isLast: true,
                ),
              ],
            ),
          ),
          const _SectionHeader(en: 'Notes', cn: '备注'),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _MultilineFieldRow(
              icon: Icons.note_outlined,
              en: 'Note',
              cn: '备注',
              controller: _cardNotesCtrl,
              hint: 'Optional · 可选',
            ),
          ),
        ];

      case VaultItemType.identity:
        return [
          const _SectionHeader(en: 'Identity', cn: '身份'),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                _LabeledFieldRow(
                  icon: Icons.badge_outlined,
                  en: 'First name',
                  cn: '名',
                  controller: _firstNameCtrl,
                  hint: '',
                ),
                _LabeledFieldRow(
                  icon: Icons.badge_outlined,
                  en: 'Last name',
                  cn: '姓',
                  controller: _lastNameCtrl,
                  hint: '',
                ),
                _LabeledFieldRow(
                  icon: Icons.alternate_email_rounded,
                  en: 'Email',
                  cn: '邮箱',
                  controller: _emailCtrl,
                  keyboard: TextInputType.emailAddress,
                  hint: 'user@example.com',
                  mono: true,
                ),
                _LabeledFieldRow(
                  icon: Icons.phone_outlined,
                  en: 'Phone',
                  cn: '手机',
                  controller: _phoneCtrl,
                  keyboard: TextInputType.phone,
                  hint: '',
                  mono: true,
                  isLast: true,
                ),
              ],
            ),
          ),
          const _SectionHeader(en: 'Address', cn: '地址'),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _MultilineFieldRow(
              icon: Icons.location_on_outlined,
              en: 'Address',
              cn: '地址',
              controller: _addressCtrl,
              hint: 'Optional · 可选',
            ),
          ),
          const _SectionHeader(en: 'Notes', cn: '备注'),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _MultilineFieldRow(
              icon: Icons.note_outlined,
              en: 'Note',
              cn: '备注',
              controller: _identityNotesCtrl,
              hint: 'Optional · 可选',
            ),
          ),
        ];

      case VaultItemType.secureNote:
        return [
          const _SectionHeader(en: 'Note', cn: '备注内容'),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: TextFormField(
              controller: _noteCtrl,
              maxLines: 12,
              minLines: 6,
              style: const TextStyle(
                fontSize: 14,
                color: GlassColors.ink,
                height: 1.5,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintText: '在此输入加密备注内容…',
                hintStyle: TextStyle(color: GlassColors.ink30),
              ),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? '请输入内容' : null,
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
    const items = <(VaultItemType, String, String)>[
      (VaultItemType.login, 'Login', '登录'),
      (VaultItemType.card, 'Card', '卡'),
      (VaultItemType.identity, 'Identity', '身份'),
      (VaultItemType.secureNote, 'Note', '备注'),
    ];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: GlassColors.ink06,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (final (t, en, cn) in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(t),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: value == t ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        en,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: value == t
                              ? GlassColors.ink
                              : GlassColors.ink55,
                        ),
                      ),
                      Text(
                        cn,
                        style: const TextStyle(
                          fontSize: 9,
                          color: GlassColors.ink40,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── 段标题 ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String en;
  final String cn;
  const _SectionHeader({required this.en, required this.cn});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHPadding + 4, 14, kHPadding + 4, 6),
      child: Row(
        children: [
          Text(
            en.toUpperCase(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: GlassColors.ink40,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            cn,
            style: const TextStyle(fontSize: 10.5, color: GlassColors.ink30),
          ),
        ],
      ),
    );
  }
}

// ── 字段行：左 icon + 上 label / 下 输入 + 右 trailing ────────────────

class _LabeledFieldRow extends StatelessWidget {
  final IconData icon;
  final String en;
  final String cn;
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
    required this.cn,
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
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: GlassColors.ink06, width: 0.5),
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标签行：icon 占位 + label
          Padding(
            padding: const EdgeInsets.only(left: 30),
            child: Row(
              children: [
                Text(
                  en.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: GlassColors.ink40,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  cn,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: GlassColors.ink30,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          // 输入行：icon + 输入框 + trailing
          Row(
            children: [
              Icon(icon, size: 18, color: GlassColors.ink45),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboard,
                  textAlignVertical: TextAlignVertical.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: GlassColors.ink,
                    fontFamily: mono ? kMonoFamily : null,
                    letterSpacing: mono ? -0.1 : -0.2,
                    height: 1.2,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: hint,
                    hintStyle: const TextStyle(
                      color: GlassColors.ink30,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ],
      ),
    );
  }
}

class _MultilineFieldRow extends StatelessWidget {
  final IconData icon;
  final String en;
  final String cn;
  final TextEditingController controller;
  final String hint;

  const _MultilineFieldRow({
    required this.icon,
    required this.en,
    required this.cn,
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 30),
            child: Row(
              children: [
                Text(
                  en.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: GlassColors.ink40,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  cn,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: GlassColors.ink30,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, size: 18, color: GlassColors.ink45),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  maxLines: 4,
                  minLines: 1,
                  style: const TextStyle(
                    fontSize: 14,
                    color: GlassColors.ink,
                    height: 1.5,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: hint,
                    hintStyle: const TextStyle(color: GlassColors.ink30),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddRow extends StatelessWidget {
  final String label;
  final String cn;
  final VoidCallback onTap;
  const _AddRow({required this.label, required this.cn, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: GlassColors.ink06, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.add_rounded, size: 16, color: GlassColors.ink60),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: GlassColors.ink60,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              cn,
              style: const TextStyle(fontSize: 11, color: GlassColors.ink35),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  const _CompactIcon({
    required this.icon,
    required this.onTap,
    this.color = GlassColors.ink60,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(left: 4),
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
        final detail = selected?.name ?? 'None · 无';

        return GlassRow(
          icon: Icons.folder_outlined,
          en: 'Category',
          cn: '分类',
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
            const Text(
              'Choose category',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: GlassColors.ink,
              ),
            ),
            const Text(
              '选择分类',
              style: TextStyle(fontSize: 11, color: GlassColors.ink40),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.block_rounded,
                  size: 20, color: GlassColors.ink60),
              title: const Text('None · 无'),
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
                  child: Icon(c.iconData, size: 16, color: GlassColors.ink),
                ),
                title: Text(c.name),
                trailing: current == c.id
                    ? const Icon(Icons.check_rounded,
                        size: 18, color: GlassColors.ink)
                    : null,
                onTap: () =>
                    Navigator.pop(context, _PickResult(c.id as String)),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ── 黑色 Save pill ──────────────────────────────────────────────────

class _BlackPill extends StatelessWidget {
  final VoidCallback? onTap;
  final bool loading;
  final String label;
  const _BlackPill({
    required this.onTap,
    required this.loading,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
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
              color: onTap == null ? GlassColors.ink50 : GlassColors.ink,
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
