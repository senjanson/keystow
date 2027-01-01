// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonConfirm => 'Confirmar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonDone => 'OK';

  @override
  String get commonCopy => 'Copiar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonNotNow => 'Ahora no';

  @override
  String snackCopyFailed(String error) {
    return 'No se ha podido copiar: $error';
  }

  @override
  String get navVault => 'Caja fuerte';

  @override
  String get navGenerator => 'Generador';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get localeSystem => 'Según el sistema';

  @override
  String get localeChooseDialogTitle => 'Elegir idioma';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionSecurity => 'Seguridad';

  @override
  String get settingsSectionData => 'Datos';

  @override
  String get settingsSectionAbout => 'Información';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String get authSetupTitle => 'Establecer contraseña maestra';

  @override
  String get authSetupHelp =>
      'Esta contraseña desbloquea toda tu caja fuerte. No se puede recuperar.';

  @override
  String get authSetupMasterPasswordLabel => 'Contraseña maestra';

  @override
  String get authSetupConfirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get authSetupPasswordTooShort =>
      'La contraseña debe tener al menos 8 caracteres';

  @override
  String get authSetupPasswordRequired => 'Introduce una contraseña';

  @override
  String get authSetupPasswordMismatch => 'Las contraseñas no coinciden';

  @override
  String get authSetupStrengthLabel => 'Seguridad';

  @override
  String get authSetupStrengthUnknown => 'Sin introducir';

  @override
  String get authSetupStrengthWeak => 'Débil';

  @override
  String get authSetupStrengthFair => 'Aceptable';

  @override
  String get authSetupStrengthStrong => 'Segura';

  @override
  String get authSetupStrengthVeryStrong => 'Muy segura';

  @override
  String get authSetupBiometricUnlock => 'Desbloqueo biométrico';

  @override
  String get authSetupBiometricReason =>
      'Verifica tu identidad para activar el desbloqueo biométrico';

  @override
  String get authSetupBiometricSkipped =>
      'Verificación biométrica cancelada; el desbloqueo biométrico no se ha activado.';

  @override
  String get authSetupCreateButton => 'Crear caja fuerte';

  @override
  String get authLockSubtitle => 'Introduce la contraseña maestra';

  @override
  String get authLockPasswordHint => 'Contraseña maestra';

  @override
  String get authLockWrongPassword =>
      'Contraseña incorrecta, inténtalo de nuevo';

  @override
  String authLockWrongPasswordCount(int count) {
    return 'Contraseña incorrecta (intentos fallidos: $count)';
  }

  @override
  String authLockThrottled(String wait) {
    return 'Demasiados intentos fallidos. Vuelve a intentarlo en $wait';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      one: '1 segundo',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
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
  String get vaultListTitle => 'Caja fuerte';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
      zero: '0 elementos',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => 'Agrupado';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => 'Recientes';

  @override
  String get vaultListSortAddedTime => 'Nuevos';

  @override
  String get vaultListSortSheetTitle => 'Ordenar';

  @override
  String get vaultListSortLabelGrouped => 'Agrupado';

  @override
  String get vaultListSortLabelAlphabetical => 'Alfabético';

  @override
  String get vaultListSortLabelRecentlyUsed => 'Usados recientemente';

  @override
  String get vaultListSortLabelNewest => 'Más nuevos primero';

  @override
  String get vaultListFilterAll => 'Todos';

  @override
  String get vaultListOverflowCategories => 'Categorías';

  @override
  String get vaultListOverflowTrash => 'Papelera';

  @override
  String get vaultListSearchHint => 'Buscar título, usuario o URL…';

  @override
  String get vaultListSearchEmpty => 'Escribe para empezar a buscar';

  @override
  String get vaultListSearchNoResult => 'No se han encontrado elementos';

  @override
  String vaultListSearchError(String error) {
    return 'Error en la búsqueda: $error';
  }

  @override
  String get vaultListSectionFavorites => 'Favoritos';

  @override
  String get vaultListSectionOther => 'Otros';

  @override
  String vaultListErrorLoading(String error) {
    return 'Error: $error';
  }

  @override
  String get vaultListTrashDialogTitle => 'Mover a la papelera';

  @override
  String vaultListTrashDialogContent(String title) {
    return '“$title” se moverá a la papelera. Allí podrás restaurarlo o eliminarlo definitivamente.';
  }

  @override
  String get vaultListTrashConfirm => 'Mover a la papelera';

  @override
  String vaultListQuickCopyCopied(String label) {
    return 'Copiado: $label (se borra en 30 s)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return 'Error al cargar: $error';
  }

  @override
  String get vaultListQuickCopyNoData => 'No se han podido cargar los datos';

  @override
  String get vaultListQuickCopyNoFields =>
      'Este tipo de elemento no tiene campos de copia rápida';

  @override
  String get vaultListQuickCopyCopyUsername => 'Copiar nombre de usuario';

  @override
  String get vaultListQuickCopyCopyPassword => 'Copiar contraseña';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'Copiar clave TOTP';

  @override
  String get vaultListQuickCopyCopyCardNumber => 'Copiar número de tarjeta';

  @override
  String get vaultListQuickCopyCopyCvv => 'Copiar CVV';

  @override
  String get vaultListQuickCopyLabelUsername => 'nombre de usuario';

  @override
  String get vaultListQuickCopyLabelPassword => 'contraseña';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'clave TOTP';

  @override
  String get vaultListQuickCopyLabelCardNumber => 'número de tarjeta';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => 'Aún no hay elementos';

  @override
  String get vaultListEmptySubtitle => 'Toca + para añadir tu primer elemento';

  @override
  String get vaultListDbIntegrityTitle =>
      'Error en la comprobación de integridad de la base de datos';

  @override
  String get vaultListDbIntegrityContent =>
      'Es posible que la base de datos esté dañada.\n\nTe recomendamos restaurar una copia de seguridad de inmediato o pedir ayuda al desarrollador.';

  @override
  String get vaultListDbIntegrityIgnore => 'Ignorar';

  @override
  String get vaultListDbIntegrityRestore => 'Restaurar copia';

  @override
  String get vaultListIosBackupTitle => 'Configurar copia automática';

  @override
  String get vaultListIosBackupContent =>
      'Para no perder datos si la app falla o se elimina, te recomendamos encarecidamente activar ahora la copia de seguridad automática: elige una carpeta en la app Archivos (mejor una carpeta de iCloud Drive o de otro servicio en la nube) y allí se guardarán automáticamente copias de seguridad cifradas.\n\nPuedes cambiarlo más adelante en Ajustes.';

  @override
  String get vaultListIosBackupLater => 'Más tarde';

  @override
  String get vaultListIosBackupIcloud => 'Activar iCloud';

  @override
  String get vaultListIosBackupChooseDir => 'Elegir carpeta';

  @override
  String get vaultListIosIcloudUnavailable =>
      'iCloud no está disponible en este dispositivo. Elige una carpeta externa.';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud no está disponible. Asegúrate de haber iniciado sesión en iCloud y de tener iCloud Drive activado. Si sigue sin funcionar, esta versión no tiene acceso a iCloud; elige una carpeta.';

  @override
  String get vaultListIosIcloudEnabled =>
      'Copia de seguridad en iCloud Drive activada';

  @override
  String get vaultListIosNoDirSelected =>
      'No se ha seleccionado ninguna carpeta. Te lo recordaremos la próxima vez que abras la app.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return 'Copia automática activada: $dir';
  }

  @override
  String get vaultEditNavCancel => 'Cancelar';

  @override
  String get vaultEditNavSave => 'Guardar';

  @override
  String get vaultEditNavTitleNew => 'Nuevo elemento';

  @override
  String get vaultEditNavTitleEdit => 'Editar';

  @override
  String get vaultEditDiscardTitle => '¿Descartar cambios?';

  @override
  String get vaultEditDiscardContent =>
      'Tienes cambios sin guardar.\nDescartarlos no se puede deshacer.';

  @override
  String get vaultEditDiscardKeepEditing => 'Seguir editando';

  @override
  String get vaultEditDiscardConfirm => 'Descartar';

  @override
  String get vaultDraftLossTitle => 'Tienes cambios sin guardar';

  @override
  String get vaultDraftLossContent =>
      'Estabas editando un elemento antes del bloqueo y no se guardó.\nDesbloquea para seguir editando. Si sales ahora, los cambios se perderán.';

  @override
  String get vaultDraftLossStay => 'No salir';

  @override
  String get vaultDraftLossQuit => 'Salir de todos modos';

  @override
  String get vaultEditLeftoverTitle => 'Hay contenido que no se guardará';

  @override
  String get vaultEditLeftoverBody =>
      'Al cambiar el tipo, no hay lugar para estos datos y no se guardarán:';

  @override
  String get vaultEditLeftoverSave => 'Guardar de todos modos';

  @override
  String vaultEditSaveFailed(String error) {
    return 'No se ha podido guardar: $error';
  }

  @override
  String get vaultEditFieldTitle => 'Título';

  @override
  String get vaultEditFieldTitleHint => 'p. ej., GitHub';

  @override
  String get vaultEditFieldTitleRequired => 'Introduce un título';

  @override
  String get vaultEditTypeLogin => 'Inicio de sesión';

  @override
  String get vaultEditTypeCard => 'Tarjeta';

  @override
  String get vaultEditTypeIdentity => 'Identidad';

  @override
  String get vaultEditTypeNote => 'Nota';

  @override
  String get vaultEditSectionCredentials => 'Credenciales';

  @override
  String get vaultEditSectionNotes => 'Notas';

  @override
  String get vaultEditSectionCard => 'Tarjeta';

  @override
  String get vaultEditSectionIdentity => 'Identidad';

  @override
  String get vaultEditSectionAddress => 'Dirección';

  @override
  String get vaultEditSectionNoteContent => 'Nota';

  @override
  String get vaultEditSectionOrganise => 'Organizar';

  @override
  String get vaultEditFieldUsername => 'Nombre de usuario';

  @override
  String get vaultEditFieldPassword => 'Contraseña';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => 'Nota';

  @override
  String get vaultEditFieldCardholder => 'Titular';

  @override
  String get vaultEditFieldCardNumber => 'Número';

  @override
  String get vaultEditFieldCardBrand => 'Marca';

  @override
  String get vaultEditFieldExpMonth => 'Mes de caducidad';

  @override
  String get vaultEditFieldExpYear => 'Año de caducidad';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => 'Nombre';

  @override
  String get vaultEditFieldLastName => 'Apellidos';

  @override
  String get vaultEditFieldEmail => 'Correo electrónico';

  @override
  String get vaultEditFieldPhone => 'Teléfono';

  @override
  String get vaultEditFieldAddress => 'Dirección';

  @override
  String get vaultEditHintOptional => 'Opcional';

  @override
  String get vaultEditHintCardholderName => 'Nombre en la tarjeta';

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
  String get vaultEditHintSecureNote => 'Escribe aquí tu nota cifrada…';

  @override
  String get vaultEditNoteRequired => 'Introduce un contenido';

  @override
  String get vaultEditPasswordHintAutoGenerate =>
      'Toca el botón para generarla';

  @override
  String get vaultEditTotpHint =>
      'Escanea el código QR o introdúcelo manualmente';

  @override
  String get vaultEditNotesHint => 'Añadir notas…';

  @override
  String get vaultEditAddUrl => 'Añadir URL';

  @override
  String get vaultEditFieldCategory => 'Categoría';

  @override
  String get vaultEditFieldFavorite => 'Favorito';

  @override
  String get vaultEditCategoryNone => 'Ninguna';

  @override
  String get vaultEditCategoryPickerTitle => 'Elegir categoría';

  @override
  String get vaultEditCategoryPickerNone => 'Ninguna';

  @override
  String vaultDetailLoadError(String error) {
    return 'Error al cargar: $error';
  }

  @override
  String get vaultDetailNotFound => 'Elemento no encontrado';

  @override
  String get vaultDetailSectionCustom => 'Personalizado';

  @override
  String get vaultDetailSectionHistory => 'Historial';

  @override
  String get vaultDetailFieldWebsite => 'Sitio web';

  @override
  String get vaultDetailFieldExpiry => 'Caducidad';

  @override
  String get vaultDetailFieldName => 'Nombre';

  @override
  String get vaultDetailFieldContent => 'Contenido';

  @override
  String get vaultDetailTotpInvalidKey => 'Clave no válida';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return 'Copiado: $label (se borra en 30 s)';
  }

  @override
  String get vaultDetailHistoryLastUsed => 'Último uso';

  @override
  String get vaultDetailHistoryModified => 'Modificado';

  @override
  String get vaultDetailHistoryCreated => 'Creado';

  @override
  String get vaultDetailTimeJustNow => 'ahora mismo';

  @override
  String get vaultDetailMoreTooltip => 'Más';

  @override
  String get vaultTrashTitle => 'Papelera';

  @override
  String get vaultTrashEmpty => 'Vaciar';

  @override
  String get vaultTrashBannerText =>
      'Los elementos se eliminan automáticamente a los 30 días.';

  @override
  String get vaultTrashEmptyTitle => 'La papelera está vacía';

  @override
  String vaultTrashDaysLeft(int days) {
    return 'Quedan $days d';
  }

  @override
  String get vaultTrashMenuRestore => 'Restaurar';

  @override
  String get vaultTrashMenuDelete => 'Eliminar definitivamente';

  @override
  String get vaultTrashMenuTooltip => 'Acciones';

  @override
  String get vaultTrashConfirmEmptyTitle => 'Vaciar la papelera';

  @override
  String get vaultTrashConfirmEmptyContent =>
      'Todos los elementos de la papelera se eliminarán definitivamente y no se podrán recuperar.';

  @override
  String get vaultTrashConfirmEmptyAction => 'Vaciar';

  @override
  String get vaultTrashConfirmDeleteTitle => 'Eliminar definitivamente';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '“$title” se eliminará definitivamente y no se podrá recuperar.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '“$title” restaurado';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '“$title” eliminado definitivamente';
  }

  @override
  String vaultTrashLoadError(String error) {
    return 'Error al cargar: $error';
  }

  @override
  String get vaultHealthTitle => 'Estado de las contraseñas';

  @override
  String vaultHealthScanError(String error) {
    return 'Error en el análisis: $error';
  }

  @override
  String get vaultHealthScanning => 'Analizando la caja fuerte…';

  @override
  String get vaultHealthHeadlineAllClear => 'Todo en orden';

  @override
  String get vaultHealthHeadlineGood => 'Bien, pero…';

  @override
  String get vaultHealthHeadlineNeedsAttention => 'Requiere atención';

  @override
  String get vaultHealthScoreOf100 => 'DE 100';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return 'Elementos que requieren atención: $issues de $total.';
  }

  @override
  String get vaultHealthStatWeak => 'Débiles';

  @override
  String get vaultHealthStatReused => 'Reutilizadas';

  @override
  String get vaultHealthKindWeak => 'Débil';

  @override
  String get vaultHealthKindReused => 'Reutilizada';

  @override
  String get vaultHealthKindUnreadable => 'Ilegible';

  @override
  String get vaultHealthAllClearTitle => 'Todo en orden';

  @override
  String get vaultHealthAllClearSubtitle =>
      'No se han encontrado contraseñas débiles ni reutilizadas';

  @override
  String get vaultTotpNavCancel => 'Cancelar';

  @override
  String get vaultTotpTitle => 'Escanear QR';

  @override
  String get vaultTotpFrameHint => 'Coloca el código dentro del marco';

  @override
  String get vaultTotpEnterManually => 'Introducir clave manualmente';

  @override
  String get vaultIconTitle => 'Elegir icono';

  @override
  String get vaultIconSearchHint => 'Buscar';

  @override
  String get vaultIconTabBrands => 'Marcas';

  @override
  String get vaultIconTabUpload => 'Subir';

  @override
  String get vaultIconCurrentLabel => 'Actual';

  @override
  String get vaultIconPickFromGallery => 'Elegir de la fototeca';

  @override
  String get vaultIconAutoCrop => 'Se recorta automáticamente en cuadrado';

  @override
  String get vaultIconSelectButton => 'Seleccionar foto';

  @override
  String vaultIconUploadError(String error) {
    return 'Error al procesar la imagen: $error';
  }

  @override
  String get vaultIconResetToAuto => 'Volver al icono automático';

  @override
  String get vaultIconNoMatch => 'No se han encontrado marcas';

  @override
  String get vaultIconCropTitle => 'Recortar icono';

  @override
  String get catTitle => 'Categorías';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías',
      one: '1 categoría',
      zero: '0 categorías',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
      zero: '0 elementos',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => 'Aún no hay categorías';

  @override
  String get catEmptyAddFirst => 'Añadir la primera categoría';

  @override
  String get catDialogTitleNew => 'Nueva categoría';

  @override
  String get catDialogTitleEdit => 'Editar categoría';

  @override
  String get catFieldNameLabel => 'Nombre de la categoría';

  @override
  String get catFieldNameHint => 'p. ej., Trabajo';

  @override
  String get catSectionIcon => 'Icono';

  @override
  String get catSectionColor => 'Color';

  @override
  String get catDeleteTitle => 'Eliminar categoría';

  @override
  String catDeleteContent(String name) {
    return '¿Eliminar la categoría “$name”? Los elementos de esta categoría quedarán sin categoría.';
  }

  @override
  String get genTitle => 'Generador';

  @override
  String get genCopiedSnack => 'Copiado · se borra en 30 s';

  @override
  String get genGeneratedLabel => 'Generada';

  @override
  String genWordCount(int count) {
    return '$count palabras';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars caracteres · entropía $bits bits';
  }

  @override
  String get genStrengthLabel => 'Seguridad';

  @override
  String get genModeRandom => 'Aleatoria';

  @override
  String get genModePassphrase => 'Frase de contraseña';

  @override
  String get genModePassword => 'Contraseña';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => 'Longitud';

  @override
  String get genWords => 'Palabras';

  @override
  String get genUppercase => 'Mayúsculas';

  @override
  String get genLowercase => 'Minúsculas';

  @override
  String get genDigits => 'Números';

  @override
  String get genSymbols => 'Símbolos';

  @override
  String get genSeparatorLabel => 'Separador';

  @override
  String get genSepHyphen => 'Guion';

  @override
  String get genSepUnderscore => 'Guion bajo';

  @override
  String get genSepDot => 'Punto';

  @override
  String get genSepSpace => 'Espacio';

  @override
  String genHistoryTitle(int count) {
    return 'Recientes · $count';
  }

  @override
  String get genClearHistory => 'Borrar historial';

  @override
  String get genUsePassword => 'Usar';

  @override
  String get genUseTooltip => 'Usar esta contraseña';

  @override
  String get genSheetTitle => 'Generar contraseña';

  @override
  String get settingsAutoLockPickerTitle => 'BLOQUEO AUTOMÁTICO';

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
  String get settingsAutoLock => 'Bloqueo automático';

  @override
  String get settingsHealthReport => 'Informe de estado';

  @override
  String get settingsChangeMasterPassword => 'Cambiar contraseña maestra';

  @override
  String get settingsRebindBiometrics => 'Volver a vincular la biometría';

  @override
  String get settingsChangePwdTitle => 'Cambiar contraseña maestra';

  @override
  String get settingsChangePwdCurrentLabel => 'Contraseña actual';

  @override
  String get settingsChangePwdCurrentRequired =>
      'Introduce la contraseña actual';

  @override
  String get settingsChangePwdNewLabel => 'Nueva contraseña';

  @override
  String get settingsChangePwdConfirmLabel => 'Confirmar nueva contraseña';

  @override
  String get settingsChangePwdInputHint => 'Introduce la contraseña';

  @override
  String get settingsChangePwdSuccess => 'Contraseña maestra actualizada';

  @override
  String get settingsBackupFolder => 'Carpeta de copias';

  @override
  String get settingsBackupNow => 'Hacer copia ahora';

  @override
  String get settingsResetToDefaultFolder =>
      'Volver a la carpeta predeterminada';

  @override
  String get settingsCompleteIosSetup => 'Completar configuración de iOS';

  @override
  String get settingsBackupNowUnlockFirst =>
      'Primero desbloquea la caja fuerte';

  @override
  String get settingsBackupSuccess => 'Copia de seguridad completada';

  @override
  String get settingsBackupFailed =>
      'Error en la copia de seguridad. Revisa los permisos de la carpeta o la conexión con la nube';

  @override
  String get settingsAutoBackupDirSet =>
      'Carpeta de copias establecida. Copia automática de iOS activada';

  @override
  String get settingsAutoBackupDirSetGeneric => 'Carpeta de copias establecida';

  @override
  String get settingsPickFolderDialogTitle => 'Seleccionar carpeta de copias';

  @override
  String get settingsBackupDirCleared =>
      'Ya no se hacen copias en esta carpeta. Las copias automáticas no continuarán hasta que vuelvas a configurarlas';

  @override
  String get settingsBackupDirClearedGeneric =>
      'Carpeta de copias predeterminada restablecida';

  @override
  String get settingsSandboxWarningTitle =>
      'Atención: la carpeta está dentro del entorno aislado (sandbox) de la app';

  @override
  String get settingsSandboxWarningContent =>
      'La carpeta que has seleccionado está dentro del entorno aislado (sandbox) de esta app. Si desinstalas o reinstalas la app, se eliminarán definitivamente todos los archivos de copia de seguridad.\n\nElige una carpeta fuera de la app, por ejemplo:\n• macOS: ~/Documents, un disco externo, iCloud Drive\n• Android: Descargas, Documentos o una carpeta pública de una tarjeta SD\n• iOS: usa la app Archivos para elegir una carpeta de iCloud Drive o fuera de la app\n\n¿Usar esta carpeta de todos modos?';

  @override
  String get settingsSandboxWarningUseAnyway => 'Usar de todos modos';

  @override
  String get settingsIosAutoBackupSetupTitle =>
      'Activar copia automática de iOS';

  @override
  String get settingsIosAutoBackupSetupContent =>
      'Para evitar que el sistema vacíe la carpeta Documents predeterminada al desinstalar o reinstalar la app, la copia automática de iOS necesita configurarse una vez.\n\nElige una de estas opciones:\n1. Seleccionar una carpeta fuera del entorno aislado de la app (se recomienda iCloud Drive)\n2. Activar la copia en la nube de iCloud Drive';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'Activar iCloud';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => 'Elegir carpeta';

  @override
  String get iosBackupWirelessDataNote =>
      'Después de elegir una carpeta, es posible que iOS te pregunte si quieres permitir los datos inalámbricos. El sistema lo muestra al acceder a la carpeta; la copia solo se escribe en la carpeta que has elegido y este paso no necesita conexión a la red.';

  @override
  String get settingsBannerIosNotConfigured =>
      'La copia automática de iOS no está activada. Primero debes seleccionar una carpeta fuera del entorno aislado de la app o activar la copia en la nube.';

  @override
  String get settingsBannerAndroidDefault =>
      'Si no hay ninguna carpeta configurada, la copia automática se guarda en “PasswordVault Backups”, dentro de la carpeta Descargas del sistema, que se conserva al desinstalar la app. Se pierde si pierdes el teléfono o lo restableces a los valores de fábrica, así que copia de vez en cuando los archivos de copia de seguridad a un ordenador o a la nube.';

  @override
  String get settingsBannerIosCloudOnly =>
      'En iOS, la copia automática local requiere seleccionar una carpeta externa con la app Archivos. Ahora mismo solo está activada la copia en la nube; plantéate seleccionar también una carpeta externa como segunda capa de protección.';

  @override
  String get settingsBannerDefault =>
      'Si no hay ninguna carpeta configurada, la copia se guarda en la ubicación predeterminada. Te recomendamos activar también la copia en la nube o elegir una carpeta fuera de la app.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ La carpeta de copias actual está dentro del entorno aislado de la app. Si desinstalas o reinstalas la app, se eliminarán todas las copias. Cambia a una carpeta fuera del entorno aislado o activa la copia en la nube.';

  @override
  String get settingsBackupDirDetailNotConfigured => 'Sin configurar';

  @override
  String get settingsBackupDirDetailNoLocalFolder =>
      'Ninguna carpeta local seleccionada';

  @override
  String get settingsBackupDirDetailDefault => 'Predeterminada';

  @override
  String get settingsBackupDirDetailLoading => 'Cargando…';

  @override
  String get settingsICloudUploaded => 'La última copia está en iCloud';

  @override
  String get settingsICloudUploading =>
      'Guardada en este dispositivo, pendiente de subir';

  @override
  String get settingsICloudQuotaExceeded =>
      'iCloud está lleno. La última copia no se ha subido';

  @override
  String get settingsICloudUploadFailed =>
      'No se ha podido subir la última copia';

  @override
  String get settingsICloudBackupMissing =>
      'Falta la última copia. Haz una copia ahora';

  @override
  String get settingsICloudBackup => 'Copia en iCloud Drive';

  @override
  String get settingsICloudUnavailableHint =>
      'No disponible. Activa iCloud Drive en los Ajustes de iOS y vuelve';

  @override
  String get settingsICloudUnavailable =>
      'iCloud no está disponible. Asegúrate de haber iniciado sesión en iCloud y de tener iCloud Drive activado. Si sigue sin funcionar, esta versión no tiene acceso a iCloud; usa una carpeta de copias.';

  @override
  String get settingsICloudEnabled => 'Copia en iCloud Drive activada';

  @override
  String get settingsICloudDisabledIosWarning =>
      'Copia en iCloud Drive desactivada. La copia automática de iOS está en pausa';

  @override
  String get settingsICloudDisabled => 'Copia en iCloud Drive desactivada';

  @override
  String get settingsGDriveSignInCanceled =>
      'No se ha completado el inicio de sesión en Google';

  @override
  String get settingsGDrivePermissionNeeded =>
      'No se ha concedido acceso a Drive. Vuelve a intentarlo y marca la casilla de Google Drive en la página de Google';

  @override
  String get settingsGDrivePermissionMissing =>
      'Sin acceso a Drive. Toca para volver a permitirlo';

  @override
  String get settingsGDriveQuotaExceeded =>
      'Google Drive está lleno. La última copia no se ha subido';

  @override
  String get settingsGDriveOffline =>
      'No se puede conectar con Google. Revisa tu conexión a la red';

  @override
  String get settingsGDriveUploadFailed =>
      'La última solicitud a Google Drive ha fallado. Toca “Hacer copia ahora” para reintentarlo';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Copia en Google Drive desactivada. La copia automática de iOS está en pausa';

  @override
  String get settingsGDriveBackup => 'Copia en Google Drive';

  @override
  String get settingsGDriveConnected => 'Conectado';

  @override
  String get settingsGDriveSignInRequired => 'Hay que iniciar sesión en Google';

  @override
  String get settingsGDriveSignInFailed =>
      'Error al iniciar sesión en Google. Inténtalo de nuevo';

  @override
  String get settingsGDriveEnabled => 'Copia en Google Drive activada';

  @override
  String get settingsGDriveDisabled => 'Copia en Google Drive desactivada';

  @override
  String get settingsExportEncryptedBackup =>
      'Exportar copia de seguridad cifrada';

  @override
  String get settingsImportBackup => 'Importar desde archivo .pvbak';

  @override
  String get settingsExportBackupHint =>
      'Protegida con tu contraseña maestra actual';

  @override
  String get settingsImportBackupHint =>
      'Introduce la contraseña maestra que usabas entonces';

  @override
  String get settingsImportBitwarden => 'Importar desde CSV de Bitwarden';

  @override
  String get settingsExportCsv => 'Exportar como CSV';

  @override
  String get settingsExportCsvTitle => 'Exportar CSV en texto sin cifrar';

  @override
  String get settingsExportCsvContent =>
      'El archivo CSV contendrá todas las contraseñas en texto sin cifrar (incluidos el nombre de usuario, la contraseña y la clave TOTP).\n\nHazlo solo en un entorno seguro. Elimina el archivo en cuanto termines de exportarlo y no lo envíes por canales no seguros.';

  @override
  String get settingsExportCsvConfirm => 'Exportar';

  @override
  String get settingsExportSubject => 'Exportación CSV de Keystow';

  @override
  String get settingsExportJson => 'Exportar como JSON';

  @override
  String get settingsExportJsonSubtitle =>
      'Incluye tarjetas e identidades; se puede volver a importar';

  @override
  String get settingsExportJsonContent =>
      'El archivo JSON contendrá todos los elementos en texto sin cifrar: nombres de usuario, contraseñas, claves TOTP, números de tarjeta y códigos de seguridad, identidades y notas.\n\nHazlo solo en un entorno seguro. Elimina el archivo en cuanto termines de exportarlo y no lo envíes por canales no seguros.';

  @override
  String get settingsExportJsonNotIncluded =>
      'No se incluyen los elementos de la papelera ni los iconos personalizados. Para pasarlo todo a un dispositivo nuevo, usa una copia de seguridad cifrada.';

  @override
  String get settingsExportJsonSubject => 'Exportación JSON de Keystow';

  @override
  String settingsExportFailed(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String get settingsImportModeTitle => 'Elegir modo de importación';

  @override
  String get settingsImportModeContent =>
      'Restaurar sobrescribiendo: los elementos de la copia sobrescriben los datos existentes; los elementos que solo están en la caja fuerte actual se conservan.\n\nCombinar añadiendo: solo se importan los elementos que aún no están en la caja fuerte; los elementos existentes se omiten.';

  @override
  String get settingsImportModeAppend => 'Combinar añadiendo';

  @override
  String get settingsImportModeOverwrite => 'Restaurar sobrescribiendo';

  @override
  String get settingsImportPasswordTitle =>
      'Introduce la contraseña maestra de la copia';

  @override
  String get settingsImportPasswordLabel => 'Contraseña maestra';

  @override
  String get settingsImportOk => 'OK';

  @override
  String get settingsImportReadFileFailed => 'No se puede leer el archivo';

  @override
  String get settingsImportUnlockFirst => 'Primero desbloquea la caja fuerte';

  @override
  String get settingsImportProgress => 'Importando…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total elementos';
  }

  @override
  String get settingsImportAnalyzing => 'Analizando el archivo…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return 'Error al importar: $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return 'Copia restaurada. Añadidos: $added$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return ', sobrescritos: $n';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return ', omitidos: $n';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return ', con error: $n';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '$imported elementos importados$skipped$errors',
      one: '1 elemento importado$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostPasskeys(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'No se han importado las llaves de acceso de $n elementos. Conserva tu caja fuerte anterior o es posible que no puedas iniciar sesión en esas cuentas.',
      one:
          'No se ha importado la llave de acceso de 1 elemento. Conserva tu caja fuerte anterior o es posible que no puedas iniciar sesión en esa cuenta.',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostAttachments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n elementos tienen adjuntos cuyos archivos no se han importado. Conserva los archivos originales.',
      one:
          '1 elemento tiene adjuntos cuyos archivos no se han importado. Conserva los archivos originales.',
    );
    return '$_temp0';
  }

  @override
  String get settingsVersionTitle => 'Versión';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count min',
      one: 'hace 1 min',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count h',
      one: 'hace 1 h',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return 'Error al cargar: $error';
  }

  @override
  String get routerItemNotFound => 'El elemento no existe o se ha eliminado';

  @override
  String routerPageNotFound(String error) {
    return 'Página no encontrada: $error';
  }

  @override
  String get brandCatPopular => 'Populares';

  @override
  String get brandCatCnSocial => 'Redes sociales y mensajería (China)';

  @override
  String get brandCatCnShopping => 'Compras y estilo de vida (China)';

  @override
  String get brandCatCnFinance => 'Finanzas (China)';

  @override
  String get brandCatGlobalTech => 'Tecnología internacional';

  @override
  String get brandCatGlobalSocial => 'Mensajería internacional';

  @override
  String get brandCatGlobalFinance => 'Finanzas internacionales';

  @override
  String get brandCatGlobalShopping => 'Compras internacionales';

  @override
  String get brandCatGlobalMedia => 'Streaming y noticias';

  @override
  String get brandCatTravel => 'Viajes';

  @override
  String get brandCatFood => 'Comida y reparto';

  @override
  String get brandCatCloud => 'Nube';

  @override
  String get brandCatEmail => 'Correo';

  @override
  String get brandCatGaming => 'Videojuegos';

  @override
  String get brandCatSecurity => 'Seguridad y herramientas';

  @override
  String get vaultErrorSetupFailed =>
      'No se ha podido inicializar la caja fuerte. Inténtalo de nuevo';

  @override
  String get vaultErrorUnlockUnknown =>
      'Error de la caja fuerte. Inténtalo de nuevo más tarde';

  @override
  String get vaultErrorBiometricFailed =>
      'Error en el desbloqueo biométrico. Usa la contraseña maestra';

  @override
  String get vaultEditDraftRestored =>
      'Se han restaurado los cambios que no habías guardado antes de que se bloqueara la caja fuerte';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      'Esta actualización requiere desbloquear una vez con tu contraseña maestra. Después, el desbloqueo biométrico volverá a funcionar.';

  @override
  String get vaultErrorOldPasswordWrong => 'La contraseña actual es incorrecta';

  @override
  String get vaultErrorSaveNewMasterFailed =>
      'No se ha podido guardar la nueva contraseña maestra';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      'No se ha podido cambiar la contraseña maestra y la reversión no se ha completado. Revisa tus datos de inmediato';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      'No se ha podido cambiar la contraseña maestra. Los datos se han revertido a su estado anterior';

  @override
  String get vaultErrorBackupCorrupted =>
      'El archivo de copia de seguridad está dañado o no es una copia compatible';

  @override
  String get authLockBiometricReason =>
      'Verifica tu identidad para desbloquear la caja fuerte';

  @override
  String get settingsExportShareSubject => 'Copia de seguridad de Keystow';

  @override
  String get vaultDetailOpenUrlFailed => 'No se ha podido abrir este enlace';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      'Este código QR no es compatible. Escanea un código TOTP de autenticación de dos factores.';

  @override
  String get catNameRequired => 'Introduce un nombre de categoría';

  @override
  String get catNameDuplicate => 'Ya existe una categoría con este nombre';

  @override
  String catDeleteFailed(String error) {
    return 'No se ha podido eliminar: $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ La última copia de seguridad ha fallado ($targets), así que es posible que los cambios recientes no estén guardados en ninguna copia. Revisa el permiso de la carpeta de copias o la conexión con la nube y toca “Hacer copia ahora” para reintentarlo.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'No se incluyen las tarjetas, las identidades ni los elementos de la papelera, porque el formato CSV de Bitwarden no los admite.';

  @override
  String get settingsBackupDirInsideApp =>
      'No puedes usar la propia carpeta de la app: las copias que haya allí se eliminan al desinstalar la app. Elige iCloud Drive u otra carpeta de En mi iPhone.';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return 'El bloqueo automático ha interrumpido la importación (filas importadas: $imported de $total). Vuelve a importar el mismo archivo para terminar; los elementos ya importados se omitirán.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      'El bloqueo automático ha interrumpido la restauración y no se ha completado. Vuelve a importar.';

  @override
  String get vaultEditAddCustomField => 'Añadir campo personalizado';

  @override
  String get vaultEditCustomFieldNameHint => 'Nombre del campo';

  @override
  String get vaultEditCustomFieldValueHint => 'Valor';

  @override
  String get vaultEditCustomFieldHide => 'Ocultar en los detalles';

  @override
  String get vaultEditExpMonthInvalid =>
      'El mes de caducidad debe estar entre 1 y 12';

  @override
  String get vaultEditExpYearInvalid =>
      'El año de caducidad debe tener 2 o 4 cifras';

  @override
  String get vaultEditKeyboardNext => 'Siguiente';

  @override
  String get vaultEditKeyboardDone => 'OK';

  @override
  String get settingsRebindBiometricsDone =>
      'Se ha vuelto a configurar el desbloqueo biométrico';

  @override
  String get bioPromptTitle => 'Verifica tu identidad';

  @override
  String get bioPromptHint => 'Verifica tus datos biométricos';

  @override
  String get bioNotRecognized => 'No se ha reconocido. Inténtalo de nuevo.';

  @override
  String get bioSuccess => 'Verificado';

  @override
  String get bioRequiredTitle => 'Se requiere biometría';

  @override
  String get bioScreenLockRequiredTitle => 'Se requiere bloqueo de pantalla';

  @override
  String get bioScreenLockSetupDescription =>
      'Primero configura un bloqueo de pantalla en los ajustes del sistema.';

  @override
  String get bioGoToSettings => 'Ir a ajustes';

  @override
  String get bioGoToSettingsDescription =>
      'No hay datos biométricos registrados en este dispositivo. Añádelos en los ajustes del sistema.';

  @override
  String get bioLockedOut =>
      'La biometría se bloqueó tras demasiados intentos fallidos. Bloquea el dispositivo y desbloquéalo con su código para volver a usarla.';

  @override
  String get commonErrorGeneric =>
      'Se ha producido un error. Inténtalo de nuevo.';

  @override
  String get vaultErrorBackupWrongPassword =>
      'Contraseña de la copia incorrecta';

  @override
  String get vaultErrorBackupNewerVersion =>
      'Esta copia se hizo con una versión más reciente de la app. Actualiza primero la app.';

  @override
  String get lockForgotPasswordLink => '¿Has olvidado la contraseña maestra?';

  @override
  String get lockForgotTitle => 'Has olvidado tu contraseña maestra';

  @override
  String get lockForgotNoRecoveryTitle =>
      'Tu contraseña maestra no se puede recuperar';

  @override
  String get lockForgotNoRecoveryBody =>
      'Solo tú conoces tu contraseña maestra. La app no la guarda ni la sube, y el desarrollador no puede verla ni restablecerla. Sin ella, la caja fuerte de este dispositivo no se puede abrir.';

  @override
  String lockForgotBiometricBody(String item) {
    return 'Si tu cara o tu huella todavía desbloquean Keystow, desbloquéalo primero y elige «$item» en Ajustes. Podrás importar ese archivo en una caja fuerte nueva. No uses una copia de seguridad cifrada: necesita la contraseña maestra que has olvidado.';
  }

  @override
  String get lockForgotRestoreTitle =>
      'Puedes borrar los datos y restaurar una copia de seguridad';

  @override
  String get lockForgotRestoreBody =>
      'Si hiciste una copia de seguridad, borra los datos de este dispositivo (desinstala y vuelve a instalar la app; en Android también puedes borrar los datos de la app en los ajustes del sistema), crea una caja fuerte nueva y luego restaura la copia. Todo lo que haya en este dispositivo sin copia de seguridad se perderá.';

  @override
  String get lockForgotRestoreIosBody =>
      'Si tu copia de seguridad está en la carpeta Keystow de la app Archivos, muévela antes a otro lugar. Al desinstalar la app también se elimina esa carpeta.';

  @override
  String get lockForgotDesktopTitle =>
      'Puedes crear una caja fuerte nueva y restaurar una copia de seguridad';

  @override
  String get lockForgotDesktopBody =>
      'En este ordenador, desinstalar la app no borra tus datos. Si hiciste una copia de seguridad, cierra Keystow por completo, cambia el nombre de la carpeta de abajo y consérvala. No la elimines. Vuelve a abrir Keystow, crea una caja fuerte nueva y luego restaura la copia. Lo que no tenga copia de seguridad seguirá en la carpeta renombrada, por si recuerdas la contraseña maestra.';

  @override
  String get lockForgotDesktopFolder => 'Carpeta de datos';

  @override
  String get lockForgotBackupTitle =>
      'Para restaurar una copia necesitas la contraseña maestra con la que se hizo';

  @override
  String get lockForgotBackupBody =>
      'Una copia de seguridad se cifra con la contraseña maestra que estaba en uso cuando se hizo, y necesitas esa contraseña para restaurarla. Si la copia se hizo con la contraseña que has olvidado, tampoco se podrá restaurar.';

  @override
  String get lockForgotBack => 'Volver a desbloquear';

  @override
  String get lockShowPassword => 'Mostrar contraseña';

  @override
  String get lockHidePassword => 'Ocultar contraseña';

  @override
  String get setupNoRecoveryTitle => 'Recuerda tu contraseña maestra';

  @override
  String get setupNoRecoveryBody =>
      'Tu contraseña maestra no se puede recuperar ni restablecer. Si la olvidas, no podrás abrir ni tu caja fuerte ni las copias de seguridad cifradas con ella. Anótala y guárdala en un lugar seguro.';

  @override
  String get setupWeakTitle => 'Esta contraseña maestra es débil';

  @override
  String get setupWeakBody =>
      'Esta contraseña maestra es fácil de adivinar: cualquiera que consiga tu dispositivo o un archivo de copia de seguridad puede probar contraseñas sin conexión tantas veces como quiera. Usa 12 caracteres o más combinando mayúsculas, minúsculas, números y símbolos, o unas cuantas palabras al azar.';

  @override
  String get setupWeakUseAnyway => 'Usar de todos modos';

  @override
  String get setupWeakChange => 'Cambiarla';

  @override
  String get setupHaveBackup => '¿Tienes una copia? Restáurala';

  @override
  String get appErrorTitle => 'Algo ha fallado aquí';

  @override
  String get appErrorBody =>
      'No se ha podido mostrar esta parte de la pantalla. Vuelve atrás e inténtalo de nuevo; si sigue ocurriendo, reinicia la app.';

  @override
  String get settingsLastBackupLocal => 'Última copia local';

  @override
  String get settingsLastBackupICloud => 'Última copia en iCloud';

  @override
  String get settingsLastBackupGDrive => 'Última copia en Google Drive';

  @override
  String get settingsLastBackupNever => 'Nunca';

  @override
  String get settingsBackupLocalFailed =>
      'Error en la copia local. Revisa los permisos de la carpeta de copias.';

  @override
  String get settingsBackupICloudFailed =>
      'Error en la copia en iCloud. Revisa tu sesión de iCloud y el almacenamiento.';

  @override
  String get settingsBackupGDriveFailed =>
      'Error en la copia en Google Drive. Consulta el motivo en la fila de Google Drive en Ajustes.';

  @override
  String get settingsBackupTargetLocal => 'local';

  @override
  String get settingsBackupTargetSeparator => ', ';

  @override
  String get settingsBackupUpToDate =>
      'No ha cambiado nada desde la última copia. Está al día.';

  @override
  String get settingsBackupInProgress => 'Haciendo copia…';

  @override
  String get settingsGDriveSessionExpired =>
      'Sesión cerrada. Toca para volver a iniciar sesión';

  @override
  String get settingsGDriveChecking => 'Comprobando…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting. $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return 'Copia: $time\nElementos: $count';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' (en la papelera: $n)';
  }

  @override
  String get restoreBackupTimeUnknown => 'fecha desconocida';

  @override
  String get restoreWrongPasswordRetry =>
      'Contraseña incorrecta. Introduce la contraseña maestra que estaba en uso cuando se hizo esta copia.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return 'Elementos no restaurados: $n';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '… y $n más';
  }

  @override
  String get restoreTitle => 'Restaurar copia de seguridad';

  @override
  String get restoreIntro =>
      'Elige una copia para restaurarla. Necesitarás la contraseña maestra que estaba en uso cuando se hizo la copia.';

  @override
  String get restoreNoVaultTitle => 'Primero crea una caja fuerte';

  @override
  String get restoreNoVaultAction => 'Establecer contraseña maestra';

  @override
  String get restoreSectionLocal => 'Carpeta de copias';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => 'No se han encontrado copias';

  @override
  String get restoreEmptyReinstallHint =>
      'Si has reinstalado la app, tus copias anteriores siguen en este teléfono; simplemente Android no deja que la app las muestre. Toca “Elegir otro archivo de copia…” abajo y selecciona el archivo más reciente en Descargas › PasswordVault Backups.';

  @override
  String get restoreLoadFailed => 'No se han podido cargar las copias';

  @override
  String get restoreSignInRequired =>
      'Vuelve a iniciar sesión en Google Drive para ver las copias';

  @override
  String get restoreGoogleSignIn =>
      'Inicia sesión en Google para ver las copias de Drive';

  @override
  String get restoreTapToSignIn => 'Toca para iniciar sesión';

  @override
  String get restoreTapToRetry => 'Toca para reintentarlo';

  @override
  String get restoreICloudEmptyHint =>
      'En un teléfono nuevo o restablecido, iCloud puede tardar un poco en mostrarlas. Toca para volver a comprobarlo';

  @override
  String get restoreICloudSignIn => 'Primero inicia sesión en iCloud';

  @override
  String get restoreICloudSignInHint =>
      'Inicia sesión en iCloud y activa iCloud Drive en los Ajustes de iOS, y vuelve aquí';

  @override
  String get restoreSwitchAccountTitle =>
      '¿Hacer las copias en esta cuenta a partir de ahora?';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email no es la cuenta que usan tus copias automáticas. Si eliges “Solo restaurar”, se cerrará su sesión al salir de esta página. Las copias automáticas siguen en la cuenta anterior y solo continuarán cuando vuelvas a iniciar sesión en ella en los ajustes.';
  }

  @override
  String get restoreSwitchAccountKeep => 'Solo restaurar';

  @override
  String get restoreSwitchAccountUse => 'Hacer copias en esta cuenta';

  @override
  String get restoreThisVault => 'Esta caja fuerte';

  @override
  String get restoreOtherVault => 'Otra caja fuerte';

  @override
  String get restorePickFile => 'Elegir otro archivo de copia…';

  @override
  String get restoreReadFailed => 'No se ha podido leer esta copia';

  @override
  String get settingsRestoreFromBackup => 'Restaurar copia de seguridad';

  @override
  String get settingsTimeoutImmediate => 'Inmediatamente';

  @override
  String get settingsBiometricUnlock => 'Desbloqueo biométrico';

  @override
  String get settingsBiometricEnabled => 'Desbloqueo biométrico activado';

  @override
  String get settingsBiometricDisabled => 'Desbloqueo biométrico desactivado';

  @override
  String get settingsBiometricWeakFace =>
      'El reconocimiento facial de este teléfono tiene un nivel de seguridad bajo y no se puede usar para desbloquear ni para autocompletar. Añade una huella en los ajustes del sistema.';

  @override
  String get settingsAllowScreenshots => 'Permitir capturas de pantalla';

  @override
  String get settingsAllowScreenshotsDetail =>
      'Si está desactivado, la app no aparecerá en capturas de pantalla ni en grabaciones de pantalla';

  @override
  String get settingsAutofill => 'Autorrelleno';

  @override
  String get settingsAutofillOn => 'Activado';

  @override
  String get settingsAutofillOff => 'Desactivado';

  @override
  String get settingsAutofillCopyCode => 'Copiar código de verificación';

  @override
  String get settingsAutofillCopyCodeDetail =>
      'Copia el código actual del inicio de sesión cuando el autorrelleno introduce su contraseña';

  @override
  String get settingsAutofillDialogTitle => 'Autorrellenar contraseñas';

  @override
  String get settingsAutofillStatusOn =>
      'Esta app es tu servicio de autocompletar.';

  @override
  String get settingsAutofillStatusOff =>
      'Esta app aún no es tu servicio de autocompletar. Elígela en los ajustes del sistema.';

  @override
  String get settingsAutofillRequirements =>
      'Antes de que funcione:\n1. Activa aquí, en Ajustes, el desbloqueo biométrico: lo usarás para confirmar antes de que se rellene nada.\n2. Para una app (no un sitio web), añade su dirección al elemento como androidapp://nombre del paquete, por ejemplo, androidapp://com.example.app.\n3. En Chrome, abre Configuración › Servicios de autocompletar y elige “Autocompletar con otro servicio”.\n\nCuando una página marca su campo de código de verificación, Keystow también puede rellenar el código.';

  @override
  String get settingsAutofillStatusOnIos =>
      'Keystow está activado en Autorrelleno y contraseñas.';

  @override
  String get settingsAutofillStatusOffIos =>
      'Aún no está activado. Ve a Ajustes › General › Autorrelleno y contraseñas y activa Keystow.';

  @override
  String get settingsAutofillRequirementsIos =>
      'Cómo usarlo: en un formulario de inicio de sesión de Safari o de otra app, toca la sugerencia que aparece sobre el teclado, o toca Contraseñas y elige Keystow; después desbloquea con Face ID o con tu contraseña maestra.\nAñade la dirección del sitio web a un inicio de sesión para que aparezca como sugerencia en ese sitio.\nEn iOS 18 o posterior, Keystow también puede rellenar códigos de verificación de los inicios de sesión que los tengan.';

  @override
  String get settingsAutofillOpenSettings => 'Abrir ajustes del sistema';

  @override
  String get settingsExportBackupNote =>
      'Esta copia está protegida con tu contraseña maestra actual. Necesitarás esa contraseña para restaurarla, aunque cambies tu contraseña maestra más adelante.';

  @override
  String get settingsExportBackupContinue => 'Exportar';

  @override
  String get settingsBackupInAppFolderTitle =>
      'Tu copia de seguridad está en la carpeta Keystow';

  @override
  String get settingsBackupInAppFolderContent =>
      'Al desinstalar la app también se elimina esta carpeta. Mueve la copia a otro lugar en la app Archivos.';

  @override
  String get settingsBackupInAppFolderOk => 'Aceptar';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      'Contraseña maestra actualizada. Las copias hechas hasta ahora siguen necesitando la contraseña anterior para restaurarse.';

  @override
  String get settingsImportCsv => 'Importar desde otro gestor de contraseñas';

  @override
  String get settingsImportCsvSources =>
      'Exportaciones de Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari y otros';

  @override
  String get settingsImportCsvUnrecognized =>
      'No se reconoce este archivo. Compatibles: Bitwarden (CSV o JSON, incluido JSON protegido con contraseña); 1Password (.1pux o CSV); KeePass / KeePassXC (.kdbx, XML o CSV); Enpass (JSON); Dashlane (el zip exportado o sus archivos CSV); y exportaciones CSV de LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox y Safari.';

  @override
  String get settingsImportEncryptedFile =>
      'Esta exportación de Bitwarden está cifrada con la clave de tu cuenta y solo puede abrirla esa cuenta de Bitwarden. Vuelve a exportar desde Bitwarden como .json o como .json cifrado con contraseña de archivo.';

  @override
  String get settingsImportFilePasswordBitwarden =>
      'Introduce la contraseña del archivo exportado';

  @override
  String get settingsImportFilePasswordKeePass =>
      'Introduce la contraseña maestra de KeePass';

  @override
  String get settingsImportFilePasswordLabel => 'Contraseña del archivo';

  @override
  String get settingsImportFileWrongPassword =>
      'Contraseña incorrecta. Inténtalo de nuevo.';

  @override
  String get settingsImportKeePassWrongPassword =>
      'Contraseña maestra o archivo de clave incorrectos. Inténtalo de nuevo.';

  @override
  String get settingsImportKeyFile => 'Archivo de clave';

  @override
  String get settingsImportKeyFileNone => 'Ninguno (opcional)';

  @override
  String get settingsImportKeyFileChoose => 'Elegir';

  @override
  String get settingsImportKeyFileRemove => 'No usar archivo de clave';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return 'Este archivo usa una versión o un método de cifrado que aún no es compatible ($detail). Expórtalo como XML o CSV desde la app original e importa ese archivo.';
  }

  @override
  String get settingsBackupDirNotWritable =>
      'No se puede escribir en esta carpeta. Elige otra.';

  @override
  String get settingsIosStopLocalBackup =>
      'Dejar de hacer copias en esta carpeta';

  @override
  String get settingsIosStopLocalBackupTitle => '¿Detener la copia local?';

  @override
  String get settingsIosStopLocalBackupContent =>
      'Las copias automáticas dejarán de guardarse en esta carpeta. Los archivos de copia que ya hay allí se conservan.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      'La copia en la nube está desactivada, así que las copias automáticas se detendrán hasta que vuelvas a configurarlas.';

  @override
  String get settingsIosStopLocalBackupConfirm => 'Detener';

  @override
  String get settingsIosLocalBackupStopped =>
      'Ya no se hacen copias en esta carpeta. La copia en la nube continúa';

  @override
  String get settingsLicenses => 'Licencias de código abierto';

  @override
  String get settingsFeedback => 'Comentarios';

  @override
  String get settingsPrivacyPolicy => 'Política de privacidad';

  @override
  String get settingsComingSoon => 'Próximamente';

  @override
  String get settingsOpenLinkFailed => 'No se ha podido abrir el enlace';

  @override
  String get vaultDetailSectionPasswordHistory => 'Historial de contraseñas';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count contraseñas anteriores',
      one: 'Mostrar 1 contraseña anterior',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => 'Ocultar contraseñas anteriores';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return 'Sustituida: $date';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => 'Copiar código de verificación';

  @override
  String get vaultListQuickCopyLabelTotpCode => 'Código de verificación';

  @override
  String get vaultListEmptyRestoreHint => '¿Tienes una copia? Restáurala';

  @override
  String vaultHealthReusedGroup(int count) {
    return '$count elementos comparten esta contraseña';
  }

  @override
  String get vaultTotpPermissionDeniedTitle =>
      'El acceso a la cámara está desactivado';

  @override
  String get vaultTotpPermissionDeniedBody =>
      'Para escanear se necesita la cámara. Permite el acceso a la cámara para esta app en los ajustes del sistema o introduce la clave manualmente.';

  @override
  String get vaultTotpCameraErrorTitle => 'Cámara no disponible';

  @override
  String get vaultTotpCameraErrorBody =>
      'No se ha podido iniciar la cámara. Puedes introducir la clave manualmente.';

  @override
  String get vaultTotpOpenSettings => 'Abrir Ajustes';

  @override
  String get vaultTotpOpenSettingsFailed =>
      'No se han podido abrir los ajustes del sistema. Activa allí el acceso a la cámara para esta app.';

  @override
  String get vaultA11yShow => 'Mostrar';

  @override
  String get vaultA11yHide => 'Ocultar';

  @override
  String get vaultA11yOpenUrl => 'Abrir sitio web';

  @override
  String get vaultA11yFavorite => 'Añadir a favoritos';

  @override
  String get vaultA11yUnfavorite => 'Quitar de favoritos';

  @override
  String get vaultA11ySearch => 'Buscar';

  @override
  String get vaultA11yLock => 'Bloquear caja fuerte';

  @override
  String get vaultA11yBack => 'Atrás';

  @override
  String get vaultA11yGeneratePassword => 'Generar contraseña';

  @override
  String get vaultA11yNewItem => 'Nuevo elemento';

  @override
  String get vaultA11yScanQr => 'Escanear código QR';

  @override
  String get vaultA11yRemove => 'Quitar';

  @override
  String get catA11yReorder => 'Arrastrar para reordenar';

  @override
  String vaultListBackupFailingBanner(int count) {
    return 'La copia de seguridad ha fallado $count veces seguidas. Toca para revisarlo.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Buscar en $count elementos',
      one: 'Buscar en 1 elemento',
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
      other: '$count contraseñas débiles',
      one: '1 contraseña débil',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grupos de contraseñas reutilizadas',
      one: '1 grupo de contraseñas reutilizadas',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => 'Usados recientemente';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return 'Copiar la contraseña de $title';
  }

  @override
  String get vaultA11ySort => 'Ordenar';

  @override
  String get vaultA11yRefresh => 'Actualizar';

  @override
  String get vaultDetailTotpCode => 'Código de verificación';

  @override
  String get settingsSectionVault => 'Caja fuerte';

  @override
  String get settingsSectionBackupSync => 'Copia y sincronización';

  @override
  String get settingsBackupLocalGroup => 'En este dispositivo';

  @override
  String get settingsBackupCloudGroup => 'Nube';

  @override
  String get settingsDataTransfer => 'Importar y exportar';

  @override
  String get genA11yHistory => 'Historial de generación';

  @override
  String get settingsAppearance => 'Aspecto';

  @override
  String get appearanceTitle => 'Aspecto';

  @override
  String get themeModeSystem => 'Según el sistema';

  @override
  String get themeModeLight => 'Claro';

  @override
  String get themeModeDark => 'Oscuro';

  @override
  String syncJoin(String a, String b) {
    return '$a, $b';
  }

  @override
  String get syncNameSeparator => ', ';

  @override
  String syncTimeToday(String time) {
    return 'hoy $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return 'ayer $time';
  }

  @override
  String get syncedJustNow => 'sincronizado ahora mismo';

  @override
  String get syncLinkOffline => 'No está en esta red';

  @override
  String get syncLinkConnecting => 'Conectando';

  @override
  String get syncLinkConnected => 'Conectado';

  @override
  String get syncLinkPeerLocked => 'Bloqueado';

  @override
  String get syncLinkPeerTooOld => 'Necesita actualizar Keystow';

  @override
  String get syncLinkSelfTooOld => 'Actualiza Keystow en este dispositivo';

  @override
  String get syncLinkSyncing => 'Sincronizando';

  @override
  String syncHintPeerLocked(String name) {
    return '$name está bloqueado. La sincronización continuará cuando se desbloquee.';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return '$name: actualiza Keystow a la última versión en ese dispositivo.';
  }

  @override
  String get syncHintSelfTooOld =>
      'Actualiza Keystow a la última versión en este dispositivo.';

  @override
  String syncHintOffline(String name) {
    return 'No se encuentra $name. Ambos dispositivos deben estar en la misma red Wi-Fi.';
  }

  @override
  String get syncUnnamedDevice => 'El otro dispositivo';

  @override
  String get syncErrBadCodeTitle => 'No es un código de enlace';

  @override
  String get syncErrBadCodeBody =>
      'Escanea el código QR que muestra Keystow en el otro dispositivo.';

  @override
  String get syncErrExpiredTitle => 'El código QR ha caducado';

  @override
  String get syncErrExpiredBody =>
      'Los códigos QR valen 2 minutos y solo se pueden usar una vez. Genera uno nuevo en el otro dispositivo y escanéalo.';

  @override
  String syncErrUnreachableTitle(String name) {
    return '$name no responde';
  }

  @override
  String get syncErrUnreachableBody =>
      'Ambos dispositivos deben estar en la misma red Wi-Fi. Las redes de invitados suelen aislar los dispositivos; prueba con otra red.';

  @override
  String get syncErrRejectedTitle => 'Enlace cancelado';

  @override
  String syncErrRejectedBody(String name) {
    return '$name no ha confirmado o ha fallado la verificación de identidad. No se ha transmitido ningún dato.';
  }

  @override
  String get syncErrNotMergedTitle => 'No se ha combinado';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name ha cancelado o se ha perdido la conexión. Los datos transmitidos para la vista previa no se han guardado y ninguna de las dos cajas fuertes ha cambiado.';
  }

  @override
  String get syncErrPeerTooOldTitle =>
      'Keystow no está actualizado en el otro dispositivo';

  @override
  String get syncErrSelfTooOldTitle =>
      'Keystow no está actualizado en este dispositivo';

  @override
  String get syncErrNoPermissionTitle => 'Sin acceso a la red local';

  @override
  String get syncErrNoPermissionBody =>
      'Keystow lo necesita para encontrar tus otros dispositivos en la misma red Wi-Fi. Actívalo en los ajustes del sistema.';

  @override
  String get syncErrFailedTitle => 'No se ha completado el enlace';

  @override
  String get syncErrFailedBody =>
      'Se ha producido un error. Tu caja fuerte no ha cambiado. Inténtalo de nuevo.';

  @override
  String get syncSendTooLong => 'Texto demasiado largo, el máximo es 100 KB';

  @override
  String get syncSendEmpty => 'No hay texto en el portapapeles';

  @override
  String get syncSendOffline =>
      'No se ha enviado, el otro dispositivo no tiene conexión';

  @override
  String get syncTitle => 'Dispositivos y sincronización';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncNowFailed => 'No se ha podido sincronizar. Inténtalo de nuevo';

  @override
  String get syncNowDone => 'Sincronizado';

  @override
  String get syncOtherDevices => 'Otros dispositivos';

  @override
  String get syncPairedDevices => 'Dispositivos enlazados';

  @override
  String get syncClipboard => 'Portapapeles';

  @override
  String syncClipboardOnWith(String names) {
    return 'Activado, con $names';
  }

  @override
  String get syncClipboardOnNone => 'Activado, ningún dispositivo seleccionado';

  @override
  String get syncClipboardOff => 'Desactivado';

  @override
  String get syncHowTitle => 'Cómo funciona';

  @override
  String get syncHowBody =>
      'Conecta ambos dispositivos a la misma red Wi-Fi y abre y desbloquea Keystow en los dos. Se sincronizarán automáticamente. Los datos se cifran y se envían directamente, nunca a través de un servidor.';

  @override
  String get syncScanToPair => 'Escanear para enlazar';

  @override
  String get syncShowMyCode => 'Mostrar el código QR de este teléfono';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n elementos se han modificado en ambos dispositivos',
      one: '1 elemento se ha modificado en ambos dispositivos',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => 'Sincronizar con el ordenador';

  @override
  String get syncEmptyBody =>
      'La caja fuerte y el portapapeles se sincronizan directamente en la misma red Wi-Fi. Los datos se cifran y nunca pasan por un servidor.';

  @override
  String get syncEmptyStep1 => 'Instala Keystow en el ordenador';

  @override
  String get syncEmptyStep1Body =>
      'El ordenador y el teléfono deben estar en la misma red Wi-Fi';

  @override
  String get syncEmptyStep2Body => 'Aparecerá un código QR en el ordenador';

  @override
  String get syncEmptyStep3 => 'Escanéalo con este teléfono';

  @override
  String get syncEmptyStep3Body => 'También puedes enlazar así otro teléfono';

  @override
  String get syncUndoTitle => 'Deshacer la primera combinación';

  @override
  String get syncUndoConfirm => 'Deshacer combinación';

  @override
  String get syncUndoDone =>
      'Combinación deshecha. Tu caja fuerte está como antes de combinar';

  @override
  String get syncPausedTitle => 'La sincronización está en pausa';

  @override
  String get syncPausedBody =>
      'Acabas de restaurar tu caja fuerte desde una copia de seguridad. Elige si tus otros dispositivos también deben cambiar.';

  @override
  String get syncPausedPush => 'Actualizar también los otros dispositivos';

  @override
  String get syncPausedPushConfirm => 'Actualizar';

  @override
  String get syncPausedOnlyHere => 'Restaurar solo este dispositivo';

  @override
  String get syncPausedOnlyHereBody =>
      'Se desenlazarán todos los dispositivos y los demás quedarán como están. Para volver a sincronizar, tendrás que enlazarlos de nuevo.';

  @override
  String get syncPausedOnlyHereConfirm => 'Desenlazar';

  @override
  String get syncProblemUnavailable =>
      'Ahora no se puede sincronizar. Cierra Keystow y vuelve a abrirlo. Si sigue sin funcionar, reinicia el dispositivo.';

  @override
  String get syncOpenSettings => 'Abrir Ajustes';

  @override
  String get syncOpenSettingsFailed =>
      'No se han podido abrir los ajustes del sistema. Ábrelos tú y busca Keystow';

  @override
  String get syncDeviceTitle => 'Dispositivo';

  @override
  String get syncConnect => 'Conectar';

  @override
  String get syncRename => 'Nombre';

  @override
  String get syncRenameTitle => 'Cambiar nombre';

  @override
  String get syncRenameNote =>
      'Solo cambia el nombre que ves en este dispositivo.';

  @override
  String get syncVaultSwitch => 'Sincronizar caja fuerte';

  @override
  String get syncVaultSwitchBody => 'Elementos, categorías, iconos y papelera';

  @override
  String get syncClipboardSwitch => 'Sincronizar portapapeles';

  @override
  String get syncClipboardSwitchBody =>
      'Envía y recibe texto mientras Keystow está abierto';

  @override
  String get syncLastSync => 'Última sincronización';

  @override
  String get syncLastSyncNever => 'Aún sin sincronizar';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return 'Cambios recibidos: $received, enviados: $sent';
  }

  @override
  String get syncPairedAt => 'Enlazado';

  @override
  String syncPairedOn(String date) {
    return 'Enlazado el $date';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name (enlazado el $date)';
  }

  @override
  String get syncPairedAtBody =>
      'Conexión cifrada; la identidad del dispositivo se comprueba cada vez';

  @override
  String get syncRemoveNote =>
      'Al quitarlo, dejará de sincronizarse. Los datos que ya están en ese dispositivo no se eliminan.';

  @override
  String get syncRemove => 'Quitar dispositivo';

  @override
  String syncRemoveTitle(String name) {
    return '¿Quitar $name?';
  }

  @override
  String get syncRemoveConfirm => 'Quitar';

  @override
  String get syncTroubleLink => '¿No se conecta?';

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
      'Apunta al código QR que muestra Keystow en el otro dispositivo';

  @override
  String get syncScanCameraDenied =>
      'Para escanear se necesita la cámara. Permite que Keystow la use en los ajustes del sistema.';

  @override
  String get syncScanCameraError =>
      'No se ha podido iniciar la cámara. También puedes mostrar un código QR en este teléfono y escanearlo con el otro.';

  @override
  String get syncTorch => 'Linterna';

  @override
  String get syncPairTitle => 'Enlazar';

  @override
  String get syncPairConnecting => 'Conectando';

  @override
  String syncPairConnectingTo(String name) {
    return 'Conectando con $name';
  }

  @override
  String get syncPairKeepOpen =>
      'No cierres Keystow en ninguno de los dos dispositivos.';

  @override
  String get syncPairTargetComputer => 'Ordenador que se va a enlazar';

  @override
  String get syncPairTargetPhone => 'Teléfono que se va a enlazar';

  @override
  String get syncPairAfter => 'Después de enlazar';

  @override
  String get syncPairMergeTitle =>
      'Las cajas fuertes de ambos dispositivos se combinarán';

  @override
  String get syncPairMergeBody =>
      'Después, los cambios se sincronizan con todos los dispositivos enlazados';

  @override
  String get syncPairMasterTitle => 'Cada uno conserva su contraseña maestra';

  @override
  String get syncPairMasterBody =>
      'Cambiarla en un dispositivo no afecta al otro';

  @override
  String get syncPairSecureTitle => 'Transmisión siempre cifrada';

  @override
  String get syncPairSecureBody =>
      'Nadie más en la misma red Wi-Fi puede ver el contenido';

  @override
  String get syncPairSameCode =>
      'El otro dispositivo debe mostrar el mismo número';

  @override
  String get syncPairConfirmFace => 'Confirmar con Face ID';

  @override
  String get syncPairConfirmTouch => 'Confirmar con Touch ID';

  @override
  String get syncPairConfirmBiometric => 'Verificar identidad y enlazar';

  @override
  String get syncPairConfirmPassword => 'Confirmar con contraseña maestra';

  @override
  String syncPairReason(String name) {
    return 'Verifica tu identidad para sincronizar tu caja fuerte con $name';
  }

  @override
  String get syncPairNotVerified =>
      'Identidad no verificada; no se ha enlazado nada';

  @override
  String get syncPairCodeTitle => '¿Coinciden los números?';

  @override
  String syncPairCodeBody(String name) {
    return '$name también muestra 6 cifras. Continúa solo si coinciden.';
  }

  @override
  String get syncPairCodeSame => 'Coinciden, confirmar';

  @override
  String get syncPairCodeDifferent => 'No coinciden';

  @override
  String syncPairWaiting(String name) {
    return 'Esperando a $name';
  }

  @override
  String get syncPairWaitingBody => 'Confirma en el otro dispositivo.';

  @override
  String get syncMerging => 'Combinando';

  @override
  String syncMergingBody(String name) {
    return 'Se está combinando tu caja fuerte con la de $name. No tardará mucho. No cierres Keystow.';
  }

  @override
  String syncDoneTitle(String name) {
    return 'Enlazado con $name';
  }

  @override
  String get syncDoneBody =>
      'A partir de ahora se sincronizarán automáticamente cuando ambos estén en la misma red Wi-Fi con Keystow abierto. Durante 7 días puedes deshacer esta combinación en “Dispositivos y sincronización”.';

  @override
  String get syncPairRescan => 'Volver a escanear';

  @override
  String get syncPairNewCode => 'Nuevo código QR';

  @override
  String get syncShowCodeTitle => 'Escanea con el otro teléfono';

  @override
  String get syncShowCodeBody =>
      'En el otro teléfono, abre Keystow, ve a “Dispositivos y sincronización” y toca “Escanear para enlazar”.';

  @override
  String syncShowCodeLeft(String time) {
    return 'Caduca en $time, válido para un solo uso';
  }

  @override
  String get syncShowCodeA11y => 'Código QR de enlace';

  @override
  String get syncMergeTitle => 'Combinar cajas fuertes';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return 'Elementos: $local en el teléfono y $remote en $name. Después de combinar, habrá $total en ambos.';
  }

  @override
  String get syncMergeGainPhone => 'Nuevos en el teléfono';

  @override
  String get syncMergeGainComputer => 'Nuevos en el ordenador';

  @override
  String get syncMergeGainPeer => 'Nuevos en el otro dispositivo';

  @override
  String get syncMergeSame => 'Iguales, se combinan';

  @override
  String get syncMergeSimilar => 'Posibles duplicados';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n, se conservan todos';
  }

  @override
  String get syncMergeRemoved => 'Eliminados en un dispositivo';

  @override
  String get syncMergeRemovedBody =>
      'Los elementos que elimines irán a la papelera de ambos dispositivos. Puedes restaurarlos durante 30 días.';

  @override
  String get syncMergeRemovedPhone => 'Eliminado en este teléfono';

  @override
  String get syncMergeRemovedComputer => 'Eliminado en este ordenador';

  @override
  String syncMergeRemovedPeer(String name) {
    return 'Eliminado en $name';
  }

  @override
  String get syncMergeKeep => 'Conservar';

  @override
  String get syncMergeDiffPassword => 'contraseña distinta';

  @override
  String get syncMergeDiffWebsite => 'sitio web distinto';

  @override
  String get syncMergeDiffUsername => 'nombre de usuario distinto';

  @override
  String get syncMergeSnapshot =>
      'Antes de combinar, cada dispositivo guarda una instantánea. Puedes deshacer la combinación durante 7 días.';

  @override
  String get syncMergeStart => 'Combinar';

  @override
  String get syncMergeLater => 'Ahora no';

  @override
  String get syncClipToComputer => 'Enviar al ordenador';

  @override
  String get syncClipToPhone => 'Enviar al teléfono';

  @override
  String get syncClipToDevices => 'Enviar a otros dispositivos';

  @override
  String get syncClipToHint =>
      'Después, pega directamente en el otro dispositivo. Se borra a los 30 segundos';

  @override
  String get syncClipToComputerHint =>
      'Después, pega directamente en el ordenador. Se borra a los 30 segundos';

  @override
  String get syncClipAllDevices => 'Todos los dispositivos en línea';

  @override
  String get syncClipPick => 'Enviar a';

  @override
  String get syncClipPasteSend => 'Pegar y enviar';

  @override
  String get syncClipRecent => 'Recientes';

  @override
  String get syncClipRecentNote => 'Se borra al bloquear';

  @override
  String get syncClipRecentEmpty => 'Aún no hay nada aquí';

  @override
  String get syncClipClear => 'Borrar historial';

  @override
  String get syncClipThisPhone => 'Este teléfono';

  @override
  String get syncClipCopied => 'Copiado';

  @override
  String get syncClipLimit =>
      'Solo se puede enviar y recibir mientras Keystow está abierto. Es una limitación del sistema del teléfono.';

  @override
  String get syncClipSwitch => 'Sincronización del portapapeles';

  @override
  String get syncClipOffTitle => 'Pasa texto entre el ordenador y el teléfono';

  @override
  String get syncClipOffBody =>
      'El texto que copias en el ordenador llega al teléfono cuando Keystow está abierto en él. Tócalo para copiarlo. En el teléfono, toca “Pegar y enviar” y pega directamente en el ordenador.';

  @override
  String get syncClipOffPrivacy =>
      'Se transmite cifrado y solo entre los dispositivos enlazados, nunca a través de un servidor. El contenido que otros gestores de contraseñas marcan como oculto no se envía automáticamente.';

  @override
  String get syncClipChoose => 'Sincronizar con';

  @override
  String get syncClipNoPeer =>
      'Primero enlaza un dispositivo para enviar y recibir texto.';

  @override
  String get syncSendTitle => 'Enviar a otro dispositivo';

  @override
  String get syncSendBody =>
      'Pégalo directamente en el otro dispositivo. Se borra automáticamente a los 30 segundos.';

  @override
  String get syncSendPassword => 'Contraseña';

  @override
  String get syncSendCode => 'Código de verificación';

  @override
  String get syncSendUsername => 'Nombre de usuario';

  @override
  String get syncSend => 'Enviar';

  @override
  String syncSendTo(String name) {
    return 'Enviar a $name';
  }

  @override
  String syncSendDone(String name) {
    return 'Enviado a $name, se borra en 30 segundos';
  }

  @override
  String get syncSendNothing =>
      'Este elemento no tiene contraseña, código de verificación ni nombre de usuario que enviar.';

  @override
  String get syncSendNoPeer => 'Aún no hay dispositivos enlazados.';

  @override
  String get syncClose => 'Cerrar';

  @override
  String get syncTroubleComputer => 'No se puede conectar con el ordenador';

  @override
  String get syncTroublePhone => 'No se puede conectar con el teléfono';

  @override
  String syncTroubleNotFound(String name) {
    return 'No se encuentra $name';
  }

  @override
  String get syncTroubleSteps => 'Comprueba lo siguiente en este orden:';

  @override
  String get syncTroubleWifi => 'Usa la misma red Wi-Fi';

  @override
  String get syncTroubleWifiBody =>
      'Las redes de invitados suelen aislar los dispositivos';

  @override
  String get syncTroubleOpenComputer =>
      'Abre y desbloquea Keystow en el ordenador';

  @override
  String get syncTroubleOpenComputerBody =>
      'No se puede conectar si está en reposo';

  @override
  String get syncTroubleOpenPhone =>
      'Abre y desbloquea Keystow en el otro teléfono';

  @override
  String get syncTroubleOpenPhoneBody => 'Si cambias a otra app, se desconecta';

  @override
  String get syncTroublePermission => 'Permite el acceso a la red local';

  @override
  String get syncTroublePermissionBody =>
      'En los ajustes del sistema, busca Keystow y actívalo';

  @override
  String get syncTroubleRetry => 'Volver a buscar';

  @override
  String get syncTroubleManualComputer =>
      'Introducir la dirección del ordenador';

  @override
  String get syncTroubleManualPhone => 'Introducir la dirección del teléfono';

  @override
  String syncTroubleStillNot(String name) {
    return 'Sigue sin encontrarse $name';
  }

  @override
  String syncTroubleFound(String name) {
    return 'Conectado con $name';
  }

  @override
  String get syncAddressLabel => 'Dirección';

  @override
  String get syncAddressHint => 'Por ejemplo, 192.168.1.8';

  @override
  String get syncAddressBody =>
      'La encontrarás en los ajustes de red del otro dispositivo.';

  @override
  String get syncAddressInvalid =>
      'La dirección no es válida. Usa el formato 192.168.1.8 o 192.168.1.8:51234';

  @override
  String get syncAddressFailed =>
      'No se ha podido conectar con esta dirección. Compruébala e inténtalo de nuevo';

  @override
  String get syncDesktopAdd => 'Añadir';

  @override
  String get syncDesktopIntro =>
      'Sincronización directa en la red local, sin pasar por ningún servidor.';

  @override
  String get syncDesktopThisComputer => 'Este ordenador';

  @override
  String get syncDesktopPaired => 'Enlazado';

  @override
  String get syncDesktopNearby => 'Ordenadores cercanos';

  @override
  String get syncDesktopNotPaired => 'Aún sin enlazar';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Activado, con $n dispositivos',
      one: 'Activado, con 1 dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      'El texto copiado aquí llega al teléfono cuando Keystow está abierto en él';

  @override
  String get syncDesktopClipHintComputer =>
      'Copia en un ordenador y pega directamente en el otro';

  @override
  String get syncDesktopClipNeedsMain =>
      'Solo funcionará cuando actives “Sincronización del portapapeles” a la izquierda';

  @override
  String get syncDesktopSelfNameNote =>
      'Este es el nombre que ven tus otros dispositivos.';

  @override
  String get syncDesktopTroubleComputer =>
      'Abre y desbloquea Keystow en el otro ordenador';

  @override
  String get syncDesktopTroublePhone =>
      'Abre y desbloquea Keystow en el teléfono';

  @override
  String get syncDesktopAddPhone => 'Añadir un teléfono';

  @override
  String get syncDesktopAddPhoneSub => 'Escanea con Keystow en tu teléfono';

  @override
  String get syncDesktopStep1 => 'Abre Keystow en el teléfono';

  @override
  String get syncDesktopStep2 =>
      'Ve a “Ajustes” y elige “Dispositivos y sincronización”';

  @override
  String get syncDesktopStep3 =>
      'Toca “Escanear para enlazar” y apunta al código QR';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'El código QR caduca en $time y solo se puede usar una vez.';
  }

  @override
  String get syncDesktopCodeExpired => 'El código QR ha caducado';

  @override
  String get syncDesktopNewCode => 'Nuevo código';

  @override
  String syncDesktopPairWith(String name) {
    return 'Enlazar con $name';
  }

  @override
  String get syncDesktopPairWithSub =>
      'Continúa solo si ambos ordenadores muestran el mismo número';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return 'Mira la pantalla de $name. Si los números no son iguales, otro dispositivo se está haciendo pasar por él: haz clic en “$different”.';
  }

  @override
  String get syncDesktopSameTouch => 'Coinciden, confirmar con Touch ID';

  @override
  String get syncDesktopSamePassword =>
      'Coinciden, introducir contraseña maestra';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return 'Elementos: $local en este ordenador y $remote en $name. Después de combinar, habrá $total en ambos.';
  }

  @override
  String get syncDesktopMergeGainSelf => 'Nuevos en este ordenador';

  @override
  String get syncDesktopDoneBody =>
      'A partir de ahora se sincronizarán automáticamente cuando ambos estén en la misma red Wi-Fi con Keystow abierto y desbloqueado. Durante 7 días puedes deshacer esta combinación en “Dispositivos”.';

  @override
  String get syncDesktopRetry => 'Reintentar';

  @override
  String get syncDesktopClipSub => 'Copia en un dispositivo y pega en otro';

  @override
  String get syncDesktopClipMainHint =>
      'Automático entre ordenadores; en el teléfono, con Keystow abierto';

  @override
  String get syncDesktopClipSkip => 'Omitir contenido oculto';

  @override
  String get syncDesktopClipSkipHint =>
      'Solo omite el contenido marcado como oculto. Algunos gestores de contraseñas no lo marcan, así que las contraseñas copiadas de ellos sí se envían.';

  @override
  String get syncDesktopClipFooter =>
      'Solo texto. El historial se guarda únicamente en la memoria, con un máximo de 20 entradas.';

  @override
  String get syncDesktopClipBlocked =>
      'El sistema no permite que Keystow lea el portapapeles';

  @override
  String get syncDesktopClipBlockedBody =>
      'En “Ajustes del Sistema › Privacidad y seguridad › Pegar desde otras apps”, cambia Keystow a “Permitir”.';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return 'Aún no lo usa ningún dispositivo. Elige un dispositivo enlazado y activa “$toggle”.';
  }

  @override
  String get syncDesktopOpenSettings => 'Abrir Ajustes del Sistema';

  @override
  String get syncDesktopConflictTitle => 'Modificados en ambos';

  @override
  String get syncDesktopConflictSub => 'Modificado en ambos dispositivos';

  @override
  String get syncDesktopConflictSubLong =>
      'Este elemento se modificó en ambos dispositivos mientras estaban desconectados';

  @override
  String get syncDesktopConflictIntro =>
      'De momento se usa la versión más reciente. Solo se muestran las diferencias:';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time, en uso';
  }

  @override
  String get syncDesktopConflictKeep => 'Seguir con esta';

  @override
  String get syncDesktopConflictUse => 'Usar esta';

  @override
  String get syncDesktopConflictBoth => 'Conservar ambas';

  @override
  String get syncDesktopConflictNotePassword =>
      'La contraseña que no elijas se guarda en el historial de contraseñas, no se pierde.';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return 'La versión que no elijas no se conservará. Si quieres las dos, elige “$both”.';
  }

  @override
  String get syncDesktopConflictEmpty => 'Vacío';

  @override
  String get syncDesktopConflictDone => 'Todo resuelto';

  @override
  String get syncDesktopConflictDoneBody =>
      'No hay elementos modificados en ambos dispositivos.';

  @override
  String get syncDesktopConflictOtherField => 'Otro contenido';

  @override
  String get shellMenuAbout => 'Acerca de Keystow';

  @override
  String get shellMenuSettings => 'Ajustes…';

  @override
  String get shellMenuServices => 'Servicios';

  @override
  String get shellMenuHide => 'Ocultar Keystow';

  @override
  String get shellMenuHideOthers => 'Ocultar otras apps';

  @override
  String get shellMenuShowAll => 'Mostrar todo';

  @override
  String get shellMenuQuit => 'Salir de Keystow';

  @override
  String get shellMenuFile => 'Archivo';

  @override
  String get shellMenuLock => 'Bloquear caja fuerte';

  @override
  String get shellMenuCloseWindow => 'Cerrar ventana';

  @override
  String get shellMenuEdit => 'Edición';

  @override
  String get shellMenuUndo => 'Deshacer';

  @override
  String get shellMenuRedo => 'Rehacer';

  @override
  String get shellMenuCut => 'Cortar';

  @override
  String get shellMenuCopy => 'Copiar';

  @override
  String get shellMenuPaste => 'Pegar';

  @override
  String get shellMenuSelectAll => 'Seleccionar todo';

  @override
  String get shellMenuFind => 'Buscar';

  @override
  String get shellMenuView => 'Visualización';

  @override
  String get shellMenuFullScreen => 'Pantalla completa';

  @override
  String get shellMenuWindow => 'Ventana';

  @override
  String get shellMenuMinimize => 'Minimizar';

  @override
  String get shellMenuZoom => 'Zoom';

  @override
  String get shellMenuBringAllToFront => 'Traer todo al frente';

  @override
  String get shellOpenMain => 'Abrir ventana principal';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys para abrir';
  }

  @override
  String get shellOpenItem => 'Abrir';

  @override
  String get shellLocked => 'La caja fuerte está bloqueada';

  @override
  String get shellUnlockTouchId => 'Desbloquear con Touch ID';

  @override
  String get shellPasswordOr => 'O introduce la contraseña maestra';

  @override
  String get shellSetup =>
      'Aún no hay ninguna caja fuerte. Crea una en la ventana principal.';

  @override
  String get shellEmpty => 'Aún no hay elementos';

  @override
  String shellCopied(String label) {
    return 'Copiado: $label. Se borra en 30 segundos.';
  }

  @override
  String shellMissing(String label) {
    return 'Este elemento no tiene: $label';
  }

  @override
  String shellSynced(String name) {
    return '$name sincronizado';
  }

  @override
  String get desktopSyncOk => 'Al día';

  @override
  String get desktopSyncBusy => 'Sincronizando';

  @override
  String get desktopSyncAttention => 'Por revisar';

  @override
  String get desktopSyncOffline => 'Sin conexión';

  @override
  String get desktopSendButton => 'Enviar a dispositivo';

  @override
  String get desktopTotpFromImage => 'Leer imagen';

  @override
  String get desktopTotpNoCode =>
      'No se ha encontrado ningún código QR de verificación en esta imagen';

  @override
  String get desktopClipboardA11y => 'Portapapeles';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return 'Portapapeles, conectado con $name';
  }

  @override
  String get syncDesktopConflictKeepShort => 'Mantener';

  @override
  String get syncDesktopConflictIconDiff => 'Distinto al de la otra versión';

  @override
  String syncUndoUntil(String date) {
    return 'Disponible hasta el $date';
  }

  @override
  String get desktopEntryHint =>
      '¿Ya lo usas en el teléfono? Sincroniza directamente desde él.';

  @override
  String get desktopEntryFromDevice => 'Sincronizar desde otro dispositivo';

  @override
  String get desktopEntryNew => 'Crear una caja fuerte';

  @override
  String get desktopSetupForSync =>
      'Primero define una contraseña maestra para este ordenador. Puede ser distinta de la del teléfono.';

  @override
  String get desktopUnlockTouchId => 'Desbloquear con Touch ID';

  @override
  String get desktopOrMasterPassword => 'O introduce la contraseña maestra';

  @override
  String get desktopLockSyncNote =>
      'La sincronización de la caja fuerte se pausa durante el bloqueo y se pone al día al desbloquear.';

  @override
  String get desktopGenNewItem => 'Crear elemento';

  @override
  String desktopGenAnother(String key) {
    return 'Generar otra ($key)';
  }

  @override
  String get desktopSectionBackup => 'Copia de seguridad';

  @override
  String get desktopOnlyHere =>
      'Solo afecta a este ordenador, no se sincroniza';

  @override
  String get desktopWindow => 'Ventana';

  @override
  String get desktopOpenAtLogin => 'Abrir al iniciar sesión';

  @override
  String get desktopOpenAtLoginDetail =>
      'Se ejecuta solo en la barra de menús, sin abrir ninguna ventana';

  @override
  String get desktopMenuBar => 'Mostrar en la barra de menús';

  @override
  String get desktopMenuBarDetail =>
      'Si está desactivado, al cerrar la ventana se sale de la app y también se detienen el portapapeles y la sincronización';

  @override
  String get desktopHotkey => 'Atajo de teclado de la ventana rápida';

  @override
  String get desktopHotkeyDetail => 'Funciona en cualquier app';

  @override
  String get desktopHotkeyTaken =>
      'Otra app ya usa este atajo. Elige uno diferente.';

  @override
  String get desktopHotkeyNone => 'Sin definir';

  @override
  String get desktopHotkeyPress =>
      'Pulsa el nuevo atajo. Debe incluir ⌘, ⌥ o ⌃.';

  @override
  String get desktopHotkeyClear => 'Sin atajo';

  @override
  String get desktopCloseAfterCopy =>
      'Cerrar la ventana rápida después de copiar';

  @override
  String get desktopAutoLockDetail =>
      'Se bloquea tras este tiempo sin actividad';

  @override
  String get desktopSleepLock =>
      'Bloquear cuando el ordenador entre en reposo o se bloquee';

  @override
  String get desktopSleepLockDetail =>
      'Siempre activado, no se puede desactivar';

  @override
  String get desktopTouchIdUnlock => 'Desbloqueo con Touch ID';

  @override
  String get desktopChangePwdDetail =>
      'No afecta a la contraseña maestra de los otros dispositivos';

  @override
  String get desktopScreenCaptureDetail =>
      'Si está desactivado, las ventanas de Keystow no aparecen en capturas de pantalla ni en grabaciones de pantalla';

  @override
  String get desktopClipClear => 'Borrar el portapapeles automáticamente';

  @override
  String get desktopClipClearDetail =>
      'Después de copiar una contraseña o un código de verificación';

  @override
  String get desktopBackupNote =>
      'La sincronización no sustituye a una copia de seguridad. Los elementos eliminados también desaparecen de tus otros dispositivos; con una copia puedes recuperarlos.';

  @override
  String get desktopBackupChange => 'Cambiar';

  @override
  String desktopBackedUpAt(String time) {
    return 'Copia: $time';
  }

  @override
  String get desktopCropHint =>
      'Arrastra para mover. Desplázate o pellizca para ampliar o reducir.';

  @override
  String desktopBackedUpAgo(String time) {
    return 'Copia: $time';
  }

  @override
  String get syncDesktopScannedSub => 'Acaba de escanear el código QR';

  @override
  String syncDesktopScannedBody(String name) {
    return 'Continúa solo si “$name” es tu dispositivo. Si no has sido tú quien ha escaneado el código, haz clic en “Cancelar”.';
  }

  @override
  String get syncDesktopPairAfter =>
      'Cuando confirmes, las cajas fuertes de ambos dispositivos se combinarán. Las contraseñas maestras no cambian.';

  @override
  String get syncEmptyStep2 => 'Abre “Dispositivos” y haz clic en “Añadir”';

  @override
  String get syncUndoConfirmBody =>
      'La caja fuerte de este dispositivo volverá a estar como antes de la combinación y se quitarán los elementos procedentes del otro dispositivo. Los elementos que hayas añadido o modificado aquí desde entonces se conservarán.\n\nDespués se desenlazarán todos los dispositivos de este. El otro dispositivo no se verá afectado: tendrás que deshacer la combinación allí por separado.';

  @override
  String get syncPausedPushBody =>
      'El contenido de tus otros dispositivos se sustituirá por el que has restaurado. Si tienen cambios sin sincronizar, se conservarán ambas versiones para que elijas.';

  @override
  String get navDevices => 'Dispositivos';

  @override
  String get shellTotpFromClipboard => 'Leer imagen del portapapeles';

  @override
  String get shellClipboardNoImage =>
      'No hay ninguna imagen en el portapapeles';

  @override
  String get desktopTotpHint => 'Escanear o introducir';

  @override
  String get restoreNoVaultBody =>
      'Para restaurar necesitas una caja fuerte en la que restaurar. Primero establece una contraseña maestra; después elige tu copia.\n\nAl restaurar, introducirás la contraseña maestra que estaba en uso cuando se hizo la copia. La nueva caja fuerte puede usar la misma contraseña maestra u otra nueva.';

  @override
  String settingsImportSuccessInTrash(int n) {
    return ' ($n en la papelera)';
  }

  @override
  String get syncErrKeyringTitle => 'No se puede usar el llavero del sistema';

  @override
  String get syncErrKeyringBody =>
      'Keystow guarda la clave de enlace en el llavero del sistema (GNOME Keyring o KWallet). Desbloquéalo, o instala uno si tu sistema no lo tiene, e inténtalo de nuevo. Tu caja fuerte no ha cambiado.';

  @override
  String get syncTroubleFirewall => 'Permite Keystow en el firewall';

  @override
  String get syncTroubleFirewallBody =>
      'Puede que el firewall de este ordenador esté bloqueando las conexiones';

  @override
  String get vaultErrorAlreadyExists =>
      'Ya hay una caja fuerte en este dispositivo. Introduce su contraseña maestra';

  @override
  String get vaultErrorBiometricsChanged =>
      'Las huellas o los rostros registrados en este dispositivo han cambiado, así que se ha desactivado el desbloqueo biométrico. Desbloquea con tu contraseña maestra y vuelve a activarlo en Ajustes';

  @override
  String get syncDesktopClipWaylandHint =>
      'El texto copiado en este ordenador solo se envía cuando vuelves a Keystow. El texto recibido pasa automáticamente al portapapeles.';

  @override
  String get settingsImportUntitled => 'Sin título';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ No se puede abrir la carpeta de copias, así que los cambios recientes no se están guardando en ninguna copia. Si está en un disco externo, conéctalo. Si no, vuelve a elegir la carpeta de copias.';

  @override
  String syncSendOffHere(String name, String toggle) {
    return 'No se ha enviado. Elige $name en este dispositivo y activa “$toggle”. También debe estar activado en el otro.';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return 'No se ha enviado. “$toggle” está desactivado en $name o su pantalla está bloqueada. En Keystow en $name, elige este dispositivo y activa “$toggle”.';
  }

  @override
  String syncSendPeerLocked(String name) {
    return 'No se ha enviado, $name está bloqueado. Desbloquéalo y vuelve a enviar.';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return 'No se ha enviado a: $names. Comprueba que estén en línea y que “$toggle” esté activado.';
  }

  @override
  String get syncMergeDiffOther => 'otros datos distintos';

  @override
  String get syncConflictChanged =>
      'Este elemento acaba de cambiar otra vez. Revisa el contenido nuevo y elige.';
}
