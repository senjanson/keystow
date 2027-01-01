// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonConfirm => 'Confirmar';

  @override
  String get commonDelete => 'Apagar';

  @override
  String get commonDone => 'OK';

  @override
  String get commonCopy => 'Copiar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonNotNow => 'Agora não';

  @override
  String snackCopyFailed(String error) {
    return 'Falha ao copiar: $error';
  }

  @override
  String get navVault => 'Cofre';

  @override
  String get navGenerator => 'Gerador';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get localeSystem => 'Igual ao sistema';

  @override
  String get localeChooseDialogTitle => 'Escolher idioma';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSectionGeneral => 'Geral';

  @override
  String get settingsSectionSecurity => 'Segurança';

  @override
  String get settingsSectionData => 'Dados';

  @override
  String get settingsSectionAbout => 'Sobre';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String get authSetupTitle => 'Definir senha mestra';

  @override
  String get authSetupHelp =>
      'Esta senha desbloqueia todo o seu cofre. Ela não pode ser recuperada.';

  @override
  String get authSetupMasterPasswordLabel => 'Senha mestra';

  @override
  String get authSetupConfirmPasswordLabel => 'Confirmar senha';

  @override
  String get authSetupPasswordTooShort =>
      'A senha deve ter pelo menos 8 caracteres';

  @override
  String get authSetupPasswordRequired => 'Digite uma senha';

  @override
  String get authSetupPasswordMismatch => 'As senhas não coincidem';

  @override
  String get authSetupStrengthLabel => 'Força';

  @override
  String get authSetupStrengthUnknown => 'Não digitada';

  @override
  String get authSetupStrengthWeak => 'Fraca';

  @override
  String get authSetupStrengthFair => 'Razoável';

  @override
  String get authSetupStrengthStrong => 'Forte';

  @override
  String get authSetupStrengthVeryStrong => 'Muito forte';

  @override
  String get authSetupBiometricUnlock => 'Desbloqueio biométrico';

  @override
  String get authSetupBiometricReason =>
      'Confirme sua identidade para ativar o desbloqueio biométrico';

  @override
  String get authSetupBiometricSkipped =>
      'Verificação biométrica cancelada; o desbloqueio biométrico não foi ativado.';

  @override
  String get authSetupCreateButton => 'Criar cofre';

  @override
  String get authLockSubtitle => 'Digite a senha mestra';

  @override
  String get authLockPasswordHint => 'Senha mestra';

  @override
  String get authLockWrongPassword => 'Senha incorreta. Tente novamente';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'Senha incorreta (tentativas com falha: $count)';
  }

  @override
  String authLockThrottled(String wait) {
    return 'Tentativas incorretas demais. Tente novamente em $wait';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      one: '$count segundo',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => 'Desbloquear';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => 'Cofre';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '$count item',
      zero: '0 itens',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'Agrupados';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => 'Recentes';

  @override
  String get vaultListSortAddedTime => 'Mais novos';

  @override
  String get vaultListSortSheetTitle => 'Ordenar';

  @override
  String get vaultListSortLabelGrouped => 'Agrupados';

  @override
  String get vaultListSortLabelAlphabetical => 'Ordem alfabética';

  @override
  String get vaultListSortLabelRecentlyUsed => 'Usados recentemente';

  @override
  String get vaultListSortLabelNewest => 'Mais novos primeiro';

  @override
  String get vaultListFilterAll => 'Todos';

  @override
  String get vaultListOverflowCategories => 'Categorias';

  @override
  String get vaultListOverflowTrash => 'Lixeira';

  @override
  String get vaultListSearchHint => 'Buscar título, usuário ou URL…';

  @override
  String get vaultListSearchEmpty => 'Digite para começar a buscar';

  @override
  String get vaultListSearchNoResult => 'Nenhum item encontrado';

  @override
  String vaultListSearchError(String error) {
    return 'Falha na busca: $error';
  }

  @override
  String get vaultListSectionFavorites => 'Favoritos';

  @override
  String get vaultListSectionOther => 'Outros';

  @override
  String vaultListErrorLoading(String error) {
    return 'Erro: $error';
  }

  @override
  String get vaultListTrashDialogTitle => 'Mover para a Lixeira';

  @override
  String vaultListTrashDialogContent(String title) {
    return '“$title” será movido para a Lixeira. Lá você pode restaurá-lo ou apagá-lo permanentemente.';
  }

  @override
  String get vaultListTrashConfirm => 'Mover para a Lixeira';

  @override
  String vaultListQuickCopyCopied(String label) {
    return 'Copiado: $label (apagado em 30 s)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return 'Falha ao carregar: $error';
  }

  @override
  String get vaultListQuickCopyNoData => 'Não foi possível carregar os dados';

  @override
  String get vaultListQuickCopyNoFields =>
      'Este tipo de item não tem campos de cópia rápida';

  @override
  String get vaultListQuickCopyCopyUsername => 'Copiar nome de usuário';

  @override
  String get vaultListQuickCopyCopyPassword => 'Copiar senha';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'Copiar chave TOTP';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'Copiar número do cartão';

  @override
  String get vaultListQuickCopyCopyCvv => 'Copiar CVV';

  @override
  String get vaultListQuickCopyLabelUsername => 'nome de usuário';

  @override
  String get vaultListQuickCopyLabelPassword => 'senha';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'chave TOTP';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'número do cartão';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => 'Nenhum item ainda';

  @override
  String get vaultListEmptySubtitle =>
      'Toque em + para adicionar seu primeiro item';

  @override
  String get vaultListDbIntegrityTitle =>
      'Falha na verificação de integridade do banco de dados';

  @override
  String get vaultListDbIntegrityContent =>
      'O banco de dados pode estar corrompido.\n\nRecomendamos restaurar a partir de um backup imediatamente ou entrar em contato com o desenvolvedor para obter ajuda.';

  @override
  String get vaultListDbIntegrityIgnore => 'Ignorar';

  @override
  String get vaultListDbIntegrityRestore => 'Restaurar backup';

  @override
  String get vaultListIosBackupTitle => 'Configurar backup automático';

  @override
  String get vaultListIosBackupContent =>
      'Para evitar perda de dados caso o app trave ou seja apagado, recomendamos muito ativar o backup automático agora: escolha uma pasta no app Arquivos (de preferência uma pasta no iCloud Drive ou em um serviço de nuvem de terceiros), e os backups criptografados serão gravados lá automaticamente.\n\nVocê pode mudar isso depois em Ajustes.';

  @override
  String get vaultListIosBackupLater => 'Mais tarde';

  @override
  String get vaultListIosBackupIcloud => 'Ativar iCloud';

  @override
  String get vaultListIosBackupChooseDir => 'Escolher pasta';

  @override
  String get vaultListIosIcloudUnavailable =>
      'O iCloud não está disponível neste dispositivo. Escolha uma pasta externa.';

  @override
  String get vaultListIosIcloudSignIn =>
      'O iCloud não está disponível. Verifique se você iniciou sessão no iCloud com o iCloud Drive ativado. Se ainda assim não funcionar, esta versão do app não tem acesso ao iCloud; escolha uma pasta.';

  @override
  String get vaultListIosIcloudEnabled => 'Backup no iCloud Drive ativado';

  @override
  String get vaultListIosNoDirSelected =>
      'Nenhuma pasta selecionada. Vamos lembrar você na próxima vez que abrir o app.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return 'Backup automático ativado: $dir';
  }

  @override
  String get vaultEditNavCancel => 'Cancelar';

  @override
  String get vaultEditNavSave => 'Salvar';

  @override
  String get vaultEditNavTitleNew => 'Novo item';

  @override
  String get vaultEditNavTitleEdit => 'Editar';

  @override
  String get vaultEditDiscardTitle => 'Descartar alterações?';

  @override
  String get vaultEditDiscardContent =>
      'Você tem alterações não salvas.\nO descarte não pode ser desfeito.';

  @override
  String get vaultEditDiscardKeepEditing => 'Continuar editando';

  @override
  String get vaultEditDiscardConfirm => 'Descartar';

  @override
  String get vaultDraftLossTitle => 'Você tem alterações não salvas';

  @override
  String get vaultDraftLossContent =>
      'Você estava editando um item antes do bloqueio e ele não foi salvo.\nDesbloqueie para continuar editando. Se sair agora, as alterações serão perdidas.';

  @override
  String get vaultDraftLossStay => 'Não sair';

  @override
  String get vaultDraftLossQuit => 'Sair mesmo assim';

  @override
  String get vaultEditLeftoverTitle => 'Alguns conteúdos não serão salvos';

  @override
  String get vaultEditLeftoverBody =>
      'Depois da mudança de tipo, não há lugar para estes conteúdos e eles não serão salvos:';

  @override
  String get vaultEditLeftoverSave => 'Salvar mesmo assim';

  @override
  String vaultEditSaveFailed(String error) {
    return 'Falha ao salvar: $error';
  }

  @override
  String get vaultEditFieldTitle => 'Título';

  @override
  String get vaultEditFieldTitleHint => 'ex.: GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'Digite um título';

  @override
  String get vaultEditTypeLogin => 'Login';

  @override
  String get vaultEditTypeCard => 'Cartão';

  @override
  String get vaultEditTypeIdentity => 'Identidade';

  @override
  String get vaultEditTypeNote => 'Nota';

  @override
  String get vaultEditSectionCredentials => 'Credenciais';

  @override
  String get vaultEditSectionNotes => 'Notas';

  @override
  String get vaultEditSectionCard => 'Cartão';

  @override
  String get vaultEditSectionIdentity => 'Identidade';

  @override
  String get vaultEditSectionAddress => 'Endereço';

  @override
  String get vaultEditSectionNoteContent => 'Nota';

  @override
  String get vaultEditSectionOrganise => 'Organizar';

  @override
  String get vaultEditFieldUsername => 'Nome de usuário';

  @override
  String get vaultEditFieldPassword => 'Senha';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'Nota';

  @override
  String get vaultEditFieldCardholder => 'Titular';

  @override
  String get vaultEditFieldCardNumber => 'Número';

  @override
  String get vaultEditFieldCardBrand => 'Bandeira';

  @override
  String get vaultEditFieldExpMonth => 'Mês de validade';

  @override
  String get vaultEditFieldExpYear => 'Ano de validade';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => 'Nome';

  @override
  String get vaultEditFieldLastName => 'Sobrenome';

  @override
  String get vaultEditFieldEmail => 'E-mail';

  @override
  String get vaultEditFieldPhone => 'Telefone';

  @override
  String get vaultEditFieldAddress => 'Endereço';

  @override
  String get vaultEditHintOptional => 'Opcional';

  @override
  String get vaultEditHintCardholderName => 'Nome no cartão';

  @override
  String get vaultEditHintCardNumber => '0000 0000 0000 0000';

  @override
  String get vaultEditHintCardBrand => 'Visa / Mastercard…';

  @override
  String get vaultEditHintExpMonth => 'MM';

  @override
  String get vaultEditHintExpYear => 'AAAA';

  @override
  String get vaultEditHintCvv => '•••';

  @override
  String get vaultEditHintSecureNote => 'Digite a nota criptografada aqui…';

  @override
  String get vaultEditNoteRequired => 'Digite um conteúdo';

  @override
  String get vaultEditPasswordHintAutoGenerate => 'Toque no botão para gerar';

  @override
  String get vaultEditTotpHint => 'Escaneie o QR ou digite manualmente';

  @override
  String get vaultEditNotesHint => 'Adicionar notas…';

  @override
  String get vaultEditAddUrl => 'Adicionar URL';

  @override
  String get vaultEditFieldCategory => 'Categoria';

  @override
  String get vaultEditFieldFavorite => 'Favorito';

  @override
  String get vaultEditCategoryNone => 'Nenhuma';

  @override
  String get vaultEditCategoryPickerTitle => 'Escolher categoria';

  @override
  String get vaultEditCategoryPickerNone => 'Nenhuma';

  @override
  String vaultDetailLoadError(String error) {
    return 'Falha ao carregar: $error';
  }

  @override
  String get vaultDetailNotFound => 'Item não encontrado';

  @override
  String get vaultDetailSectionCustom => 'Personalizado';

  @override
  String get vaultDetailSectionHistory => 'Histórico';

  @override
  String get vaultDetailFieldWebsite => 'Site';

  @override
  String get vaultDetailFieldExpiry => 'Validade';

  @override
  String get vaultDetailFieldName => 'Nome';

  @override
  String get vaultDetailFieldContent => 'Conteúdo';

  @override
  String get vaultDetailTotpInvalidKey => 'Chave inválida';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return 'Copiado: $label (apagado em 30 s)';
  }

  @override
  String get vaultDetailHistoryLastUsed => 'Último uso';

  @override
  String get vaultDetailHistoryModified => 'Modificado';

  @override
  String get vaultDetailHistoryCreated => 'Criado';

  @override
  String get vaultDetailTimeJustNow => 'agora mesmo';

  @override
  String get vaultDetailMoreTooltip => 'Mais';

  @override
  String get vaultTrashTitle => 'Lixeira';

  @override
  String get vaultTrashEmpty => 'Esvaziar';

  @override
  String get vaultTrashBannerText =>
      'Os itens são apagados automaticamente após 30 dias.';

  @override
  String get vaultTrashEmptyTitle => 'A Lixeira está vazia';

  @override
  String vaultTrashDaysLeft(int days) {
    return 'Dias restantes: $days';
  }

  @override
  String get vaultTrashMenuRestore => 'Restaurar';

  @override
  String get vaultTrashMenuDelete => 'Apagar permanentemente';

  @override
  String get vaultTrashMenuTooltip => 'Ações';

  @override
  String get vaultTrashConfirmEmptyTitle => 'Esvaziar Lixeira';

  @override
  String get vaultTrashConfirmEmptyContent =>
      'Todos os itens da Lixeira serão apagados permanentemente e não poderão ser recuperados.';

  @override
  String get vaultTrashConfirmEmptyAction => 'Esvaziar';

  @override
  String get vaultTrashConfirmDeleteTitle => 'Apagar permanentemente';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '“$title” será apagado permanentemente e não poderá ser recuperado.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '“$title” restaurado';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '“$title” apagado permanentemente';
  }

  @override
  String vaultTrashLoadError(String error) {
    return 'Falha ao carregar: $error';
  }

  @override
  String get vaultHealthTitle => 'Saúde das senhas';

  @override
  String vaultHealthScanError(String error) {
    return 'Falha na verificação: $error';
  }

  @override
  String get vaultHealthScanning => 'Verificando o cofre…';

  @override
  String get vaultHealthHeadlineAllClear => 'Tudo certo';

  @override
  String get vaultHealthHeadlineGood => 'Bom, mas…';

  @override
  String get vaultHealthHeadlineNeedsAttention => 'Requer atenção';

  @override
  String get vaultHealthScoreOf100 => 'DE 100';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return 'Itens que requerem atenção: $issues de $total.';
  }

  @override
  String get vaultHealthStatWeak => 'Fracas';

  @override
  String get vaultHealthStatReused => 'Reutilizadas';

  @override
  String get vaultHealthKindWeak => 'Fraca';

  @override
  String get vaultHealthKindReused => 'Reutilizada';

  @override
  String get vaultHealthKindUnreadable => 'Ilegível';

  @override
  String get vaultHealthAllClearTitle => 'Tudo certo';

  @override
  String get vaultHealthAllClearSubtitle =>
      'Nenhuma senha fraca ou reutilizada encontrada';

  @override
  String get vaultTotpNavCancel => 'Cancelar';

  @override
  String get vaultTotpTitle => 'Escanear QR';

  @override
  String get vaultTotpFrameHint => 'Posicione o código dentro do quadro';

  @override
  String get vaultTotpEnterManually => 'Digitar chave manualmente';

  @override
  String get vaultIconTitle => 'Escolher ícone';

  @override
  String get vaultIconSearchHint => 'Buscar';

  @override
  String get vaultIconTabBrands => 'Marcas';

  @override
  String get vaultIconTabUpload => 'Enviar';

  @override
  String get vaultIconCurrentLabel => 'Atual';

  @override
  String get vaultIconPickFromGallery => 'Escolher da fototeca';

  @override
  String get vaultIconAutoCrop => 'Recortado automaticamente em quadrado';

  @override
  String get vaultIconSelectButton => 'Selecionar foto';

  @override
  String vaultIconUploadError(String error) {
    return 'Falha ao processar a imagem: $error';
  }

  @override
  String get vaultIconResetToAuto => 'Voltar ao ícone automático';

  @override
  String get vaultIconNoMatch => 'Nenhuma marca encontrada';

  @override
  String get vaultIconCropTitle => 'Recortar ícone';

  @override
  String get catTitle => 'Categorias';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorias',
      one: '$count categoria',
      zero: '0 categorias',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '$count item',
      zero: '0 itens',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'Nenhuma categoria ainda';

  @override
  String get catEmptyAddFirst => 'Adicionar primeira categoria';

  @override
  String get catDialogTitleNew => 'Nova categoria';

  @override
  String get catDialogTitleEdit => 'Editar categoria';

  @override
  String get catFieldNameLabel => 'Nome da categoria';

  @override
  String get catFieldNameHint => 'ex.: Trabalho';

  @override
  String get catSectionIcon => 'Ícone';

  @override
  String get catSectionColor => 'Cor';

  @override
  String get catDeleteTitle => 'Apagar categoria';

  @override
  String catDeleteContent(String name) {
    return 'Apagar a categoria “$name”? Os itens desta categoria ficarão sem categoria.';
  }

  @override
  String get genTitle => 'Gerador';

  @override
  String get genCopiedSnack => 'Copiado · apagado em 30 s';

  @override
  String get genGeneratedLabel => 'Gerada';

  @override
  String genWordCount(int count) {
    return '$count palavras';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars caracteres · entropia de $bits bits';
  }

  @override
  String get genStrengthLabel => 'Força';

  @override
  String get genModeRandom => 'Aleatória';

  @override
  String get genModePassphrase => 'Frase secreta';

  @override
  String get genModePassword => 'Senha';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => 'Comprimento';

  @override
  String get genWords => 'Palavras';

  @override
  String get genUppercase => 'Maiúsculas';

  @override
  String get genLowercase => 'Minúsculas';

  @override
  String get genDigits => 'Números';

  @override
  String get genSymbols => 'Símbolos';

  @override
  String get genSeparatorLabel => 'Separador';

  @override
  String get genSepHyphen => 'Hífen';

  @override
  String get genSepUnderscore => 'Sublinhado';

  @override
  String get genSepDot => 'Ponto';

  @override
  String get genSepSpace => 'Espaço';

  @override
  String genHistoryTitle(int count) {
    return 'Recentes · $count';
  }

  @override
  String get genClearHistory => 'Limpar histórico';

  @override
  String get genUsePassword => 'Usar';

  @override
  String get genUseTooltip => 'Usar esta senha';

  @override
  String get genSheetTitle => 'Gerar senha';

  @override
  String get settingsAutoLockPickerTitle => 'BLOQUEIO AUTOMÁTICO';

  @override
  String get settingsTimeout30s => '30 segundos';

  @override
  String get settingsTimeout1m => '1 minuto';

  @override
  String get settingsTimeout5m => '5 minutos';

  @override
  String get settingsTimeout15m => '15 minutos';

  @override
  String get settingsTimeoutNever => 'Nunca';

  @override
  String get settingsAutoLock => 'Bloqueio automático';

  @override
  String get settingsHealthReport => 'Relatório de saúde';

  @override
  String get settingsChangeMasterPassword => 'Alterar senha mestra';

  @override
  String get settingsRebindBiometrics => 'Reconfigurar biometria';

  @override
  String get settingsChangePwdTitle => 'Alterar senha mestra';

  @override
  String get settingsChangePwdCurrentLabel => 'Senha atual';

  @override
  String get settingsChangePwdCurrentRequired => 'Digite a senha atual';

  @override
  String get settingsChangePwdNewLabel => 'Nova senha';

  @override
  String get settingsChangePwdConfirmLabel => 'Confirmar nova senha';

  @override
  String get settingsChangePwdInputHint => 'Digite a senha';

  @override
  String get settingsChangePwdSuccess => 'Senha mestra atualizada';

  @override
  String get settingsBackupFolder => 'Pasta de backup';

  @override
  String get settingsBackupNow => 'Fazer backup agora';

  @override
  String get settingsResetToDefaultFolder => 'Redefinir para a pasta padrão';

  @override
  String get settingsCompleteIosSetup => 'Concluir configuração do iOS';

  @override
  String get settingsBackupNowUnlockFirst => 'Desbloqueie o cofre primeiro';

  @override
  String get settingsBackupSuccess => 'Backup concluído';

  @override
  String get settingsBackupFailed =>
      'Falha no backup. Verifique as permissões da pasta ou a conexão com a nuvem';

  @override
  String get settingsAutoBackupDirSet =>
      'Pasta de backup definida. Backup automático do iOS ativado';

  @override
  String get settingsAutoBackupDirSetGeneric => 'Pasta de backup definida';

  @override
  String get settingsPickFolderDialogTitle => 'Selecionar pasta de backup';

  @override
  String get settingsBackupDirCleared =>
      'O backup nesta pasta foi interrompido. Os backups automáticos só voltam depois que você os configurar novamente';

  @override
  String get settingsBackupDirClearedGeneric =>
      'Pasta de backup padrão restaurada';

  @override
  String get settingsSandboxWarningTitle =>
      'Atenção: a pasta está dentro do sandbox do app';

  @override
  String get settingsSandboxWarningContent =>
      'A pasta selecionada está dentro do sandbox deste app. Desinstalar ou reinstalar o app apagará permanentemente todos os arquivos de backup.\n\nEscolha uma pasta fora do app, por exemplo:\n• macOS: ~/Documents, disco externo, iCloud Drive\n• Android: Downloads, Documents ou uma pasta pública no cartão SD\n• iOS: use o app Arquivos para escolher uma pasta no iCloud Drive ou fora do app\n\nUsar esta pasta mesmo assim?';

  @override
  String get settingsSandboxWarningUseAnyway => 'Usar mesmo assim';

  @override
  String get settingsIosAutoBackupSetupTitle =>
      'Ativar backup automático do iOS';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'Para evitar que o sistema limpe a pasta Documentos padrão quando o app for desinstalado ou reinstalado, o backup automático do iOS exige uma configuração única.\n\nEscolha uma das opções:\n1. Selecionar uma pasta fora do sandbox do app (recomendado: iCloud Drive)\n2. Ativar o backup no iCloud Drive';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'Ativar iCloud';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'Escolher pasta';

  @override
  String get iosBackupWirelessDataNote =>
      'Depois de escolher uma pasta, o iOS pode perguntar se você quer permitir dados sem fio. O sistema mostra isso quando a pasta é acessada; o backup é gravado apenas na pasta que você escolheu, e esta etapa não precisa de conexão de rede.';

  @override
  String get settingsBannerIosNotConfigured =>
      'O backup automático do iOS não está ativado. Primeiro, selecione uma pasta fora do sandbox do app ou ative o backup na nuvem.';

  @override
  String get settingsBannerAndroidDefault =>
      'Quando nenhuma pasta está configurada, o backup automático é gravado em “PasswordVault Backups” na pasta Downloads do sistema, que é mantida após a desinstalação. Ele se perde se o celular for perdido ou restaurado para as configurações de fábrica; por isso, copie os arquivos de backup para um computador ou para a nuvem de vez em quando.';

  @override
  String get settingsBannerIosCloudOnly =>
      'No iOS, o backup automático local exige selecionar uma pasta externa pelo app Arquivos. No momento, só o backup na nuvem está ativado; considere também selecionar uma pasta externa como segunda camada de proteção.';

  @override
  String get settingsBannerDefault =>
      'Quando nenhuma pasta está configurada, o backup é gravado no local padrão. Recomendamos ativar também o backup na nuvem ou escolher uma pasta fora do app.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ A pasta de backup atual está dentro do sandbox do app. Desinstalar ou reinstalar o app apagará todos os backups. Mude para uma pasta fora do sandbox ou ative o backup na nuvem.';

  @override
  String get settingsBackupDirDetailNotConfigured => 'Não configurada';

  @override
  String get settingsBackupDirDetailNoLocalFolder =>
      'Nenhuma pasta local selecionada';

  @override
  String get settingsBackupDirDetailDefault => 'Padrão';

  @override
  String get settingsBackupDirDetailLoading => 'Carregando…';

  @override
  String get settingsICloudUploaded => 'O backup mais recente está no iCloud';

  @override
  String get settingsICloudUploading =>
      'Salvo neste dispositivo, aguardando envio';

  @override
  String get settingsICloudQuotaExceeded =>
      'O iCloud está cheio. O backup mais recente não foi enviado';

  @override
  String get settingsICloudUploadFailed =>
      'Não foi possível enviar o backup mais recente';

  @override
  String get settingsICloudBackupMissing =>
      'O backup mais recente está faltando. Faça backup agora';

  @override
  String get settingsICloudBackup => 'Backup no iCloud Drive';

  @override
  String get settingsICloudUnavailableHint =>
      'Indisponível. Ative o iCloud Drive nos Ajustes do iOS e volte aqui';

  @override
  String get settingsICloudUnavailable =>
      'O iCloud não está disponível. Verifique se você iniciou sessão no iCloud com o iCloud Drive ativado. Se ainda assim não funcionar, esta versão do app não tem acesso ao iCloud; use uma pasta de backup.';

  @override
  String get settingsICloudEnabled => 'Backup no iCloud Drive ativado';

  @override
  String get settingsICloudDisabledIosWarning =>
      'Backup no iCloud Drive desativado. O backup automático do iOS está pausado';

  @override
  String get settingsICloudDisabled => 'Backup no iCloud Drive desativado';

  @override
  String get settingsGDriveSignInCanceled =>
      'O início de sessão no Google não foi concluído';

  @override
  String get settingsGDrivePermissionNeeded =>
      'O acesso ao Drive não foi concedido. Tente de novo e marque a caixa do Google Drive na página do Google';

  @override
  String get settingsGDrivePermissionMissing =>
      'Sem acesso ao Drive. Toque para permitir novamente';

  @override
  String get settingsGDriveQuotaExceeded =>
      'O Google Drive está cheio. O backup mais recente não foi enviado';

  @override
  String get settingsGDriveOffline =>
      'Não foi possível acessar o Google. Verifique sua rede';

  @override
  String get settingsGDriveUploadFailed =>
      'A última solicitação ao Google Drive falhou. Toque em “Fazer backup agora” para tentar novamente';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Backup no Google Drive desativado. O backup automático do iOS está pausado';

  @override
  String get settingsGDriveBackup => 'Backup no Google Drive';

  @override
  String get settingsGDriveConnected => 'Conectado';

  @override
  String get settingsGDriveSignInRequired =>
      'É necessário iniciar sessão no Google';

  @override
  String get settingsGDriveSignInFailed =>
      'Falha ao iniciar sessão no Google. Tente novamente';

  @override
  String get settingsGDriveEnabled => 'Backup no Google Drive ativado';

  @override
  String get settingsGDriveDisabled => 'Backup no Google Drive desativado';

  @override
  String get settingsExportEncryptedBackup => 'Exportar backup criptografado';

  @override
  String get settingsImportBackup => 'Importar de arquivo .pvbak';

  @override
  String get settingsExportBackupHint =>
      'Protegido pela sua senha mestra atual';

  @override
  String get settingsImportBackupHint =>
      'Digite a senha mestra usada na época do backup';

  @override
  String get settingsImportBitwarden => 'Importar de CSV do Bitwarden';

  @override
  String get settingsExportCsv => 'Exportar como CSV';

  @override
  String get settingsExportCsvTitle => 'Exportar CSV em texto simples';

  @override
  String get settingsExportCsvContent =>
      'O arquivo CSV conterá todas as senhas em texto simples (incluindo nome de usuário, senha e chave TOTP).\n\nFaça isso apenas em um ambiente seguro. Apague o arquivo logo após a exportação e não o transmita por canais inseguros.';

  @override
  String get settingsExportCsvConfirm => 'Exportar';

  @override
  String get settingsExportSubject => 'Exportação CSV do Keystow';

  @override
  String get settingsExportJson => 'Exportar como JSON';

  @override
  String get settingsExportJsonSubtitle =>
      'Inclui cartões e identidades; pode ser importado de volta';

  @override
  String get settingsExportJsonContent =>
      'O arquivo JSON conterá todos os itens em texto simples: nomes de usuário, senhas, chaves TOTP, números e códigos de segurança de cartões, identidades e notas.\n\nFaça isso apenas em um ambiente seguro. Apague o arquivo logo após a exportação e não o transmita por canais inseguros.';

  @override
  String get settingsExportJsonNotIncluded =>
      'Itens da Lixeira e ícones personalizados não são incluídos. Para levar tudo para um novo dispositivo, use um backup criptografado.';

  @override
  String get settingsExportJsonSubject => 'Exportação JSON do Keystow';

  @override
  String settingsExportFailed(String error) {
    return 'Falha na exportação: $error';
  }

  @override
  String get settingsImportModeTitle => 'Escolher modo de importação';

  @override
  String get settingsImportModeContent =>
      'Restaurar sobrescrevendo: os itens do backup sobrescrevem os dados existentes; os itens que só existem no cofre atual são mantidos.\n\nMesclar adicionando: só são importados os itens que ainda não estão no cofre; os itens existentes são ignorados.';

  @override
  String get settingsImportModeAppend => 'Mesclar adicionando';

  @override
  String get settingsImportModeOverwrite => 'Restaurar sobrescrevendo';

  @override
  String get settingsImportPasswordTitle => 'Digite a senha mestra do backup';

  @override
  String get settingsImportPasswordLabel => 'Senha mestra';

  @override
  String get settingsImportOk => 'OK';

  @override
  String get settingsImportReadFileFailed => 'Não foi possível ler o arquivo';

  @override
  String get settingsImportUnlockFirst => 'Desbloqueie o cofre primeiro';

  @override
  String get settingsImportProgress => 'Importando…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total itens';
  }

  @override
  String get settingsImportAnalyzing => 'Analisando arquivo…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return 'Falha na importação: $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'Backup restaurado: $added adicionados$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return ', $n substituídos';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return ', $n ignorados';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return ', $n com falha';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported itens importados$skipped$errors',
      one: '$imported item importado$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostPasskeys(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'As chaves-senha de $n itens não foram importadas. Mantenha seu cofre antigo, ou talvez você não consiga mais entrar nessas contas.',
      one:
          'A chave-senha de $n item não foi importada. Mantenha seu cofre antigo, ou talvez você não consiga mais entrar nessa conta.',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostAttachments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n itens têm anexos cujos arquivos não foram importados. Mantenha os arquivos originais.',
      one:
          '$n item tem anexos cujos arquivos não foram importados. Mantenha os arquivos originais.',
    );
    return '$_temp0';
  }

  @override
  String get settingsVersionTitle => 'Versão';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count min',
      one: 'há $count min',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count h',
      one: 'há $count h',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return 'Falha ao carregar: $error';
  }

  @override
  String get routerItemNotFound => 'O item não existe ou foi apagado';

  @override
  String routerPageNotFound(String error) {
    return 'Página não encontrada: $error';
  }

  @override
  String get brandCatPopular => 'Populares';

  @override
  String get brandCatCnSocial => 'Redes sociais e mensagens (China)';

  @override
  String get brandCatCnShopping => 'Compras e serviços (China)';

  @override
  String get brandCatCnFinance => 'Finanças (China)';

  @override
  String get brandCatGlobalTech => 'Tecnologia global';

  @override
  String get brandCatGlobalSocial => 'Mensagens globais';

  @override
  String get brandCatGlobalFinance => 'Finanças globais';

  @override
  String get brandCatGlobalShopping => 'Compras globais';

  @override
  String get brandCatGlobalMedia => 'Streaming e notícias';

  @override
  String get brandCatTravel => 'Viagens';

  @override
  String get brandCatFood => 'Comida e delivery';

  @override
  String get brandCatCloud => 'Nuvem';

  @override
  String get brandCatEmail => 'E-mail';

  @override
  String get brandCatGaming => 'Jogos';

  @override
  String get brandCatSecurity => 'Segurança e ferramentas';

  @override
  String get vaultErrorSetupFailed =>
      'Falha ao inicializar o cofre. Tente novamente';

  @override
  String get vaultErrorUnlockUnknown =>
      'Erro no cofre. Tente novamente mais tarde';

  @override
  String get vaultErrorBiometricFailed =>
      'Falha no desbloqueio biométrico. Use a senha mestra';

  @override
  String get vaultEditDraftRestored =>
      'As edições não salvas antes do bloqueio do cofre foram restauradas';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'Esta atualização exige um desbloqueio com a sua senha mestra. Depois disso, o desbloqueio biométrico voltará a funcionar.';

  @override
  String get vaultErrorOldPasswordWrong => 'A senha atual está incorreta';

  @override
  String get vaultErrorSaveNewMasterFailed =>
      'Falha ao salvar a nova senha mestra';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'Falha ao alterar a senha mestra e a reversão ficou incompleta. Verifique os dados imediatamente';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'Falha ao alterar a senha mestra. Os dados foram revertidos ao estado anterior';

  @override
  String get vaultErrorBackupCorrupted =>
      'O arquivo de backup está corrompido ou não é um backup compatível';

  @override
  String get authLockBiometricReason =>
      'Confirme sua identidade para desbloquear o cofre';

  @override
  String get settingsExportShareSubject => 'Backup do Keystow';

  @override
  String get vaultDetailOpenUrlFailed => 'Não foi possível abrir este link';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'Este código QR não é compatível. Escaneie um código TOTP de autenticação de dois fatores.';

  @override
  String get catNameRequired => 'Digite um nome para a categoria';

  @override
  String get catNameDuplicate => 'Já existe uma categoria com este nome';

  @override
  String catDeleteFailed(String error) {
    return 'Falha ao apagar: $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ O último backup falhou ($targets), então as alterações recentes podem não estar em nenhum backup. Verifique a permissão da pasta de backup ou a conexão com a nuvem e toque em “Fazer backup agora” para tentar novamente.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'Cartões, identidades e itens da Lixeira não são incluídos, porque o formato CSV do Bitwarden não oferece suporte a eles.';

  @override
  String get settingsBackupDirInsideApp =>
      'Não é possível usar a pasta do próprio app: os backups nela são apagados quando o app é desinstalado. Escolha o iCloud Drive ou outra pasta em No Meu iPhone.';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return 'A importação foi interrompida pelo bloqueio automático: $imported de $total linhas importadas. Importe o mesmo arquivo de novo para concluir; os itens já importados serão ignorados.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      'A restauração foi interrompida pelo bloqueio automático e não foi concluída. Importe novamente.';

  @override
  String get vaultEditAddCustomField => 'Adicionar campo personalizado';

  @override
  String get vaultEditCustomFieldNameHint => 'Nome do campo';

  @override
  String get vaultEditCustomFieldValueHint => 'Valor';

  @override
  String get vaultEditCustomFieldHide => 'Ocultar nos detalhes';

  @override
  String get vaultEditExpMonthInvalid =>
      'O mês de validade deve estar entre 1 e 12';

  @override
  String get vaultEditExpYearInvalid =>
      'O ano de validade deve ter 2 ou 4 dígitos';

  @override
  String get vaultEditKeyboardNext => 'Próximo';

  @override
  String get vaultEditKeyboardDone => 'OK';

  @override
  String get settingsRebindBiometricsDone =>
      'O desbloqueio biométrico foi configurado novamente';

  @override
  String get bioPromptTitle => 'Confirme sua identidade';

  @override
  String get bioPromptHint => 'Verifique sua biometria';

  @override
  String get bioNotRecognized => 'Não reconhecido. Tente novamente.';

  @override
  String get bioSuccess => 'Verificado';

  @override
  String get bioRequiredTitle => 'Biometria necessária';

  @override
  String get bioScreenLockRequiredTitle => 'Bloqueio de tela necessário';

  @override
  String get bioScreenLockSetupDescription =>
      'Configure primeiro um bloqueio de tela nas configurações do sistema.';

  @override
  String get bioGoToSettings => 'Ir para as configurações';

  @override
  String get bioGoToSettingsDescription =>
      'Nenhuma biometria está cadastrada neste dispositivo. Adicione nas configurações do sistema.';

  @override
  String get bioLockedOut =>
      'A biometria foi bloqueada após muitas tentativas sem sucesso. Bloqueie o dispositivo e desbloqueie com o código para usar de novo.';

  @override
  String get commonErrorGeneric => 'Algo deu errado. Tente novamente.';

  @override
  String get vaultErrorBackupWrongPassword => 'Senha do backup incorreta';

  @override
  String get vaultErrorBackupNewerVersion =>
      'Este backup foi feito por uma versão mais recente do app. Atualize o app primeiro.';

  @override
  String get lockForgotPasswordLink => 'Esqueceu a senha mestra?';

  @override
  String get lockForgotTitle => 'Esqueceu sua senha mestra';

  @override
  String get lockForgotNoRecoveryTitle =>
      'Sua senha mestra não pode ser recuperada';

  @override
  String get lockForgotNoRecoveryBody =>
      'Só você sabe sua senha mestra. O app não a armazena nem a envia, e o desenvolvedor não pode vê-la nem redefini-la. Sem ela, o cofre neste dispositivo não pode ser aberto.';

  @override
  String lockForgotBiometricBody(String item) {
    return 'Se o seu rosto ou a sua impressão digital ainda desbloqueia o Keystow, desbloqueie primeiro e escolha “$item” nos Ajustes. Você poderá importar esse arquivo em um novo cofre. Não use um backup criptografado: ele precisa da senha mestra que você esqueceu.';
  }

  @override
  String get lockForgotRestoreTitle =>
      'Você pode apagar os dados e restaurar a partir de um backup';

  @override
  String get lockForgotRestoreBody =>
      'Se você fez um backup, apague os dados deste dispositivo (desinstale e reinstale o app; no Android, você também pode limpar os dados do app nas configurações do sistema), crie um novo cofre e restaure a partir do backup. Tudo o que estiver neste dispositivo e não tiver backup será perdido.';

  @override
  String get lockForgotRestoreIosBody =>
      'Se o backup estiver na pasta Keystow do app Arquivos, mova-o antes para outro lugar. Desinstalar o app também apaga essa pasta.';

  @override
  String get lockForgotDesktopTitle =>
      'Você pode criar um novo cofre e restaurar a partir de um backup';

  @override
  String get lockForgotDesktopBody =>
      'Neste computador, desinstalar o app não apaga seus dados. Se você fez um backup, encerre o Keystow por completo, renomeie a pasta abaixo e guarde-a. Não a apague. Abra o Keystow novamente, crie um novo cofre e restaure a partir do backup. O que não tiver backup continua na pasta renomeada, caso você se lembre da senha mestra.';

  @override
  String get lockForgotDesktopFolder => 'Pasta de dados';

  @override
  String get lockForgotBackupTitle =>
      'Restaurar um backup exige a senha mestra com que ele foi feito';

  @override
  String get lockForgotBackupBody =>
      'Um backup é criptografado com a senha mestra em uso quando ele foi feito, e você precisa dessa senha para restaurá-lo. Se o backup foi feito com a senha que você esqueceu, ele também não poderá ser restaurado.';

  @override
  String get lockForgotBack => 'Voltar ao desbloqueio';

  @override
  String get lockShowPassword => 'Mostrar senha';

  @override
  String get lockHidePassword => 'Ocultar senha';

  @override
  String get setupNoRecoveryTitle => 'Lembre-se da sua senha mestra';

  @override
  String get setupNoRecoveryBody =>
      'Sua senha mestra não pode ser recuperada nem redefinida. Se você a esquecer, não será possível abrir nem o cofre nem os backups criptografados com ela. Anote-a e guarde em um lugar seguro.';

  @override
  String get setupWeakTitle => 'Esta senha mestra é fraca';

  @override
  String get setupWeakBody =>
      'Esta senha mestra é fácil de adivinhar: qualquer pessoa que pegue seu dispositivo ou um arquivo de backup pode testar senhas offline quantas vezes quiser. Use 12 ou mais caracteres misturando letras maiúsculas e minúsculas, números e símbolos, ou algumas palavras aleatórias.';

  @override
  String get setupWeakUseAnyway => 'Usar mesmo assim';

  @override
  String get setupWeakChange => 'Trocar senha';

  @override
  String get setupHaveBackup => 'Tem um backup? Restaure-o';

  @override
  String get appErrorTitle => 'Algo deu errado aqui';

  @override
  String get appErrorBody =>
      'Não foi possível mostrar esta parte da tela. Volte e tente novamente; se continuar acontecendo, reinicie o app.';

  @override
  String get settingsLastBackupLocal => 'Último backup local';

  @override
  String get settingsLastBackupICloud => 'Último backup no iCloud';

  @override
  String get settingsLastBackupGDrive => 'Último backup no Google Drive';

  @override
  String get settingsLastBackupNever => 'Nunca';

  @override
  String get settingsBackupLocalFailed =>
      'Falha no backup local. Verifique as permissões da pasta de backup.';

  @override
  String get settingsBackupICloudFailed =>
      'Falha no backup do iCloud. Verifique o início de sessão e o armazenamento do iCloud.';

  @override
  String get settingsBackupGDriveFailed =>
      'Falha no backup do Google Drive. Veja o motivo na linha do Google Drive em Ajustes.';

  @override
  String get settingsBackupTargetLocal => 'local';

  @override
  String get settingsBackupTargetSeparator => ', ';

  @override
  String get settingsBackupUpToDate =>
      'Nada mudou desde o último backup. Ele está atualizado.';

  @override
  String get settingsBackupInProgress => 'Fazendo backup…';

  @override
  String get settingsGDriveSessionExpired =>
      'Sessão encerrada. Toque para iniciar sessão novamente';

  @override
  String get settingsGDriveChecking => 'Verificando…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting. $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return 'Backup de $time\n$count itens';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' ($n na Lixeira)';
  }

  @override
  String get restoreBackupTimeUnknown => 'data desconhecida';

  @override
  String get restoreWrongPasswordRetry =>
      'Senha incorreta. Digite a senha mestra em uso quando este backup foi feito.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return 'Itens não restaurados: $n';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…e mais $n';
  }

  @override
  String get restoreTitle => 'Restaurar de um backup';

  @override
  String get restoreIntro =>
      'Escolha um backup para restaurar. Você vai precisar da senha mestra em uso quando o backup foi feito.';

  @override
  String get restoreNoVaultTitle => 'Crie um cofre primeiro';

  @override
  String get restoreNoVaultAction => 'Definir senha mestra';

  @override
  String get restoreSectionLocal => 'Pasta de backup';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => 'Nenhum backup encontrado';

  @override
  String get restoreEmptyReinstallHint =>
      'Se você reinstalou o app, seus backups anteriores ainda estão neste celular — o Android só não deixa o app listá-los. Toque em “Escolher outro arquivo de backup…” abaixo e selecione o arquivo mais recente em Downloads › PasswordVault Backups.';

  @override
  String get restoreLoadFailed => 'Não foi possível carregar os backups';

  @override
  String get restoreSignInRequired =>
      'Inicie sessão no Google Drive novamente para ver os backups';

  @override
  String get restoreGoogleSignIn =>
      'Inicie sessão no Google para ver os backups no Drive';

  @override
  String get restoreTapToSignIn => 'Toque para iniciar sessão';

  @override
  String get restoreTapToRetry => 'Toque para tentar novamente';

  @override
  String get restoreICloudEmptyHint =>
      'Em um celular novo ou restaurado, o iCloud pode demorar um pouco para mostrá-los. Toque para verificar novamente';

  @override
  String get restoreICloudSignIn => 'Primeiro inicie sessão no iCloud';

  @override
  String get restoreICloudSignInHint =>
      'Inicie sessão no iCloud e ative o iCloud Drive nos Ajustes do iOS e volte aqui';

  @override
  String get restoreSwitchAccountTitle =>
      'Fazer backup nesta conta a partir de agora?';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email não é a conta usada pelos seus backups automáticos. Se você escolher “Só restaurar”, a sessão dela será encerrada quando você sair desta página. Os backups automáticos continuam na conta anterior e só serão retomados quando você iniciar sessão nela de novo nos ajustes.';
  }

  @override
  String get restoreSwitchAccountKeep => 'Só restaurar';

  @override
  String get restoreSwitchAccountUse => 'Fazer backup nesta conta';

  @override
  String get restoreThisVault => 'Este cofre';

  @override
  String get restoreOtherVault => 'Outro cofre';

  @override
  String get restorePickFile => 'Escolher outro arquivo de backup…';

  @override
  String get restoreReadFailed => 'Não foi possível ler este backup';

  @override
  String get settingsRestoreFromBackup => 'Restaurar de um backup';

  @override
  String get settingsTimeoutImmediate => 'Imediatamente';

  @override
  String get settingsBiometricUnlock => 'Desbloqueio biométrico';

  @override
  String get settingsBiometricEnabled => 'Desbloqueio biométrico ativado';

  @override
  String get settingsBiometricDisabled => 'Desbloqueio biométrico desativado';

  @override
  String get settingsBiometricWeakFace =>
      'O reconhecimento facial deste telefone tem um nível de segurança baixo e não pode ser usado para desbloquear nem para preencher automaticamente. Adicione uma impressão digital nas configurações do sistema.';

  @override
  String get settingsAllowScreenshots => 'Permitir capturas de tela';

  @override
  String get settingsAllowScreenshotsDetail =>
      'Quando desativado, o app não pode aparecer em capturas de tela nem em gravações de tela';

  @override
  String get settingsAutofill => 'Preenchimento automático';

  @override
  String get settingsAutofillOn => 'Ativado';

  @override
  String get settingsAutofillOff => 'Desativado';

  @override
  String get settingsAutofillCopyCode => 'Copiar código de verificação';

  @override
  String get settingsAutofillCopyCodeDetail =>
      'Copia o código atual do login quando o preenchimento automático preenche a senha';

  @override
  String get settingsAutofillDialogTitle =>
      'Preenchimento automático de senhas';

  @override
  String get settingsAutofillStatusOn =>
      'Este app é o seu serviço de preenchimento automático.';

  @override
  String get settingsAutofillStatusOff =>
      'Este app ainda não é o seu serviço de preenchimento automático. Escolha-o nas configurações do sistema.';

  @override
  String get settingsAutofillRequirements =>
      'Antes de funcionar:\n1. Ative o desbloqueio biométrico aqui em Ajustes — você vai confirmar com ele antes de qualquer preenchimento.\n2. Para um app (não um site), adicione o endereço dele ao item como androidapp://nome do pacote, por exemplo androidapp://com.example.app.\n3. No Chrome, abra Configurações › Serviços de preenchimento automático e escolha “Preencher automaticamente usando outro serviço”.\n\nQuando uma página marca o campo do código de verificação, o Keystow também pode preencher o código.';

  @override
  String get settingsAutofillStatusOnIos =>
      'O Keystow está ativado em Preenchimento Automático e Senhas.';

  @override
  String get settingsAutofillStatusOffIos =>
      'Ainda não ativado. Vá em Ajustes › Geral › Preenchimento Automático e Senhas e ative o Keystow.';

  @override
  String get settingsAutofillRequirementsIos =>
      'Como usar: em um formulário de início de sessão no Safari ou em outro app, toque na sugestão acima do teclado ou toque em Senhas e escolha Keystow; depois desbloqueie com Face ID ou com sua senha mestra.\nAdicione o endereço do site a um login para que ele apareça como sugestão para esse site.\nNo iOS 18 ou posterior, o Keystow também pode preencher códigos de verificação dos logins que tiverem um.';

  @override
  String get settingsAutofillOpenSettings => 'Abrir configurações do sistema';

  @override
  String get settingsExportBackupNote =>
      'Este backup é protegido com a sua senha mestra atual. Você vai precisar dessa senha para restaurá-lo — mesmo que altere sua senha mestra depois.';

  @override
  String get settingsExportBackupContinue => 'Exportar';

  @override
  String get settingsBackupInAppFolderTitle => 'O backup está na pasta Keystow';

  @override
  String get settingsBackupInAppFolderContent =>
      'Desinstalar o app também apaga esta pasta. Mova o backup para outro lugar no app Arquivos.';

  @override
  String get settingsBackupInAppFolderOk => 'OK';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'Senha mestra atualizada. Os backups feitos antes de agora ainda precisam da senha antiga para serem restaurados.';

  @override
  String get settingsImportCsv => 'Importar de outro gerenciador de senhas';

  @override
  String get settingsImportCsvSources =>
      'Exportações do Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari e outros';

  @override
  String get settingsImportCsvUnrecognized =>
      'Este arquivo não foi reconhecido. Compatíveis: Bitwarden (CSV ou JSON, incluindo JSON protegido por senha); 1Password (.1pux ou CSV); KeePass / KeePassXC (.kdbx, XML ou CSV); Enpass (JSON); Dashlane (o zip exportado ou seus arquivos CSV); e exportações CSV do LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox e Safari.';

  @override
  String get settingsImportEncryptedFile =>
      'Esta exportação do Bitwarden é criptografada com a chave da sua conta e só pode ser aberta por essa conta do Bitwarden. Exporte novamente do Bitwarden como .json, ou como .json criptografado com uma senha de arquivo.';

  @override
  String get settingsImportFilePasswordBitwarden =>
      'Digite a senha do arquivo exportado';

  @override
  String get settingsImportFilePasswordKeePass =>
      'Digite a senha mestra do KeePass';

  @override
  String get settingsImportFilePasswordLabel => 'Senha do arquivo';

  @override
  String get settingsImportFileWrongPassword =>
      'Senha incorreta. Tente novamente.';

  @override
  String get settingsImportKeePassWrongPassword =>
      'Senha mestra ou arquivo de chave incorretos. Tente novamente.';

  @override
  String get settingsImportKeyFile => 'Arquivo de chave';

  @override
  String get settingsImportKeyFileNone => 'Nenhum (opcional)';

  @override
  String get settingsImportKeyFileChoose => 'Escolher';

  @override
  String get settingsImportKeyFileRemove => 'Não usar arquivo de chave';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'Este arquivo usa uma versão ou um método de criptografia ainda não compatível ($detail). Exporte como XML ou CSV no app original e importe esse arquivo.';
  }

  @override
  String get settingsBackupDirNotWritable =>
      'Não é possível gravar nesta pasta. Escolha outra.';

  @override
  String get settingsIosStopLocalBackup => 'Parar de fazer backup nesta pasta';

  @override
  String get settingsIosStopLocalBackupTitle => 'Parar backup local?';

  @override
  String get settingsIosStopLocalBackupContent =>
      'Os backups automáticos não serão mais gravados nesta pasta. Os arquivos de backup que já estão lá serão mantidos.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'O backup na nuvem está desativado, então os backups automáticos vão parar até você configurá-los novamente.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Parar';

  @override
  String get settingsIosLocalBackupStopped =>
      'O backup nesta pasta foi interrompido. O backup na nuvem continua';

  @override
  String get settingsLicenses => 'Licenças de código aberto';

  @override
  String get settingsFeedback => 'Enviar feedback';

  @override
  String get settingsPrivacyPolicy => 'Política de privacidade';

  @override
  String get settingsComingSoon => 'Em breve';

  @override
  String get settingsOpenLinkFailed => 'Não foi possível abrir o link';

  @override
  String get vaultDetailSectionPasswordHistory => 'Histórico de senhas';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count senhas anteriores',
      one: 'Mostrar $count senha anterior',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => 'Ocultar senhas anteriores';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return 'Substituída: $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => 'Copiar código de verificação';

  @override
  String get vaultListQuickCopyLabelTotpCode => 'Código de verificação';

  @override
  String get vaultListEmptyRestoreHint => 'Tem um backup? Restaure-o';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count itens usam esta senha';
  }

  @override
  String get vaultTotpPermissionDeniedTitle =>
      'O acesso à câmera está desativado';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'Para escanear, é preciso usar a câmera. Permita o acesso à câmera para este app nas configurações do sistema ou digite a chave manualmente.';

  @override
  String get vaultTotpCameraErrorTitle => 'Câmera indisponível';

  @override
  String get vaultTotpCameraErrorBody =>
      'Não foi possível iniciar a câmera. Você pode digitar a chave manualmente.';

  @override
  String get vaultTotpOpenSettings => 'Abrir Ajustes';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'Não foi possível abrir as configurações do sistema. Ative o acesso à câmera para este app nas configurações do sistema.';

  @override
  String get vaultA11yShow => 'Mostrar';

  @override
  String get vaultA11yHide => 'Ocultar';

  @override
  String get vaultA11yOpenUrl => 'Abrir site';

  @override
  String get vaultA11yFavorite => 'Adicionar aos Favoritos';

  @override
  String get vaultA11yUnfavorite => 'Remover dos Favoritos';

  @override
  String get vaultA11ySearch => 'Buscar';

  @override
  String get vaultA11yLock => 'Bloquear cofre';

  @override
  String get vaultA11yBack => 'Voltar';

  @override
  String get vaultA11yGeneratePassword => 'Gerar senha';

  @override
  String get vaultA11yNewItem => 'Novo item';

  @override
  String get vaultA11yScanQr => 'Escanear código QR';

  @override
  String get vaultA11yRemove => 'Remover';

  @override
  String get catA11yReorder => 'Arraste para reordenar';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'O backup falhou $count vezes seguidas. Toque para verificar.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Buscar em $count itens',
      one: 'Buscar em $count item',
      zero: 'Buscar',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => 'Favoritos';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count senhas fracas',
      one: '$count senha fraca',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grupos de senhas reutilizadas',
      one: '$count grupo de senhas reutilizadas',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => 'Usados recentemente';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return 'Copiar senha de $title';
  }

  @override
  String get vaultA11ySort => 'Ordenar';

  @override
  String get vaultA11yRefresh => 'Atualizar';

  @override
  String get vaultDetailTotpCode => 'Código de verificação';

  @override
  String get settingsSectionVault => 'Cofre';

  @override
  String get settingsSectionBackupSync => 'Backup e sincronização';

  @override
  String get settingsBackupLocalGroup => 'Neste dispositivo';

  @override
  String get settingsBackupCloudGroup => 'Nuvem';

  @override
  String get settingsDataTransfer => 'Importar e exportar';

  @override
  String get genA11yHistory => 'Histórico de geração';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get appearanceTitle => 'Aparência';

  @override
  String get themeModeSystem => 'Igual ao sistema';

  @override
  String get themeModeLight => 'Claro';

  @override
  String get themeModeDark => 'Escuro';

  @override
  String syncJoin(String a, String b) {
    return '$a, $b';
  }

  @override
  String get syncNameSeparator => ', ';

  @override
  String syncTimeToday(String time) {
    return 'hoje $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'ontem $time';
  }

  @override
  String get syncedJustNow => 'sincronizado agora mesmo';

  @override
  String get syncLinkOffline => 'Fora desta rede';

  @override
  String get syncLinkConnecting => 'Conectando';

  @override
  String get syncLinkConnected => 'Conectado';

  @override
  String get syncLinkPeerLocked => 'Bloqueado';

  @override
  String get syncLinkPeerTooOld => 'Precisa atualizar o Keystow';

  @override
  String get syncLinkSelfTooOld => 'Atualize o Keystow neste dispositivo';

  @override
  String get syncLinkSyncing => 'Sincronizando';

  @override
  String syncHintPeerLocked(String name) {
    return '$name está bloqueado. A sincronização continua após o desbloqueio.';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return '$name: atualize o Keystow para a versão mais recente nesse dispositivo.';
  }

  @override
  String get syncHintSelfTooOld =>
      'Atualize o Keystow neste dispositivo para a versão mais recente.';

  @override
  String syncHintOffline(String name) {
    return '$name não foi encontrado. Os dois dispositivos precisam estar na mesma rede Wi-Fi.';
  }

  @override
  String get syncUnnamedDevice => 'O outro dispositivo';

  @override
  String get syncErrBadCodeTitle => 'Não é um código de emparelhamento';

  @override
  String get syncErrBadCodeBody =>
      'Escaneie o código QR mostrado pelo Keystow no outro dispositivo.';

  @override
  String get syncErrExpiredTitle => 'O código QR expirou';

  @override
  String get syncErrExpiredBody =>
      'Os códigos QR valem por 2 minutos e só podem ser usados uma vez. Gere um novo no outro dispositivo e escaneie.';

  @override
  String syncErrUnreachableTitle(String name) {
    return '$name não responde';
  }

  @override
  String get syncErrUnreachableBody =>
      'Os dois dispositivos precisam estar na mesma rede Wi-Fi. Redes de convidados costumam isolar os dispositivos; tente outra rede.';

  @override
  String get syncErrRejectedTitle => 'Emparelhamento cancelado';

  @override
  String syncErrRejectedBody(String name) {
    return '$name não confirmou ou a verificação de identidade falhou. Nenhum dado foi transmitido.';
  }

  @override
  String get syncErrNotMergedTitle => 'Não foi mesclado';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name cancelou ou a conexão caiu. Os dados transmitidos para a prévia não foram salvos e nenhum dos dois cofres foi alterado.';
  }

  @override
  String get syncErrPeerTooOldTitle =>
      'O Keystow está desatualizado no outro dispositivo';

  @override
  String get syncErrSelfTooOldTitle =>
      'O Keystow está desatualizado neste dispositivo';

  @override
  String get syncErrNoPermissionTitle => 'Sem acesso à rede local';

  @override
  String get syncErrNoPermissionBody =>
      'O Keystow precisa dele para encontrar seus outros dispositivos na mesma rede Wi-Fi. Ative nos ajustes do sistema.';

  @override
  String get syncErrFailedTitle => 'O emparelhamento não foi concluído';

  @override
  String get syncErrFailedBody =>
      'Algo deu errado. Seu cofre não foi alterado. Tente novamente.';

  @override
  String get syncSendTooLong => 'Texto longo demais, o limite é 100 KB';

  @override
  String get syncSendEmpty => 'Não há texto na Área de Transferência';

  @override
  String get syncSendOffline => 'Não enviado, o outro dispositivo está offline';

  @override
  String get syncTitle => 'Dispositivos e sincronização';

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get syncNowFailed => 'A sincronização falhou. Tente novamente';

  @override
  String get syncNowDone => 'Sincronizado';

  @override
  String get syncOtherDevices => 'Outros dispositivos';

  @override
  String get syncPairedDevices => 'Dispositivos emparelhados';

  @override
  String get syncClipboard => 'Área de Transferência';

  @override
  String syncClipboardOnWith(String names) {
    return 'Ativada, com $names';
  }

  @override
  String get syncClipboardOnNone => 'Ativada, nenhum dispositivo selecionado';

  @override
  String get syncClipboardOff => 'Desativada';

  @override
  String get syncHowTitle => 'Como funciona';

  @override
  String get syncHowBody =>
      'Conecte os dois dispositivos à mesma rede Wi-Fi e abra e desbloqueie o Keystow em ambos. Eles sincronizam automaticamente. Os dados são criptografados e enviados diretamente, nunca por um servidor.';

  @override
  String get syncScanToPair => 'Escanear para emparelhar';

  @override
  String get syncShowMyCode => 'Mostrar o código QR deste celular';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n itens alterados nos dois dispositivos',
      one: '$n item alterado nos dois dispositivos',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => 'Sincronizar com o computador';

  @override
  String get syncEmptyBody =>
      'O cofre e a Área de Transferência sincronizam direto na mesma rede Wi-Fi. Os dados são criptografados e nunca passam por um servidor.';

  @override
  String get syncEmptyStep1 => 'Instale o Keystow no computador';

  @override
  String get syncEmptyStep1Body =>
      'O computador e o celular precisam estar na mesma rede Wi-Fi';

  @override
  String get syncEmptyStep2Body => 'Um código QR aparece no computador';

  @override
  String get syncEmptyStep3 => 'Escaneie com este celular';

  @override
  String get syncEmptyStep3Body => 'Também funciona com outro celular';

  @override
  String get syncUndoTitle => 'Desfazer a primeira mesclagem';

  @override
  String get syncUndoConfirm => 'Desfazer mesclagem';

  @override
  String get syncUndoDone =>
      'Mesclagem desfeita. Seu cofre voltou a ser como era antes';

  @override
  String get syncPausedTitle => 'A sincronização está pausada';

  @override
  String get syncPausedBody =>
      'Você acabou de restaurar seu cofre de um backup. Escolha se os outros dispositivos também devem mudar.';

  @override
  String get syncPausedPush => 'Atualizar também os outros dispositivos';

  @override
  String get syncPausedPushConfirm => 'Atualizar';

  @override
  String get syncPausedOnlyHere => 'Restaurar somente este dispositivo';

  @override
  String get syncPausedOnlyHereBody =>
      'Todos os dispositivos serão desemparelhados e os outros ficarão como estão. Para sincronizar de novo, será preciso emparelhá-los novamente.';

  @override
  String get syncPausedOnlyHereConfirm => 'Desemparelhar';

  @override
  String get syncProblemUnavailable =>
      'Não é possível sincronizar agora. Feche o Keystow e abra-o novamente. Se não resolver, reinicie o dispositivo.';

  @override
  String get syncOpenSettings => 'Abrir Ajustes';

  @override
  String get syncOpenSettingsFailed =>
      'Não foi possível abrir os ajustes do sistema. Abra-os você mesmo e procure o Keystow';

  @override
  String get syncDeviceTitle => 'Dispositivo';

  @override
  String get syncConnect => 'Conectar';

  @override
  String get syncRename => 'Nome';

  @override
  String get syncRenameTitle => 'Renomear';

  @override
  String get syncRenameNote =>
      'Muda apenas o nome que você vê neste dispositivo.';

  @override
  String get syncVaultSwitch => 'Sincronizar cofre';

  @override
  String get syncVaultSwitchBody => 'Itens, categorias, ícones e Lixeira';

  @override
  String get syncClipboardSwitch => 'Sincronizar Área de Transferência';

  @override
  String get syncClipboardSwitchBody =>
      'Envie e receba texto com o Keystow aberto';

  @override
  String get syncLastSync => 'Última sincronização';

  @override
  String get syncLastSyncNever => 'Ainda não sincronizado';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return 'Alterações recebidas: $received, enviadas: $sent';
  }

  @override
  String get syncPairedAt => 'Emparelhado';

  @override
  String syncPairedOn(String date) {
    return 'Emparelhado em $date';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name (emparelhado em $date)';
  }

  @override
  String get syncPairedAtBody =>
      'Conexão criptografada; a identidade do dispositivo é verificada todas as vezes';

  @override
  String get syncRemoveNote =>
      'Depois de remover, a sincronização para. Os dados que já estão nesse dispositivo não são apagados.';

  @override
  String get syncRemove => 'Remover dispositivo';

  @override
  String syncRemoveTitle(String name) {
    return 'Remover $name?';
  }

  @override
  String get syncRemoveConfirm => 'Remover';

  @override
  String get syncTroubleLink => 'Não conecta?';

  @override
  String syncedAt(String time) {
    return 'sincronizado: $time';
  }

  @override
  String syncedAgo(String time) {
    return 'sincronizado $time';
  }

  @override
  String get syncScanTitle => 'Escanear código';

  @override
  String get syncScanHint =>
      'Aponte para o código QR mostrado pelo Keystow no outro dispositivo';

  @override
  String get syncScanCameraDenied =>
      'É preciso usar a câmera para escanear. Permita que o Keystow a use nos ajustes do sistema.';

  @override
  String get syncScanCameraError =>
      'Não foi possível iniciar a câmera. Você também pode mostrar um código QR neste celular e escaneá-lo com o outro.';

  @override
  String get syncTorch => 'Lanterna';

  @override
  String get syncPairTitle => 'Emparelhar';

  @override
  String get syncPairConnecting => 'Conectando';

  @override
  String syncPairConnectingTo(String name) {
    return 'Conectando a $name';
  }

  @override
  String get syncPairKeepOpen =>
      'Não feche o Keystow em nenhum dos dois dispositivos.';

  @override
  String get syncPairTargetComputer => 'Computador a emparelhar';

  @override
  String get syncPairTargetPhone => 'Celular a emparelhar';

  @override
  String get syncPairAfter => 'Depois de emparelhar';

  @override
  String get syncPairMergeTitle =>
      'Os cofres dos dois dispositivos serão mesclados';

  @override
  String get syncPairMergeBody =>
      'Depois, as alterações são sincronizadas com todos os dispositivos emparelhados';

  @override
  String get syncPairMasterTitle => 'Cada um mantém sua própria senha mestra';

  @override
  String get syncPairMasterBody =>
      'Alterá-la em um dispositivo não afeta o outro';

  @override
  String get syncPairSecureTitle => 'Transmissão sempre criptografada';

  @override
  String get syncPairSecureBody =>
      'Outras pessoas na mesma rede Wi-Fi não conseguem ver nada';

  @override
  String get syncPairSameCode =>
      'O outro dispositivo deve mostrar o mesmo número';

  @override
  String get syncPairConfirmFace => 'Confirmar com o Face ID';

  @override
  String get syncPairConfirmTouch => 'Confirmar com o Touch ID';

  @override
  String get syncPairConfirmBiometric => 'Confirmar identidade e emparelhar';

  @override
  String get syncPairConfirmPassword => 'Confirmar com a senha mestra';

  @override
  String syncPairReason(String name) {
    return 'Confirme sua identidade para sincronizar seu cofre com $name';
  }

  @override
  String get syncPairNotVerified =>
      'Identidade não confirmada; nada foi emparelhado';

  @override
  String get syncPairCodeTitle => 'Os números são iguais?';

  @override
  String syncPairCodeBody(String name) {
    return '$name também mostra 6 dígitos. Continue somente se forem iguais.';
  }

  @override
  String get syncPairCodeSame => 'São iguais, confirmar';

  @override
  String get syncPairCodeDifferent => 'São diferentes';

  @override
  String syncPairWaiting(String name) {
    return 'Aguardando $name';
  }

  @override
  String get syncPairWaitingBody => 'Confirme no outro dispositivo.';

  @override
  String get syncMerging => 'Mesclando';

  @override
  String syncMergingBody(String name) {
    return 'Mesclando seu cofre com o de $name. Não vai demorar. Não feche o Keystow.';
  }

  @override
  String syncDoneTitle(String name) {
    return 'Emparelhado com $name';
  }

  @override
  String get syncDoneBody =>
      'A partir de agora, eles sincronizam automaticamente quando estiverem na mesma rede Wi-Fi com o Keystow aberto. Você pode desfazer esta mesclagem em “Dispositivos e sincronização” por 7 dias.';

  @override
  String get syncPairRescan => 'Escanear novamente';

  @override
  String get syncPairNewCode => 'Novo código QR';

  @override
  String get syncShowCodeTitle => 'Escaneie com o outro celular';

  @override
  String get syncShowCodeBody =>
      'No outro celular, abra o Keystow, vá em “Dispositivos e sincronização” e toque em “Escanear para emparelhar”.';

  @override
  String syncShowCodeLeft(String time) {
    return 'Expira em $time, só pode ser usado uma vez';
  }

  @override
  String get syncShowCodeA11y => 'Código QR de emparelhamento';

  @override
  String get syncMergeTitle => 'Mesclar cofres';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return 'Itens: $local no celular e $remote em $name. Depois de mesclar, serão $total nos dois.';
  }

  @override
  String get syncMergeGainPhone => 'Novos no celular';

  @override
  String get syncMergeGainComputer => 'Novos no computador';

  @override
  String get syncMergeGainPeer => 'Novos no outro dispositivo';

  @override
  String get syncMergeSame => 'Iguais, mesclados';

  @override
  String get syncMergeSimilar => 'Possíveis duplicados';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n, todos mantidos';
  }

  @override
  String get syncMergeRemoved => 'Apagados em um dispositivo';

  @override
  String get syncMergeRemovedBody =>
      'Os itens apagados vão para a lixeira dos dois dispositivos. Você pode restaurá-los por 30 dias.';

  @override
  String get syncMergeRemovedPhone => 'Apagado neste celular';

  @override
  String get syncMergeRemovedComputer => 'Apagado neste computador';

  @override
  String syncMergeRemovedPeer(String name) {
    return 'Apagado em $name';
  }

  @override
  String get syncMergeKeep => 'Manter';

  @override
  String get syncMergeDiffPassword => 'senha diferente';

  @override
  String get syncMergeDiffWebsite => 'site diferente';

  @override
  String get syncMergeDiffUsername => 'nome de usuário diferente';

  @override
  String get syncMergeSnapshot =>
      'Antes de mesclar, cada dispositivo salva uma captura instantânea do cofre. Você pode desfazer por 7 dias.';

  @override
  String get syncMergeStart => 'Mesclar';

  @override
  String get syncMergeLater => 'Agora não';

  @override
  String get syncClipToComputer => 'Enviar para o computador';

  @override
  String get syncClipToPhone => 'Enviar para o celular';

  @override
  String get syncClipToDevices => 'Enviar para outros dispositivos';

  @override
  String get syncClipToHint =>
      'Depois, é só colar no outro dispositivo. Apagado após 30 segundos';

  @override
  String get syncClipToComputerHint =>
      'Depois, é só colar no computador. Apagado após 30 segundos';

  @override
  String get syncClipAllDevices => 'Todos os dispositivos online';

  @override
  String get syncClipPick => 'Enviar para';

  @override
  String get syncClipPasteSend => 'Colar e enviar';

  @override
  String get syncClipRecent => 'Recentes';

  @override
  String get syncClipRecentNote => 'Apagado ao bloquear';

  @override
  String get syncClipRecentEmpty => 'Nada aqui ainda';

  @override
  String get syncClipClear => 'Limpar histórico';

  @override
  String get syncClipThisPhone => 'Este celular';

  @override
  String get syncClipCopied => 'Copiado';

  @override
  String get syncClipLimit =>
      'Só é possível enviar e receber com o Keystow aberto. É uma limitação do sistema do celular.';

  @override
  String get syncClipSwitch => 'Sincronização da Área de Transferência';

  @override
  String get syncClipOffTitle => 'Passe texto entre o computador e o celular';

  @override
  String get syncClipOffBody =>
      'O texto copiado no computador chega ao celular quando o Keystow está aberto nele. Toque para copiar. No celular, toque em “Colar e enviar” e cole direto no computador.';

  @override
  String get syncClipOffPrivacy =>
      'Transmissão criptografada, somente entre os dispositivos emparelhados, nunca por um servidor. O conteúdo que outros gerenciadores de senhas marcam como oculto não é enviado automaticamente.';

  @override
  String get syncClipChoose => 'Sincronizar com';

  @override
  String get syncClipNoPeer =>
      'Emparelhe um dispositivo primeiro para enviar e receber texto.';

  @override
  String get syncSendTitle => 'Enviar para outro dispositivo';

  @override
  String get syncSendBody =>
      'Cole direto no outro dispositivo. Apagado automaticamente após 30 segundos.';

  @override
  String get syncSendPassword => 'Senha';

  @override
  String get syncSendCode => 'Código de verificação';

  @override
  String get syncSendUsername => 'Nome de usuário';

  @override
  String get syncSend => 'Enviar';

  @override
  String syncSendTo(String name) {
    return 'Enviar para $name';
  }

  @override
  String syncSendDone(String name) {
    return 'Enviado para $name, apagado em 30 segundos';
  }

  @override
  String get syncSendNothing =>
      'Este item não tem senha, código de verificação nem nome de usuário para enviar.';

  @override
  String get syncSendNoPeer => 'Ainda não há dispositivos emparelhados.';

  @override
  String get syncClose => 'Fechar';

  @override
  String get syncTroubleComputer => 'Não foi possível conectar ao computador';

  @override
  String get syncTroublePhone => 'Não foi possível conectar ao celular';

  @override
  String syncTroubleNotFound(String name) {
    return '$name não foi encontrado';
  }

  @override
  String get syncTroubleSteps => 'Verifique estes itens na ordem:';

  @override
  String get syncTroubleWifi => 'Use a mesma rede Wi-Fi';

  @override
  String get syncTroubleWifiBody =>
      'Redes de convidados costumam isolar os dispositivos';

  @override
  String get syncTroubleOpenComputer =>
      'Abra e desbloqueie o Keystow no computador';

  @override
  String get syncTroubleOpenComputerBody => 'Em repouso, ele não se conecta';

  @override
  String get syncTroubleOpenPhone =>
      'Abra e desbloqueie o Keystow no outro celular';

  @override
  String get syncTroubleOpenPhoneBody =>
      'Mudar para outro app interrompe a conexão';

  @override
  String get syncTroublePermission => 'Permita o acesso à rede local';

  @override
  String get syncTroublePermissionBody =>
      'Nos ajustes do sistema, encontre o Keystow e ative o acesso';

  @override
  String get syncTroubleRetry => 'Procurar novamente';

  @override
  String get syncTroubleManualComputer => 'Digitar o endereço do computador';

  @override
  String get syncTroubleManualPhone => 'Digitar o endereço do celular';

  @override
  String syncTroubleStillNot(String name) {
    return '$name ainda não foi encontrado';
  }

  @override
  String syncTroubleFound(String name) {
    return 'Conectado a $name';
  }

  @override
  String get syncAddressLabel => 'Endereço';

  @override
  String get syncAddressHint => 'Por exemplo, 192.168.1.8';

  @override
  String get syncAddressBody =>
      'Você o encontra nos ajustes de rede do outro dispositivo.';

  @override
  String get syncAddressInvalid =>
      'Endereço inválido. Use o formato 192.168.1.8 ou 192.168.1.8:51234';

  @override
  String get syncAddressFailed =>
      'Não foi possível conectar a este endereço. Confira-o e tente novamente';

  @override
  String get syncDesktopAdd => 'Adicionar';

  @override
  String get syncDesktopIntro =>
      'Sincronização direta na rede local, sem passar por um servidor.';

  @override
  String get syncDesktopThisComputer => 'Este computador';

  @override
  String get syncDesktopPaired => 'Emparelhado';

  @override
  String get syncDesktopNearby => 'Computadores por perto';

  @override
  String get syncDesktopNotPaired => 'Ainda não emparelhado';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n itens',
      one: '$n item',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ativada, com $n dispositivos',
      one: 'Ativada, com $n dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      'O texto copiado aqui chega ao celular quando o Keystow está aberto nele';

  @override
  String get syncDesktopClipHintComputer =>
      'Copie em um computador e cole direto no outro';

  @override
  String get syncDesktopClipNeedsMain =>
      'Só funciona depois de ativar “Sincronização da Área de Transferência” à esquerda';

  @override
  String get syncDesktopSelfNameNote =>
      'Este é o nome que aparece nos seus outros dispositivos.';

  @override
  String get syncDesktopTroubleComputer =>
      'Abra e desbloqueie o Keystow no outro computador';

  @override
  String get syncDesktopTroublePhone =>
      'Abra e desbloqueie o Keystow no celular';

  @override
  String get syncDesktopAddPhone => 'Adicionar um celular';

  @override
  String get syncDesktopAddPhoneSub => 'Escaneie com o Keystow no celular';

  @override
  String get syncDesktopStep1 => 'Abra o Keystow no celular';

  @override
  String get syncDesktopStep2 =>
      'Vá em “Ajustes” e escolha “Dispositivos e sincronização”';

  @override
  String get syncDesktopStep3 =>
      'Toque em “Escanear para emparelhar” e aponte para o código QR';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'O código QR expira em $time e só pode ser usado uma vez.';
  }

  @override
  String get syncDesktopCodeExpired => 'O código QR expirou';

  @override
  String get syncDesktopNewCode => 'Novo código';

  @override
  String syncDesktopPairWith(String name) {
    return 'Emparelhar com $name';
  }

  @override
  String get syncDesktopPairWithSub =>
      'Continue somente se os dois computadores mostrarem o mesmo número';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return 'Olhe a tela de $name. Se os números forem diferentes, outro dispositivo está se passando por ele: clique em “$different”.';
  }

  @override
  String get syncDesktopSameTouch => 'São iguais, confirmar com o Touch ID';

  @override
  String get syncDesktopSamePassword => 'São iguais, digitar a senha mestra';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return 'Itens: $local neste computador e $remote em $name. Depois de mesclar, serão $total nos dois.';
  }

  @override
  String get syncDesktopMergeGainSelf => 'Novos neste computador';

  @override
  String get syncDesktopDoneBody =>
      'A partir de agora, eles sincronizam automaticamente quando estiverem na mesma rede Wi-Fi com o Keystow aberto e desbloqueado. Você pode desfazer esta mesclagem em “Dispositivos” por 7 dias.';

  @override
  String get syncDesktopRetry => 'Tentar novamente';

  @override
  String get syncDesktopClipSub => 'Copie em um dispositivo e cole em outro';

  @override
  String get syncDesktopClipMainHint =>
      'Automático entre computadores; no celular, com o Keystow aberto';

  @override
  String get syncDesktopClipSkip => 'Ignorar conteúdo oculto';

  @override
  String get syncDesktopClipSkipHint =>
      'Ignora somente o conteúdo marcado como oculto. Alguns gerenciadores de senhas não fazem essa marcação, e as senhas copiadas deles são enviadas mesmo assim.';

  @override
  String get syncDesktopClipFooter =>
      'Somente texto. O histórico fica apenas na memória, com no máximo 20 entradas.';

  @override
  String get syncDesktopClipBlocked =>
      'O sistema não permite que o Keystow leia a Área de Transferência';

  @override
  String get syncDesktopClipBlockedBody =>
      'Em “Ajustes do Sistema › Privacidade e Segurança › Colar de Outros Apps”, mude o Keystow para “Permitir”.';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return 'Nenhum dispositivo está usando ainda. Escolha um dispositivo emparelhado e ative “$toggle”.';
  }

  @override
  String get syncDesktopOpenSettings => 'Abrir Ajustes do Sistema';

  @override
  String get syncDesktopConflictTitle => 'Alterados nos dois';

  @override
  String get syncDesktopConflictSub => 'Alterado nos dois dispositivos';

  @override
  String get syncDesktopConflictSubLong =>
      'Este item foi alterado nos dois dispositivos enquanto estavam desconectados';

  @override
  String get syncDesktopConflictIntro =>
      'Por enquanto, a versão mais recente está em uso. Só as diferenças são mostradas:';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time, em uso';
  }

  @override
  String get syncDesktopConflictKeep => 'Continuar com esta';

  @override
  String get syncDesktopConflictUse => 'Usar esta';

  @override
  String get syncDesktopConflictBoth => 'Manter as duas';

  @override
  String get syncDesktopConflictNotePassword =>
      'A senha que você não escolher fica no histórico de senhas e não é perdida.';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return 'A versão que você não escolher não será mantida. Se quiser as duas, escolha “$both”.';
  }

  @override
  String get syncDesktopConflictEmpty => 'Vazio';

  @override
  String get syncDesktopConflictDone => 'Tudo resolvido';

  @override
  String get syncDesktopConflictDoneBody =>
      'Não há itens alterados nos dois dispositivos.';

  @override
  String get syncDesktopConflictOtherField => 'Outro conteúdo';

  @override
  String get shellMenuAbout => 'Sobre o Keystow';

  @override
  String get shellMenuSettings => 'Ajustes…';

  @override
  String get shellMenuServices => 'Serviços';

  @override
  String get shellMenuHide => 'Ocultar Keystow';

  @override
  String get shellMenuHideOthers => 'Ocultar Outros';

  @override
  String get shellMenuShowAll => 'Mostrar Tudo';

  @override
  String get shellMenuQuit => 'Encerrar Keystow';

  @override
  String get shellMenuFile => 'Arquivo';

  @override
  String get shellMenuLock => 'Bloquear Cofre';

  @override
  String get shellMenuCloseWindow => 'Fechar Janela';

  @override
  String get shellMenuEdit => 'Editar';

  @override
  String get shellMenuUndo => 'Desfazer';

  @override
  String get shellMenuRedo => 'Refazer';

  @override
  String get shellMenuCut => 'Cortar';

  @override
  String get shellMenuCopy => 'Copiar';

  @override
  String get shellMenuPaste => 'Colar';

  @override
  String get shellMenuSelectAll => 'Selecionar Tudo';

  @override
  String get shellMenuFind => 'Buscar';

  @override
  String get shellMenuView => 'Visualizar';

  @override
  String get shellMenuFullScreen => 'Tela Cheia';

  @override
  String get shellMenuWindow => 'Janela';

  @override
  String get shellMenuMinimize => 'Minimizar';

  @override
  String get shellMenuZoom => 'Zoom';

  @override
  String get shellMenuBringAllToFront => 'Trazer Todas para a Frente';

  @override
  String get shellOpenMain => 'Abrir janela principal';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys para abrir';
  }

  @override
  String get shellOpenItem => 'Abrir';

  @override
  String get shellLocked => 'O cofre está bloqueado';

  @override
  String get shellUnlockTouchId => 'Desbloquear com o Touch ID';

  @override
  String get shellPasswordOr => 'Ou digite a senha mestra';

  @override
  String get shellSetup =>
      'Ainda não há um cofre. Crie um na janela principal.';

  @override
  String get shellEmpty => 'Nenhum item ainda';

  @override
  String shellCopied(String label) {
    return 'Copiado: $label. Apagado em 30 segundos.';
  }

  @override
  String shellMissing(String label) {
    return 'Este item não tem: $label';
  }

  @override
  String shellSynced(String name) {
    return '$name sincronizado';
  }

  @override
  String get desktopSyncOk => 'Em dia';

  @override
  String get desktopSyncBusy => 'Sincronizando';

  @override
  String get desktopSyncAttention => 'Pendente';

  @override
  String get desktopSyncOffline => 'Offline';

  @override
  String get desktopSendButton => 'Enviar para dispositivo';

  @override
  String get desktopTotpFromImage => 'Ler imagem';

  @override
  String get desktopTotpNoCode =>
      'Nenhum código QR de verificação encontrado nesta imagem';

  @override
  String get desktopClipboardA11y => 'Área de Transferência';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return 'Área de Transferência, conectada a $name';
  }

  @override
  String get syncDesktopConflictKeepShort => 'Manter';

  @override
  String get syncDesktopConflictIconDiff => 'Diferente da outra versão';

  @override
  String syncUndoUntil(String date) {
    return 'Disponível até $date';
  }

  @override
  String get desktopEntryHint => 'Já usa no celular? Sincronize direto de lá.';

  @override
  String get desktopEntryFromDevice => 'Sincronizar de outro dispositivo';

  @override
  String get desktopEntryNew => 'Criar um cofre';

  @override
  String get desktopSetupForSync =>
      'Primeiro, defina uma senha mestra para este computador. Ela pode ser diferente da do celular.';

  @override
  String get desktopUnlockTouchId => 'Desbloquear com o Touch ID';

  @override
  String get desktopOrMasterPassword => 'Ou digite a senha mestra';

  @override
  String get desktopLockSyncNote =>
      'A sincronização do cofre é pausada durante o bloqueio e atualizada após o desbloqueio.';

  @override
  String get desktopGenNewItem => 'Novo item com ela';

  @override
  String desktopGenAnother(String key) {
    return 'Gerar outra ($key)';
  }

  @override
  String get desktopSectionBackup => 'Backup';

  @override
  String get desktopOnlyHere =>
      'Afeta somente este computador, não é sincronizado';

  @override
  String get desktopWindow => 'Janela';

  @override
  String get desktopOpenAtLogin => 'Abrir no início da sessão';

  @override
  String get desktopOpenAtLoginDetail =>
      'Fica somente na barra de menus, sem abrir janela';

  @override
  String get desktopMenuBar => 'Mostrar na barra de menus';

  @override
  String get desktopMenuBarDetail =>
      'Quando desativado, fechar a janela encerra o app e também interrompe a Área de Transferência e a sincronização';

  @override
  String get desktopHotkey => 'Atalho de teclado da janela rápida';

  @override
  String get desktopHotkeyDetail => 'Funciona em qualquer app';

  @override
  String get desktopHotkeyTaken =>
      'Outro app já usa este atalho. Escolha um diferente.';

  @override
  String get desktopHotkeyNone => 'Não definido';

  @override
  String get desktopHotkeyPress =>
      'Pressione o novo atalho. Ele deve incluir ⌘, ⌥ ou ⌃.';

  @override
  String get desktopHotkeyClear => 'Sem atalho';

  @override
  String get desktopCloseAfterCopy => 'Fechar a janela rápida depois de copiar';

  @override
  String get desktopAutoLockDetail => 'Bloqueia após este tempo sem atividade';

  @override
  String get desktopSleepLock =>
      'Bloquear quando o computador entrar em repouso ou for bloqueado';

  @override
  String get desktopSleepLockDetail =>
      'Sempre ativado, não pode ser desativado';

  @override
  String get desktopTouchIdUnlock => 'Desbloqueio com o Touch ID';

  @override
  String get desktopChangePwdDetail =>
      'Não afeta a senha mestra dos outros dispositivos';

  @override
  String get desktopScreenCaptureDetail =>
      'Quando desativado, as janelas do Keystow não aparecem em capturas de tela nem em gravações de tela';

  @override
  String get desktopClipClear =>
      'Limpar a Área de Transferência automaticamente';

  @override
  String get desktopClipClearDetail =>
      'Depois de copiar uma senha ou um código de verificação';

  @override
  String get desktopBackupNote =>
      'A sincronização não substitui um backup. Itens apagados também somem dos seus outros dispositivos; com um backup, você pode recuperá-los.';

  @override
  String get desktopBackupChange => 'Alterar';

  @override
  String desktopBackedUpAt(String time) {
    return 'Backup: $time';
  }

  @override
  String get desktopCropHint =>
      'Arraste para mover. Role ou faça o gesto de pinça para dar zoom.';

  @override
  String desktopBackedUpAgo(String time) {
    return 'Backup: $time';
  }

  @override
  String get syncDesktopScannedSub => 'Acabou de escanear o código QR';

  @override
  String syncDesktopScannedBody(String name) {
    return 'Continue somente se “$name” for seu dispositivo. Se não foi você que escaneou o código, clique em “Cancelar”.';
  }

  @override
  String get syncDesktopPairAfter =>
      'Depois da sua confirmação, os cofres dos dois dispositivos serão mesclados. As senhas mestras não mudam.';

  @override
  String get syncEmptyStep2 => 'Abra “Dispositivos” e clique em “Adicionar”';

  @override
  String get syncUndoConfirmBody =>
      'O cofre neste dispositivo volta a ser como era antes da mesclagem, e os itens vindos do outro dispositivo são removidos. Os itens que você adicionou ou alterou aqui desde então são mantidos.\n\nTodos os dispositivos serão desemparelhados deste. O outro dispositivo não é afetado: é preciso desfazer a mesclagem nele separadamente.';

  @override
  String get syncPausedPushBody =>
      'O conteúdo dos outros dispositivos será substituído pelo que você restaurou. Se eles tiverem alterações ainda não sincronizadas, as duas versões serão mantidas para você escolher.';

  @override
  String get navDevices => 'Dispositivos';

  @override
  String get shellTotpFromClipboard => 'Ler imagem da Área de Transferência';

  @override
  String get shellClipboardNoImage => 'Não há imagem na Área de Transferência';

  @override
  String get desktopTotpHint => 'Escaneie ou digite';

  @override
  String get restoreNoVaultBody =>
      'Para restaurar, é preciso um cofre para onde restaurar. Defina primeiro uma senha mestra e depois escolha seu backup.\n\nAo restaurar, você vai digitar a senha mestra em uso quando o backup foi feito. O novo cofre pode usar a mesma senha mestra ou uma nova.';

  @override
  String settingsImportSuccessInTrash(int n) {
    return ' ($n na lixeira)';
  }

  @override
  String get syncErrKeyringTitle => 'Não é possível usar o chaveiro do sistema';

  @override
  String get syncErrKeyringBody =>
      'O Keystow guarda a chave de emparelhamento no chaveiro do sistema (GNOME Keyring ou KWallet). Desbloqueie o chaveiro, ou instale um se o sistema não tiver, e tente novamente. Seu cofre não foi alterado.';

  @override
  String get syncTroubleFirewall => 'Permita o Keystow no firewall';

  @override
  String get syncTroubleFirewallBody =>
      'O firewall deste computador pode estar bloqueando as conexões';

  @override
  String get vaultErrorAlreadyExists =>
      'Já existe um cofre neste dispositivo. Digite a senha mestra dele';

  @override
  String get vaultErrorBiometricsChanged =>
      'As digitais ou os rostos cadastrados neste dispositivo mudaram, então o desbloqueio biométrico foi desativado. Desbloqueie com sua senha mestra e ative-o de novo nos ajustes';

  @override
  String get syncDesktopClipWaylandHint =>
      'O texto copiado neste computador só é enviado quando você volta ao Keystow. O texto recebido vai automaticamente para a Área de Transferência.';

  @override
  String get settingsImportUntitled => 'Sem título';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ Não é possível abrir a pasta de backup, então as alterações recentes não estão sendo salvas no backup. Se ela estiver em um disco externo, conecte-o. Caso contrário, escolha a pasta de backup novamente.';

  @override
  String syncSendOffHere(String name, String toggle) {
    return 'Não enviado. Neste dispositivo, escolha $name e ative “$toggle”. Também precisa estar ativado no outro.';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return 'Não enviado. “$toggle” está desativado em $name ou a tela está bloqueada. No Keystow em $name, escolha este dispositivo e ative “$toggle”.';
  }

  @override
  String syncSendPeerLocked(String name) {
    return 'Não enviado, $name está bloqueado. Desbloqueie e envie de novo.';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return 'Não enviado para: $names. Verifique se estão online e se “$toggle” está ativado.';
  }

  @override
  String get syncMergeDiffOther => 'outros dados diferentes';

  @override
  String get syncConflictChanged =>
      'Este item acabou de mudar de novo. Confira o novo conteúdo e escolha.';
}
