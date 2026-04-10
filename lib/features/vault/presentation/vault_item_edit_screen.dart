import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/colors.dart';
import '../../categories/providers/category_provider.dart';
import '../../generator/presentation/generator_bottom_sheet.dart';
import '../domain/vault_item_model.dart';
import '../providers/vault_providers.dart';
import '../presentation/vault_icon_picker.dart';
import '../presentation/widgets/vault_item_icon.dart';
import '../presentation/totp_scanner_screen.dart';

const _uuid = Uuid();

class VaultItemEditScreen extends ConsumerStatefulWidget {
  /// null = 新建；非 null = 编辑
  final VaultItemDetail? existing;

  const VaultItemEditScreen({super.key, this.existing});

  @override
  ConsumerState<VaultItemEditScreen> createState() => _VaultItemEditScreenState();
}

class _VaultItemEditScreenState extends ConsumerState<VaultItemEditScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  bool _isDirty = false;

  // 通用字段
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

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _type = ex?.item.type ?? VaultItemType.login;
    _titleCtrl = TextEditingController(text: ex?.item.title ?? '');
    _categoryId = ex?.item.categoryId;
    _iconType = ex?.item.iconType ?? VaultIconType.auto;
    _iconValue = ex?.item.iconValue;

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

    // 所有初始值设置完毕后，再注册监听，避免初始化触发 dirty
    for (final c in _urlCtrls) { c.addListener(_markDirty); }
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
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('放弃'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  void dispose() {
    for (final c in _urlCtrls) { c.dispose(); }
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

      // 构建 subtitle（列表展示摘要）
      String? subtitle;
      String plainJson;
      switch (_type) {
        case VaultItemType.login:
          subtitle = _usernameCtrl.text.trim().isEmpty ? null : _usernameCtrl.text.trim();
          final loginData = LoginData(
            urls: _urlCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList(),
            username: _usernameCtrl.text.trim().isEmpty ? null : _usernameCtrl.text.trim(),
            password: _passwordCtrl.text.isEmpty ? null : _passwordCtrl.text,
            totp: _totpCtrl.text.trim().isEmpty ? null : _totpCtrl.text.trim(),
            notes: _loginNotesCtrl.text.trim().isEmpty ? null : _loginNotesCtrl.text.trim(),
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
          subtitle = _cardholderCtrl.text.trim().isEmpty ? null : _cardholderCtrl.text.trim();
          final cardData = CardData(
            cardholderName: _cardholderCtrl.text.trim().isEmpty ? null : _cardholderCtrl.text.trim(),
            number: _cardNumberCtrl.text.trim().isEmpty ? null : _cardNumberCtrl.text.trim(),
            brand: _brandCtrl.text.trim().isEmpty ? null : _brandCtrl.text.trim(),
            expMonth: _expMonthCtrl.text.trim().isEmpty ? null : _expMonthCtrl.text.trim(),
            expYear: _expYearCtrl.text.trim().isEmpty ? null : _expYearCtrl.text.trim(),
            cvv: _cvvCtrl.text.isEmpty ? null : _cvvCtrl.text,
            notes: _cardNotesCtrl.text.trim().isEmpty ? null : _cardNotesCtrl.text.trim(),
          );
          plainJson = VaultItemDetail(
            item: VaultItemModel(id: '', type: VaultItemType.card, title: '', isFavorite: false, createdAt: now, updatedAt: now, useCount: 0),
            cardData: cardData,
          ).toEncryptedJson();
        case VaultItemType.identity:
          subtitle = [_firstNameCtrl.text.trim(), _lastNameCtrl.text.trim()]
              .where((s) => s.isNotEmpty)
              .join(' ');
          if (subtitle.isEmpty) subtitle = null;
          final identityData = IdentityData(
            firstName: _firstNameCtrl.text.trim().isEmpty ? null : _firstNameCtrl.text.trim(),
            lastName: _lastNameCtrl.text.trim().isEmpty ? null : _lastNameCtrl.text.trim(),
            email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
            phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
            address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
            notes: _identityNotesCtrl.text.trim().isEmpty ? null : _identityNotesCtrl.text.trim(),
          );
          plainJson = VaultItemDetail(
            item: VaultItemModel(id: '', type: VaultItemType.identity, title: '', isFavorite: false, createdAt: now, updatedAt: now, useCount: 0),
            identityData: identityData,
          ).toEncryptedJson();
        case VaultItemType.secureNote:
          subtitle = null;
          final noteData = SecureNoteData(notes: _noteCtrl.text);
          plainJson = VaultItemDetail(
            item: VaultItemModel(id: '', type: VaultItemType.secureNote, title: '', isFavorite: false, createdAt: now, updatedAt: now, useCount: 0),
            secureNoteData: noteData,
          ).toEncryptedJson();
      }

      final model = VaultItemModel(
        id: ex?.item.id ?? _uuid.v4(),
        categoryId: _categoryId,
        type: _type,
        title: _titleCtrl.text.trim(),
        subtitle: subtitle,
        isFavorite: ex?.item.isFavorite ?? false,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;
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
        backgroundColor: colors.background,
        appBar: AppBar(
          title: Text(isNew ? '新建密码' : '编辑密码'),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('保存'),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 类型选择
              if (isNew) ...[
                _SectionLabel('类型'),
                _TypeSelector(value: _type, onChanged: (t) => setState(() { _type = t; _isDirty = true; }), colors: colors),
                const SizedBox(height: 16),
              ],

              // 图标
              _SectionLabel('图标'),
              _IconPickerTile(
                iconType: _iconType,
                iconValue: _iconValue,
                itemType: _type,
                colors: colors,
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
              ),
              const SizedBox(height: 16),

              // 标题
              _SectionLabel('标题'),
              _InputCard(
                controller: _titleCtrl,
                hintText: '例：GitHub',
                colors: colors,
                validator: (v) => (v?.trim().isEmpty ?? true) ? '请输入标题' : null,
              ),
              const SizedBox(height: 16),

              // 分类
              _SectionLabel('分类'),
              _CategoryPicker(
                value: _categoryId,
                colors: colors,
                onChanged: (v) => setState(() { _categoryId = v; _isDirty = true; }),
              ),
              const SizedBox(height: 16),

              // 类型专属字段
              _SectionLabel('详细信息'),
              _buildTypeFields(colors),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeFields(dynamic colors) {
    switch (_type) {
      case VaultItemType.login:
        return _LoginForm(
          urlCtrls: _urlCtrls,
          onAddUrl: () => setState(() {
            final ctrl = TextEditingController();
            ctrl.addListener(_markDirty);
            _urlCtrls.add(ctrl);
            _isDirty = true;
          }),
          onRemoveUrl: (i) => setState(() {
            _urlCtrls[i].dispose();
            _urlCtrls.removeAt(i);
            _isDirty = true;
          }),
          usernameCtrl: _usernameCtrl,
          passwordCtrl: _passwordCtrl,
          totpCtrl: _totpCtrl,
          notesCtrl: _loginNotesCtrl,
          showPassword: _showPassword,
          onTogglePassword: () => setState(() => _showPassword = !_showPassword),
          onGeneratorTap: () async {
            final pwd = await GeneratorBottomSheet.show(context);
            if (pwd != null) _passwordCtrl.text = pwd;
          },
          onScanTotp: () async {
            final result = await Navigator.of(context).push<TotpScanResult>(
              MaterialPageRoute(builder: (_) => const TotpScannerScreen()),
            );
            if (result != null) {
              _totpCtrl.text = result.secret;
              // 若标题为空，用 issuer 或 account 自动填入
              if (_titleCtrl.text.trim().isEmpty) {
                _titleCtrl.text = result.issuer ?? result.account ?? '';
              }
              if (_usernameCtrl.text.trim().isEmpty && result.account != null) {
                _usernameCtrl.text = result.account!;
              }
            }
          },
          colors: colors,
        );
      case VaultItemType.card:
        return _CardForm(
          cardholderCtrl: _cardholderCtrl,
          numberCtrl: _cardNumberCtrl,
          brandCtrl: _brandCtrl,
          expMonthCtrl: _expMonthCtrl,
          expYearCtrl: _expYearCtrl,
          cvvCtrl: _cvvCtrl,
          notesCtrl: _cardNotesCtrl,
          colors: colors,
        );
      case VaultItemType.identity:
        return _IdentityForm(
          firstNameCtrl: _firstNameCtrl,
          lastNameCtrl: _lastNameCtrl,
          emailCtrl: _emailCtrl,
          phoneCtrl: _phoneCtrl,
          addressCtrl: _addressCtrl,
          notesCtrl: _identityNotesCtrl,
          colors: colors,
        );
      case VaultItemType.secureNote:
        return _SecureNoteForm(noteCtrl: _noteCtrl, colors: colors);
    }
  }
}

// ── 类型选择 ─────────────────────────────────────────────────────────

class _TypeSelector extends StatelessWidget {
  final VaultItemType value;
  final ValueChanged<VaultItemType> onChanged;
  final dynamic colors;
  const _TypeSelector({required this.value, required this.onChanged, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: VaultItemType.values.map((t) {
          final selected = t == value;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(t),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? colors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  t.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: selected ? colors.onPrimary : colors.onSurface,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── 分类选择 ─────────────────────────────────────────────────────────

class _CategoryPicker extends ConsumerWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  final dynamic colors;
  const _CategoryPicker({required this.value, required this.onChanged, required this.colors});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoryListProvider);
    return catsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (cats) {
        // 如果当前选中的分类已被删除，重置为 null
        final effectiveValue =
            (value != null && cats.any((c) => c.id == value)) ? value : null;
        if (effectiveValue != value) {
          WidgetsBinding.instance.addPostFrameCallback((_) => onChanged(null));
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String?>(
              value: effectiveValue,
              isExpanded: true,
              hint: const Text('无分类'),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('无分类')),
                ...cats.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
              ],
              onChanged: onChanged,
            ),
          ),
        );
      },
    );
  }
}

// ── 通用组件 ─────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final dynamic colors;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final int? maxLines;

  const _InputCard({
    required this.controller,
    required this.hintText,
    required this.colors,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.suffix,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        maxLines: obscureText ? 1 : maxLines,
        validator: validator,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: TextStyle(color: colors.onSurface.withValues(alpha: 0.3)),
          suffixIcon: suffix,
        ),
      ),
    );
  }
}

// ── Login 表单 ───────────────────────────────────────────────────────

class _LoginForm extends StatelessWidget {
  final List<TextEditingController> urlCtrls;
  final VoidCallback onAddUrl;
  final ValueChanged<int> onRemoveUrl;
  final TextEditingController usernameCtrl, passwordCtrl, totpCtrl, notesCtrl;
  final bool showPassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onGeneratorTap;
  final VoidCallback onScanTotp;
  final dynamic colors;

  const _LoginForm({
    required this.urlCtrls,
    required this.onAddUrl,
    required this.onRemoveUrl,
    required this.usernameCtrl,
    required this.passwordCtrl,
    required this.totpCtrl,
    required this.notesCtrl,
    required this.showPassword,
    required this.onTogglePassword,
    required this.onGeneratorTap,
    required this.onScanTotp,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 多 URL 字段
        for (int i = 0; i < urlCtrls.length; i++) ...[
          Row(
            children: [
              Expanded(
                child: _InputCard(
                  controller: urlCtrls[i],
                  hintText: 'https://example.com',
                  colors: colors,
                  keyboardType: TextInputType.url,
                ),
              ),
              if (urlCtrls.length > 1)
                IconButton(
                  icon: Icon(Icons.remove_circle_outline, color: colors.error, size: 20),
                  tooltip: '移除此网址',
                  onPressed: () => onRemoveUrl(i),
                ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        TextButton.icon(
          icon: const Icon(Icons.add, size: 16),
          label: const Text('添加网址', style: TextStyle(fontSize: 13)),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: onAddUrl,
        ),
        const SizedBox(height: 8),
        _InputCard(controller: usernameCtrl, hintText: '用户名 / 邮箱', colors: colors),
        const SizedBox(height: 8),
        _InputCard(
          controller: passwordCtrl,
          hintText: '密码',
          colors: colors,
          obscureText: !showPassword,
          suffix: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: onTogglePassword,
              ),
              IconButton(
                icon: const Icon(Icons.auto_awesome_outlined),
                tooltip: '生成密码',
                onPressed: onGeneratorTap,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _InputCard(
          controller: totpCtrl,
          hintText: 'TOTP 密钥（可选）',
          colors: colors,
          suffix: IconButton(
            icon: const Icon(Icons.qr_code_scanner_outlined),
            tooltip: '扫描二维码',
            onPressed: onScanTotp,
          ),
        ),
        const SizedBox(height: 8),
        _InputCard(controller: notesCtrl, hintText: '备注（可选）', colors: colors, maxLines: 4),
      ],
    );
  }
}

// ── 图标选择 Tile ────────────────────────────────────────────────────

class _IconPickerTile extends StatelessWidget {
  final VaultIconType iconType;
  final String? iconValue;
  final VaultItemType itemType;
  final dynamic colors;
  final VoidCallback onTap;

  const _IconPickerTile({
    required this.iconType,
    required this.iconValue,
    required this.itemType,
    required this.colors,
    required this.onTap,
  });

  String get _label {
    switch (iconType) {
      case VaultIconType.auto:
        return '默认图标';
      case VaultIconType.preset:
        return iconValue ?? '内置图标';
      case VaultIconType.custom:
        return '自定义图片';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            VaultItemIcon(
              iconType: iconType,
              iconValue: iconValue,
              itemType: itemType,
              size: 44,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _label,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    '点击更换图标',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: colors.onSurface.withValues(alpha: 0.3),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Card 表单 ────────────────────────────────────────────────────────

class _CardForm extends StatelessWidget {
  final TextEditingController cardholderCtrl, numberCtrl, brandCtrl,
      expMonthCtrl, expYearCtrl, cvvCtrl, notesCtrl;
  final dynamic colors;

  const _CardForm({
    required this.cardholderCtrl,
    required this.numberCtrl,
    required this.brandCtrl,
    required this.expMonthCtrl,
    required this.expYearCtrl,
    required this.cvvCtrl,
    required this.notesCtrl,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _InputCard(controller: cardholderCtrl, hintText: '持卡人姓名', colors: colors),
        const SizedBox(height: 8),
        _InputCard(controller: numberCtrl, hintText: '卡号', colors: colors, keyboardType: TextInputType.number),
        const SizedBox(height: 8),
        _InputCard(controller: brandCtrl, hintText: '品牌（Visa / MasterCard…）', colors: colors),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _InputCard(controller: expMonthCtrl, hintText: '月（MM）', colors: colors, keyboardType: TextInputType.number)),
            const SizedBox(width: 8),
            Expanded(child: _InputCard(controller: expYearCtrl, hintText: '年（YYYY）', colors: colors, keyboardType: TextInputType.number)),
          ],
        ),
        const SizedBox(height: 8),
        _InputCard(controller: cvvCtrl, hintText: 'CVV', colors: colors, keyboardType: TextInputType.number, obscureText: true),
        const SizedBox(height: 8),
        _InputCard(controller: notesCtrl, hintText: '备注（可选）', colors: colors, maxLines: 4),
      ],
    );
  }
}

// ── Identity 表单 ────────────────────────────────────────────────────

class _IdentityForm extends StatelessWidget {
  final TextEditingController firstNameCtrl, lastNameCtrl, emailCtrl,
      phoneCtrl, addressCtrl, notesCtrl;
  final dynamic colors;

  const _IdentityForm({
    required this.firstNameCtrl,
    required this.lastNameCtrl,
    required this.emailCtrl,
    required this.phoneCtrl,
    required this.addressCtrl,
    required this.notesCtrl,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _InputCard(controller: firstNameCtrl, hintText: '名', colors: colors)),
            const SizedBox(width: 8),
            Expanded(child: _InputCard(controller: lastNameCtrl, hintText: '姓', colors: colors)),
          ],
        ),
        const SizedBox(height: 8),
        _InputCard(controller: emailCtrl, hintText: '邮箱', colors: colors, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 8),
        _InputCard(controller: phoneCtrl, hintText: '手机号', colors: colors, keyboardType: TextInputType.phone),
        const SizedBox(height: 8),
        _InputCard(controller: addressCtrl, hintText: '地址（可选）', colors: colors, maxLines: 3),
        const SizedBox(height: 8),
        _InputCard(controller: notesCtrl, hintText: '备注（可选）', colors: colors, maxLines: 4),
      ],
    );
  }
}

// ── SecureNote 表单 ──────────────────────────────────────────────────

class _SecureNoteForm extends StatelessWidget {
  final TextEditingController noteCtrl;
  final dynamic colors;
  const _SecureNoteForm({required this.noteCtrl, required this.colors});

  @override
  Widget build(BuildContext context) {
    return _InputCard(
      controller: noteCtrl,
      hintText: '在此输入加密备注内容…',
      colors: colors,
      maxLines: 12,
      validator: (v) => (v?.trim().isEmpty ?? true) ? '请输入内容' : null,
    );
  }
}
