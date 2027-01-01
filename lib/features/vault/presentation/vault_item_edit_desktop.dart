part of 'vault_item_edit_screen.dart';

/// 电脑上的编辑页（界面稿 D10）：在密码库的右页里直接改，左边的列表还在。
extension _DesktopEditor on _VaultItemEditScreenState {
  /// 右边两格并排的间距
  static const double _gap = 16;

  Widget _desktopPage(
    AppLocalizations loc, {
    required Color ground,
    required KeyPalette palette,
    required KeyShape shape,
    required Widget? icon,
  }) {
    final ink = palette.ink;
    final solid = _isDirty || _saving;
    final saveInk = !solid
        ? ink
        : ink.computeLuminance() > .5
            ? ground
            : Colors.white;
    const side = 22.0;
    const iconSize = 64.0;
    final styles = _TitleField.stylesOf(context, ink, 34);
    return ColoredBox(
      color: ground,
      child: Stack(
        children: [
          Positioned.fill(
            bottom: null,
            child: SizedBox(
              height: 230,
              child: ClipRect(
                child: ListenableBuilder(
                  listenable: _titleCtrl,
                  builder: (context, _) => _HeroKey(
                    shape: shape,
                    palette: palette,
                    size: .95,
                    end: 225,
                    top: 70,
                    titleStart: side + 12 + iconSize + 16,
                    title: _titleCtrl.text.isEmpty
                        ? TextSpan(
                            text: loc.vaultEditFieldTitleHint,
                            style: styles.hint,
                          )
                        : TextSpan(text: _titleCtrl.text, style: styles.text),
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(side, side, side, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    DesktopHover(
                      child: GlassPill(
                        onTap: _cancel,
                        color: tileButtonFill(ink),
                        child: _PillLabel(
                          loc.vaultEditNavCancel,
                          TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                      ),
                    ),
                    DesktopHover(
                      enabled: !_saving,
                      child: GlassPill(
                        onTap: _saving ? null : _save,
                        color: solid ? ink : tileButtonFill(ink),
                        child: _saving
                            ? SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: saveInk,
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _PillLabel(
                                    loc.vaultEditNavSave,
                                    context.appTitle(16, color: saveInk),
                                  ),
                                  const SizedBox(width: 8),
                                  ExcludeSemantics(
                                    child: Text(
                                      desktopKeyLabel('S'),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: saveInk.withValues(alpha: .6),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(side + 12, 18, side, 18),
                child: Row(
                  children: [
                    _IconButton(
                      size: iconSize,
                      ink: ink,
                      icon: icon,
                      onTap: _pickIcon,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _TitleField(
                        fieldKey: _titleKey,
                        controller: _titleCtrl,
                        ink: ink,
                        size: 34,
                        autofocus: widget.existing == null,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(side, 0, side, side),
                  child: Material(
                    color: context.skin.bg,
                    borderRadius: BorderRadius.circular(30),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Expanded(
                          child: BookFade(
                            height: 28,
                            child: SingleChildScrollView(
                              controller: _scrollCtrl,
                              padding:
                                  const EdgeInsets.fromLTRB(26, 22, 26, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: _desktopFields(loc, ground, ink),
                              ),
                            ),
                          ),
                        ),
                        _desktopFooter(loc),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 卡片底部固定的一行：加自定义字段、移入废纸篓
  Widget _desktopFooter(AppLocalizations loc) {
    final skin = context.skin;
    final item = widget.existing?.item;
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 4, 26, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: _FooterAction(
              icon: Icons.add_rounded,
              label: loc.vaultEditAddCustomField,
              color: skin.accentText,
              onTap: _addCustomField,
            ),
          ),
          const SizedBox(width: 16),
          if (item != null)
            Flexible(
              child: _FooterAction(
                icon: Icons.delete_outline_rounded,
                label: loc.vaultListTrashConfirm,
                color: skin.textSecondary,
                onTap: () async {
                  if (await moveToTrash(context, ref, item) && mounted) {
                    _close();
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _pair(Widget a, Widget b) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: a),
          const SizedBox(width: _gap),
          Expanded(child: b),
        ],
      );

  List<Widget> _desktopFields(AppLocalizations loc, Color ground, Color ink) {
    final notes = _type == VaultItemType.secureNote ? null : _notesOf(_type);
    final rows = <Widget>[
      // 类型只有新建时能切换
      if (widget.existing == null)
        KeySegmented<VaultItemType>(
          options: _typeOptions(loc),
          value: _type,
          onChanged: _setType,
        ),
      ...switch (_type) {
        VaultItemType.login => _desktopLogin(loc, ground, ink),
        VaultItemType.card => _desktopCard(loc),
        VaultItemType.identity => _desktopIdentity(loc),
        VaultItemType.secureNote => [
            _BoxField(
              label: loc.vaultEditSectionNoteContent,
              controller: _noteCtrl,
              hint: loc.vaultEditHintSecureNote,
              secret: true,
              minLines: 8,
              maxLines: 16,
              validator: (_) => _noteError(loc),
            ),
          ],
      },
      _pair(
        _CategoryBox(value: _categoryId, onChanged: _setCategory),
        _FavoriteBox(value: _favorite, onChanged: _setFavorite),
      ),
      if (notes != null)
        _BoxField(
          key: ObjectKey(notes),
          label: loc.vaultEditSectionNotes,
          controller: notes,
          hint: loc.vaultEditNotesHint,
          secret: true,
          minLines: 2,
          maxLines: 8,
        ),
      if (_customFields.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FieldLabel(loc.vaultDetailSectionCustom),
            for (final (i, field) in _customFields.indexed)
              _customFieldRow(loc, i, field, side: 0),
          ],
        ),
    ];
    return [
      for (final (i, row) in rows.indexed) ...[
        if (i > 0) const SizedBox(height: 14),
        row,
      ],
    ];
  }

  List<Widget> _desktopLogin(AppLocalizations loc, Color ground, Color ink) {
    Widget url(int i) => _BoxField(
          key: ObjectKey(_urlCtrls[i]),
          label: loc.vaultEditLabelUrl,
          controller: _urlCtrls[i],
          hint: 'https://example.com',
          literal: true,
          trailing: [
            if (i > 0)
              _FieldIcon(
                icon: Icons.remove_rounded,
                label: loc.vaultA11yRemove,
                onTap: () => _removeUrl(i),
              )
            else
              _FieldIcon(
                icon: Icons.add_rounded,
                label: loc.vaultEditAddUrl,
                onTap: _addUrl,
              ),
          ],
        );
    return [
      _pair(
        _BoxField(
          label: loc.vaultEditFieldUsername,
          controller: _usernameCtrl,
          hint: 'user@example.com',
          literal: true,
        ),
        url(0),
      ),
      for (var i = 1; i < _urlCtrls.length; i++) url(i),
      _BoxField(
        label: loc.vaultEditFieldPassword,
        controller: _passwordCtrl,
        hint: loc.vaultEditPasswordHintAutoGenerate,
        literal: true,
        mono: true,
        obscure: !_showPassword,
        inputFormatters: [_noCarriageReturn],
        trailing: [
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
      _BoxField(
        label: loc.vaultEditLabelTotp,
        controller: _totpCtrl,
        focusNode: _totpFocus,
        hint: canReadTotpQr ? loc.desktopTotpHint : loc.vaultTotpEnterManually,
        literal: true,
        mono: true,
        obscure: !_showTotp,
        trailing: [
          _totpEye(loc),
          if (canReadTotpQr) ...[
            _FieldIcon(
              icon: Icons.content_paste_rounded,
              label: loc.shellTotpFromClipboard,
              onTap: _totpFromClipboard,
            ),
            _FieldIcon(
              icon: Icons.image_outlined,
              label: loc.desktopTotpFromImage,
              onTap: _totpFromImage,
            ),
            _FieldIcon(
              icon: Icons.qr_code_scanner_rounded,
              label: loc.vaultA11yScanQr,
              onTap: _scanTotp,
            ),
          ],
        ],
      ),
    ];
  }

  List<Widget> _desktopCard(AppLocalizations loc) {
    return [
      _pair(
        _BoxField(
          label: loc.vaultEditFieldCardholder,
          controller: _cardholderCtrl,
          hint: loc.vaultEditHintCardholderName,
        ),
        _BoxField(
          label: loc.vaultEditFieldCardBrand,
          controller: _brandCtrl,
          hint: loc.vaultEditHintCardBrand,
        ),
      ),
      _BoxField(
        label: loc.vaultEditFieldCardNumber,
        controller: _cardNumberCtrl,
        hint: loc.vaultEditHintCardNumber,
        literal: true,
        mono: true,
        inputFormatters: [CardNumberFormatter()],
      ),
      _pair(
        _pair(
          _BoxField(
            label: loc.vaultEditFieldExpMonth,
            controller: _expMonthCtrl,
            hint: loc.vaultEditHintExpMonth,
            literal: true,
            mono: true,
            inputFormatters: digitFormatters(2),
          ),
          _BoxField(
            label: loc.vaultEditFieldExpYear,
            controller: _expYearCtrl,
            hint: loc.vaultEditHintExpYear,
            literal: true,
            mono: true,
            inputFormatters: digitFormatters(4),
          ),
        ),
        _BoxField(
          label: loc.vaultEditLabelCvv,
          controller: _cvvCtrl,
          hint: loc.vaultEditHintCvv,
          literal: true,
          mono: true,
          obscure: true,
          inputFormatters: digitFormatters(4),
        ),
      ),
    ];
  }

  List<Widget> _desktopIdentity(AppLocalizations loc) => [
        _pair(
          _BoxField(
            label: loc.vaultEditFieldFirstName,
            controller: _firstNameCtrl,
            hint: '',
          ),
          _BoxField(
            label: loc.vaultEditFieldLastName,
            controller: _lastNameCtrl,
            hint: '',
          ),
        ),
        _pair(
          _BoxField(
            label: loc.vaultEditFieldEmail,
            controller: _emailCtrl,
            hint: 'user@example.com',
            literal: true,
          ),
          _BoxField(
            label: loc.vaultEditFieldPhone,
            controller: _phoneCtrl,
            hint: '',
            literal: true,
          ),
        ),
        _BoxField(
          label: loc.vaultEditSectionAddress,
          controller: _addressCtrl,
          hint: loc.vaultEditHintOptional,
          minLines: 1,
          maxLines: 4,
        ),
      ];
}

/// 框的最小高度和圆角，界面稿 44、14 除以 0.88
const double _kBoxHeight = 50;
const double _kBoxRadius = 16;

/// 小字标签在上，浅底的输入框在下，按钮在框里靠行尾。
class _BoxField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;

  /// 账号、密码、网址这类要逐字照抄的内容，见 [_LabeledFieldRow.literal]
  final bool literal;
  final bool mono;
  final bool obscure;

  /// 见 [_NoteBox.secret]
  final bool secret;
  final int minLines;
  final int maxLines;
  final List<Widget> trailing;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;

  const _BoxField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.literal = false,
    this.mono = false,
    this.obscure = false,
    this.secret = false,
    this.minLines = 1,
    this.maxLines = 1,
    this.trailing = const [],
    this.focusNode,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final direction = Directionality.of(context);
    final style = TextStyle(
      fontSize: 16,
      height: 22 / 16,
      fontWeight: maxLines > 1 ? FontWeight.w500 : FontWeight.w700,
      color: skin.textPrimary,
      fontFamily: mono ? kMonoFamily : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 6),
        FieldTapTarget(
            child: Container(
          constraints: const BoxConstraints(minHeight: _kBoxHeight),
          padding: EdgeInsetsDirectional.only(
            end: trailing.isEmpty ? 0 : 4,
          ),
          decoration: BoxDecoration(
            color: skin.fillSubtle,
            borderRadius: BorderRadius.circular(_kBoxRadius),
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  label: label,
                  child: SecretCopy(
                    enabled: mono || secret,
                    child: TextFormField(
                      contextMenuBuilder: SecretCopy.menu,
                      controller: controller,
                      focusNode: focusNode,
                      inputFormatters: inputFormatters,
                      validator: validator,
                      obscureText: obscure,
                      minLines: minLines,
                      maxLines: maxLines,
                      autocorrect: !literal,
                      enableSuggestions: !literal,
                      smartDashesType:
                          literal ? SmartDashesType.disabled : null,
                      smartQuotesType:
                          literal ? SmartQuotesType.disabled : null,
                      textDirection: literal ? TextDirection.ltr : null,
                      textAlign: literal && direction == TextDirection.rtl
                          ? TextAlign.right
                          : TextAlign.start,
                      style: style,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        hintText: hint,
                        hintTextDirection: direction,
                        hintMaxLines: 1,
                        hintStyle: style.copyWith(
                          // 提示是普通句子，等宽字体又宽又难读
                          fontFamily: context.uiFamily,
                          fontWeight: FontWeight.w500,
                          color: skin.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ...trailing,
            ],
          ),
        )),
      ],
    );
  }
}

/// 分类：点开是下拉菜单
class _CategoryBox extends ConsumerWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  const _CategoryBox({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    final cats = ref.watch(categoryListProvider).valueOrNull;
    final selected = cats?.where((c) => c.id == value).firstOrNull;
    if (cats != null && value != null && selected == null) {
      // 分类已经被删掉
      WidgetsBinding.instance.addPostFrameCallback((_) => onChanged(null));
    }
    Widget dot(Color color) => Container(
          width: 10,
          height: 10,
          margin: const EdgeInsetsDirectional.only(end: 10),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(loc.vaultEditFieldCategory),
        const SizedBox(height: 6),
        DesktopHover(
          child: PopupMenuButton<_PickResult>(
            tooltip: '',
            useRootNavigator: true,
            position: PopupMenuPosition.under,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            onSelected: (r) => onChanged(r.id),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: const _PickResult(null),
                child: Text(loc.vaultEditCategoryPickerNone),
              ),
              for (final c in cats ?? const <CategoryModel>[])
                PopupMenuItem(
                  value: _PickResult(c.id),
                  child: Row(
                    children: [
                      dot(c.color ?? skin.textTertiary),
                      Flexible(child: Text(c.name)),
                    ],
                  ),
                ),
            ],
            child: Container(
              constraints: const BoxConstraints(minHeight: _kBoxHeight),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: skin.fillSubtle,
                borderRadius: BorderRadius.circular(_kBoxRadius),
              ),
              child: Row(
                children: [
                  if (selected?.color case final color?) dot(color),
                  Expanded(
                    child: Text(
                      selected?.name ?? loc.vaultEditCategoryNone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: selected == null
                            ? skin.textTertiary
                            : skin.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.unfold_more_rounded,
                    size: 20,
                    color: skin.textTertiary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 收藏，和旁边的分类对齐
class _FavoriteBox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _FavoriteBox({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).vaultEditFieldFavorite;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 占住标签的高度，开关和分类框在一条线上
        const ExcludeSemantics(child: _FieldLabel(' ')),
        const SizedBox(height: 6),
        MergeSemantics(
          child: Semantics(
            toggled: value,
            child: SizedBox(
              height: _kBoxHeight,
              child: Row(
                children: [
                  const SizedBox(width: 6),
                  Expanded(
                    child: FitLabel(
                      label,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.skin.textPrimary,
                      ),
                    ),
                  ),
                  GlassSwitch(value: value, onChanged: onChanged),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FooterAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _FooterAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GlassTapTarget(
        label: label,
        onTap: onTap,
        child: SizedBox(
          height: kMinTapTarget,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 7),
              Flexible(
                child: FitLabel(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
