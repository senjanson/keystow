// ignore_for_file: text_direction_code_point_in_literal

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get commonSave => '저장';

  @override
  String get commonCancel => '취소';

  @override
  String get commonConfirm => '확인';

  @override
  String get commonDelete => '삭제';

  @override
  String get commonDone => '완료';

  @override
  String get commonCopy => '복사';

  @override
  String get commonEdit => '편집';

  @override
  String get commonNotNow => '나중에';

  @override
  String snackCopyFailed(String error) {
    return '복사 실패: $error';
  }

  @override
  String get navVault => '보관함';

  @override
  String get navGenerator => '생성기';

  @override
  String get navSettings => '설정';

  @override
  String get localeSystem => '시스템 설정 따르기';

  @override
  String get localeChooseDialogTitle => '언어 선택';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsSectionGeneral => '일반';

  @override
  String get settingsSectionSecurity => '보안';

  @override
  String get settingsSectionData => '데이터';

  @override
  String get settingsSectionAbout => '정보';

  @override
  String get settingsLanguageTitle => '언어';

  @override
  String get authSetupTitle => '마스터 비밀번호 설정';

  @override
  String get authSetupHelp => '이 비밀번호로 보관함 전체의 잠금을 해제해요. 잊어버리면 복구할 수 없어요.';

  @override
  String get authSetupMasterPasswordLabel => '마스터 비밀번호';

  @override
  String get authSetupConfirmPasswordLabel => '비밀번호 확인';

  @override
  String get authSetupPasswordTooShort => '비밀번호는 8자 이상이어야 해요';

  @override
  String get authSetupPasswordRequired => '비밀번호를 입력하세요';

  @override
  String get authSetupPasswordMismatch => '비밀번호가 일치하지 않아요';

  @override
  String get authSetupStrengthLabel => '강도';

  @override
  String get authSetupStrengthUnknown => '입력 안 함';

  @override
  String get authSetupStrengthWeak => '약함';

  @override
  String get authSetupStrengthFair => '보통';

  @override
  String get authSetupStrengthStrong => '강함';

  @override
  String get authSetupStrengthVeryStrong => '매우 강함';

  @override
  String get authSetupBiometricUnlock => '생체 인증 잠금 해제';

  @override
  String get authSetupBiometricReason => '생체 인증 잠금 해제를 켜려면 본인 확인을 해 주세요';

  @override
  String get authSetupBiometricSkipped => '생체 인증이 취소되어 생체 인증 잠금 해제가 켜지지 않았어요.';

  @override
  String get authSetupCreateButton => '보관함 만들기';

  @override
  String get authLockSubtitle => '마스터 비밀번호 입력';

  @override
  String get authLockPasswordHint => '마스터 비밀번호';

  @override
  String get authLockWrongPassword => '비밀번호가 틀렸어요. 다시 시도하세요';

  @override
  String authLockWrongPasswordCount(int count) {
    return '비밀번호가 틀렸어요($count번 실패)';
  }

  @override
  String authLockThrottled(String wait) {
    return '잘못 입력한 횟수가 너무 많아요. $wait 후에 다시 시도하세요';
  }

  @override
  String authLockWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count초',
    );
    return '$_temp0';
  }

  @override
  String authLockWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분',
    );
    return '$_temp0';
  }

  @override
  String get authLockUnlockButton => '잠금 해제';

  @override
  String get authLockFaceId => 'Face ID';

  @override
  String get authLockTouchId => 'Touch ID';

  @override
  String get vaultListTitle => '보관함';

  @override
  String vaultListItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String get vaultListSortGrouped => '그룹';

  @override
  String get vaultListSortAlphabetical => 'A → Z';

  @override
  String get vaultListSortRecentlyUsed => '최근';

  @override
  String get vaultListSortAddedTime => '최신';

  @override
  String get vaultListSortSheetTitle => '정렬';

  @override
  String get vaultListSortLabelGrouped => '그룹별';

  @override
  String get vaultListSortLabelAlphabetical => '알파벳순';

  @override
  String get vaultListSortLabelRecentlyUsed => '최근 사용순';

  @override
  String get vaultListSortLabelNewest => '최근 추가순';

  @override
  String get vaultListFilterAll => '전체';

  @override
  String get vaultListOverflowCategories => '카테고리';

  @override
  String get vaultListOverflowTrash => '휴지통';

  @override
  String get vaultListSearchHint => '제목, 아이디, URL 검색';

  @override
  String get vaultListSearchEmpty => '입력하면 검색을 시작해요';

  @override
  String get vaultListSearchNoResult => '일치하는 항목이 없어요';

  @override
  String vaultListSearchError(String error) {
    return '검색 실패: $error';
  }

  @override
  String get vaultListSectionFavorites => '즐겨찾기';

  @override
  String get vaultListSectionOther => '기타';

  @override
  String vaultListErrorLoading(String error) {
    return '오류: $error';
  }

  @override
  String get vaultListTrashDialogTitle => '휴지통으로 이동';

  @override
  String vaultListTrashDialogContent(String title) {
    return '‘$title’ 항목이 휴지통으로 이동돼요. 휴지통에서 복구하거나 영구 삭제할 수 있어요.';
  }

  @override
  String get vaultListTrashConfirm => '휴지통으로 이동';

  @override
  String vaultListQuickCopyCopied(String label) {
    return '$label 복사됨(30초 후 자동 삭제)';
  }

  @override
  String vaultListQuickCopyLoadError(String error) {
    return '불러오기 실패: $error';
  }

  @override
  String get vaultListQuickCopyNoData => '데이터를 불러올 수 없어요';

  @override
  String get vaultListQuickCopyNoFields => '이 유형의 항목에는 빠르게 복사할 필드가 없어요';

  @override
  String get vaultListQuickCopyCopyUsername => '사용자 이름 복사';

  @override
  String get vaultListQuickCopyCopyPassword => '비밀번호 복사';

  @override
  String get vaultListQuickCopyCopyTotpSecret => 'TOTP 키 복사';

  @override
  String get vaultListQuickCopyCopyCardNumber => '카드 번호 복사';

  @override
  String get vaultListQuickCopyCopyCvv => 'CVV 복사';

  @override
  String get vaultListQuickCopyLabelUsername => '사용자 이름';

  @override
  String get vaultListQuickCopyLabelPassword => '비밀번호';

  @override
  String get vaultListQuickCopyLabelTotpSecret => 'TOTP 키';

  @override
  String get vaultListQuickCopyLabelCardNumber => '카드 번호';

  @override
  String get vaultListQuickCopyLabelCvv => 'CVV';

  @override
  String get vaultListEmptyTitle => '아직 항목이 없어요';

  @override
  String get vaultListEmptySubtitle => '+를 탭해 첫 항목을 추가하세요';

  @override
  String get vaultListDbIntegrityTitle => '데이터베이스 무결성 검사 실패';

  @override
  String get vaultListDbIntegrityContent =>
      '데이터베이스가 손상되었을 수 있어요.\n\n지금 바로 백업에서 복원하거나 개발자에게 도움을 요청하는 것이 좋아요.';

  @override
  String get vaultListDbIntegrityIgnore => '무시';

  @override
  String get vaultListDbIntegrityRestore => '백업 복원';

  @override
  String get vaultListIosBackupTitle => '자동 백업 설정';

  @override
  String get vaultListIosBackupContent =>
      '앱이 비정상 종료되거나 삭제되었을 때 데이터를 잃지 않도록 지금 자동 백업을 켜는 것을 강력히 권장해요. ‘파일’ 앱에서 폴더를 선택하면(iCloud Drive 또는 다른 클라우드 서비스의 폴더를 권장해요) 암호화된 백업이 그곳에 자동으로 저장돼요.\n\n나중에 설정에서 변경할 수 있어요.';

  @override
  String get vaultListIosBackupLater => '나중에';

  @override
  String get vaultListIosBackupIcloud => 'iCloud 켜기';

  @override
  String get vaultListIosBackupChooseDir => '폴더 선택';

  @override
  String get vaultListIosIcloudUnavailable =>
      '이 기기에서는 iCloud를 사용할 수 없어요. 대신 외부 폴더를 선택하세요.';

  @override
  String get vaultListIosIcloudSignIn =>
      'iCloud를 사용할 수 없어요. iCloud에 로그인되어 있고 iCloud Drive가 켜져 있는지 확인하세요. 그래도 안 되면 이 빌드에는 iCloud 접근 권한이 없는 것이니 대신 폴더를 선택하세요.';

  @override
  String get vaultListIosIcloudEnabled => 'iCloud Drive 백업을 켰어요';

  @override
  String get vaultListIosNoDirSelected =>
      '폴더를 선택하지 않았어요. 다음에 실행할 때 다시 알려 드릴게요.';

  @override
  String vaultListIosDirEnabled(String dir) {
    return '자동 백업을 켰어요: $dir';
  }

  @override
  String get vaultEditNavCancel => '취소';

  @override
  String get vaultEditNavSave => '저장';

  @override
  String get vaultEditNavTitleNew => '새 항목';

  @override
  String get vaultEditNavTitleEdit => '편집';

  @override
  String get vaultEditDiscardTitle => '변경 사항을 버릴까요?';

  @override
  String get vaultEditDiscardContent => '저장하지 않은 변경 사항이 있어요.\n버리면 되돌릴 수 없어요.';

  @override
  String get vaultEditDiscardKeepEditing => '계속 편집';

  @override
  String get vaultEditDiscardConfirm => '버리기';

  @override
  String get vaultDraftLossTitle => '저장하지 않은 내용이 있어요';

  @override
  String get vaultDraftLossContent =>
      '잠기기 전에 편집하던 항목이 아직 저장되지 않았어요.\n잠금을 해제하면 이어서 편집할 수 있고, 지금 종료하면 되돌릴 수 없어요.';

  @override
  String get vaultDraftLossStay => '종료하지 않기';

  @override
  String get vaultDraftLossQuit => '그래도 종료';

  @override
  String get vaultEditLeftoverTitle => '저장되지 않는 내용이 있어요';

  @override
  String get vaultEditLeftoverBody => '유형을 변경해서 다음 내용은 넣을 곳이 없어 저장되지 않아요:';

  @override
  String get vaultEditLeftoverSave => '그래도 저장';

  @override
  String vaultEditSaveFailed(String error) {
    return '저장 실패: $error';
  }

  @override
  String get vaultEditFieldTitle => '제목';

  @override
  String get vaultEditFieldTitleHint => '예: GitHub';

  @override
  String get vaultEditFieldTitleRequired => '제목을 입력하세요';

  @override
  String get vaultEditTypeLogin => '로그인';

  @override
  String get vaultEditTypeCard => '카드';

  @override
  String get vaultEditTypeIdentity => '신원';

  @override
  String get vaultEditTypeNote => '메모';

  @override
  String get vaultEditSectionCredentials => '로그인 정보';

  @override
  String get vaultEditSectionNotes => '메모';

  @override
  String get vaultEditSectionCard => '카드';

  @override
  String get vaultEditSectionIdentity => '신원';

  @override
  String get vaultEditSectionAddress => '주소';

  @override
  String get vaultEditSectionNoteContent => '메모';

  @override
  String get vaultEditSectionOrganise => '정리';

  @override
  String get vaultEditFieldUsername => '사용자 이름';

  @override
  String get vaultEditFieldPassword => '비밀번호';

  @override
  String get vaultEditFieldTotp => 'TOTP';

  @override
  String get vaultEditFieldNote => '메모';

  @override
  String get vaultEditFieldCardholder => '카드 소유자';

  @override
  String get vaultEditFieldCardNumber => '카드 번호';

  @override
  String get vaultEditFieldCardBrand => '브랜드';

  @override
  String get vaultEditFieldExpMonth => '만료 월';

  @override
  String get vaultEditFieldExpYear => '만료 연도';

  @override
  String get vaultEditFieldCvv => 'CVV';

  @override
  String get vaultEditFieldFirstName => '이름';

  @override
  String get vaultEditFieldLastName => '성';

  @override
  String get vaultEditFieldEmail => '이메일';

  @override
  String get vaultEditFieldPhone => '전화번호';

  @override
  String get vaultEditFieldAddress => '주소';

  @override
  String get vaultEditHintOptional => '선택 사항';

  @override
  String get vaultEditHintCardholderName => '카드에 표시된 이름';

  @override
  String get vaultEditHintCardNumber => '0000 0000 0000 0000';

  @override
  String get vaultEditHintCardBrand => 'Visa / Mastercard…';

  @override
  String get vaultEditHintExpMonth => 'MM';

  @override
  String get vaultEditHintExpYear => 'YYYY';

  @override
  String get vaultEditHintCvv => '•••';

  @override
  String get vaultEditHintSecureNote => '암호화할 메모를 입력하세요…';

  @override
  String get vaultEditNoteRequired => '내용을 입력하세요';

  @override
  String get vaultEditPasswordHintAutoGenerate => '버튼을 탭해 생성';

  @override
  String get vaultEditTotpHint => 'QR 코드를 스캔하거나 직접 입력';

  @override
  String get vaultEditNotesHint => '메모 추가…';

  @override
  String get vaultEditAddUrl => 'URL 추가';

  @override
  String get vaultEditFieldCategory => '카테고리';

  @override
  String get vaultEditFieldFavorite => '즐겨찾기';

  @override
  String get vaultEditCategoryNone => '없음';

  @override
  String get vaultEditCategoryPickerTitle => '카테고리 선택';

  @override
  String get vaultEditCategoryPickerNone => '없음';

  @override
  String vaultDetailLoadError(String error) {
    return '불러오기 실패: $error';
  }

  @override
  String get vaultDetailNotFound => '항목을 찾을 수 없어요';

  @override
  String get vaultDetailSectionCustom => '사용자 지정';

  @override
  String get vaultDetailSectionHistory => '기록';

  @override
  String get vaultDetailFieldWebsite => '웹 사이트';

  @override
  String get vaultDetailFieldExpiry => '만료일';

  @override
  String get vaultDetailFieldName => '이름';

  @override
  String get vaultDetailFieldContent => '내용';

  @override
  String get vaultDetailTotpInvalidKey => '잘못된 키';

  @override
  String vaultDetailCopiedAutoClear(String label) {
    return '$label 복사됨(30초 후 자동 삭제)';
  }

  @override
  String get vaultDetailHistoryLastUsed => '마지막 사용';

  @override
  String get vaultDetailHistoryModified => '수정일';

  @override
  String get vaultDetailHistoryCreated => '생성일';

  @override
  String get vaultDetailTimeJustNow => '방금';

  @override
  String get vaultDetailMoreTooltip => '더 보기';

  @override
  String get vaultTrashTitle => '휴지통';

  @override
  String get vaultTrashEmpty => '비우기';

  @override
  String get vaultTrashBannerText => '항목은 30일 후 자동으로 삭제돼요.';

  @override
  String get vaultTrashEmptyTitle => '휴지통이 비어 있어요';

  @override
  String vaultTrashDaysLeft(int days) {
    return '$days일 남음';
  }

  @override
  String get vaultTrashMenuRestore => '복구';

  @override
  String get vaultTrashMenuDelete => '영구 삭제';

  @override
  String get vaultTrashMenuTooltip => '작업';

  @override
  String get vaultTrashConfirmEmptyTitle => '휴지통 비우기';

  @override
  String get vaultTrashConfirmEmptyContent => '휴지통의 모든 항목이 영구 삭제되며 복구할 수 없어요.';

  @override
  String get vaultTrashConfirmEmptyAction => '비우기';

  @override
  String get vaultTrashConfirmDeleteTitle => '영구 삭제';

  @override
  String vaultTrashConfirmDeleteContent(String title) {
    return '‘$title’ 항목이 영구 삭제되며 복구할 수 없어요.';
  }

  @override
  String vaultTrashRestoredSnack(String title) {
    return '‘$title’ 항목을 복구했어요';
  }

  @override
  String vaultTrashDeletedSnack(String title) {
    return '‘$title’ 항목을 영구 삭제했어요';
  }

  @override
  String vaultTrashLoadError(String error) {
    return '불러오기 실패: $error';
  }

  @override
  String get vaultHealthTitle => '비밀번호 상태';

  @override
  String vaultHealthScanError(String error) {
    return '검사 실패: $error';
  }

  @override
  String get vaultHealthScanning => '보관함 검사 중…';

  @override
  String get vaultHealthHeadlineAllClear => '문제 없음';

  @override
  String get vaultHealthHeadlineGood => '양호하지만…';

  @override
  String get vaultHealthHeadlineNeedsAttention => '확인 필요';

  @override
  String get vaultHealthScoreOf100 => '100점 만점';

  @override
  String vaultHealthIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목',
    );
    return '$_temp0';
  }

  @override
  String vaultHealthNeedsAttentionDetail(int issues, int total) {
    return '항목 $total개 중 $issues개를 확인해야 해요.';
  }

  @override
  String get vaultHealthStatWeak => '약함';

  @override
  String get vaultHealthStatReused => '재사용';

  @override
  String get vaultHealthKindWeak => '약함';

  @override
  String get vaultHealthKindReused => '재사용';

  @override
  String get vaultHealthKindUnreadable => '읽을 수 없음';

  @override
  String get vaultHealthAllClearTitle => '문제 없음';

  @override
  String get vaultHealthAllClearSubtitle => '약하거나 재사용된 비밀번호가 없어요';

  @override
  String get vaultTotpNavCancel => '취소';

  @override
  String get vaultTotpTitle => 'QR 코드 스캔';

  @override
  String get vaultTotpFrameHint => '코드를 프레임 안에 맞추세요';

  @override
  String get vaultTotpEnterManually => '키 직접 입력';

  @override
  String get vaultIconTitle => '아이콘 선택';

  @override
  String get vaultIconSearchHint => '검색';

  @override
  String get vaultIconTabBrands => '브랜드';

  @override
  String get vaultIconTabUpload => '업로드';

  @override
  String get vaultIconCurrentLabel => '현재 아이콘';

  @override
  String get vaultIconPickFromGallery => '사진 보관함에서 선택';

  @override
  String get vaultIconAutoCrop => '정사각형으로 자동 자르기';

  @override
  String get vaultIconSelectButton => '사진 선택';

  @override
  String vaultIconUploadError(String error) {
    return '이미지 처리 실패: $error';
  }

  @override
  String get vaultIconResetToAuto => '자동으로 재설정';

  @override
  String get vaultIconNoMatch => '일치하는 브랜드가 없어요';

  @override
  String get vaultIconCropTitle => '아이콘 자르기';

  @override
  String get catTitle => '카테고리';

  @override
  String catCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '카테고리 $count개',
    );
    return '$_temp0';
  }

  @override
  String catItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개',
    );
    return '$_temp0';
  }

  @override
  String get catEmptyTitle => '아직 카테고리가 없어요';

  @override
  String get catEmptyAddFirst => '첫 카테고리 추가';

  @override
  String get catDialogTitleNew => '새 카테고리';

  @override
  String get catDialogTitleEdit => '카테고리 편집';

  @override
  String get catFieldNameLabel => '카테고리 이름';

  @override
  String get catFieldNameHint => '예: 업무';

  @override
  String get catSectionIcon => '아이콘';

  @override
  String get catSectionColor => '색상';

  @override
  String get catDeleteTitle => '카테고리 삭제';

  @override
  String catDeleteContent(String name) {
    return '‘$name’ 카테고리를 삭제할까요? 이 카테고리의 항목은 미분류가 돼요.';
  }

  @override
  String get genTitle => '생성기';

  @override
  String get genCopiedSnack => '복사됨(30초 후 자동 삭제)';

  @override
  String get genGeneratedLabel => '생성됨';

  @override
  String genWordCount(int count) {
    return '$count단어';
  }

  @override
  String genEntropyHint(int chars, int bits) {
    return '$chars자 · 엔트로피 $bits비트';
  }

  @override
  String get genStrengthLabel => '강도';

  @override
  String get genModeRandom => '무작위';

  @override
  String get genModePassphrase => '암호 문구';

  @override
  String get genModePassword => '비밀번호';

  @override
  String get genModePin => 'PIN';

  @override
  String get genLength => '길이';

  @override
  String get genWords => '단어 수';

  @override
  String get genUppercase => '대문자';

  @override
  String get genLowercase => '소문자';

  @override
  String get genDigits => '숫자';

  @override
  String get genSymbols => '기호';

  @override
  String get genSeparatorLabel => '구분 기호';

  @override
  String get genSepHyphen => '하이픈';

  @override
  String get genSepUnderscore => '밑줄';

  @override
  String get genSepDot => '마침표';

  @override
  String get genSepSpace => '공백';

  @override
  String genHistoryTitle(int count) {
    return '최근 생성 · $count';
  }

  @override
  String get genClearHistory => '기록 지우기';

  @override
  String get genUsePassword => '사용';

  @override
  String get genUseTooltip => '이 비밀번호 사용';

  @override
  String get genSheetTitle => '비밀번호 생성';

  @override
  String get settingsAutoLockPickerTitle => '자동 잠금';

  @override
  String get settingsTimeout30s => '30초';

  @override
  String get settingsTimeout1m => '1분';

  @override
  String get settingsTimeout5m => '5분';

  @override
  String get settingsTimeout15m => '15분';

  @override
  String get settingsTimeoutNever => '안 함';

  @override
  String get settingsAutoLock => '자동 잠금';

  @override
  String get settingsHealthReport => '상태 보고서';

  @override
  String get settingsChangeMasterPassword => '마스터 비밀번호 변경';

  @override
  String get settingsRebindBiometrics => '생체 인증 다시 연결';

  @override
  String get settingsChangePwdTitle => '마스터 비밀번호 변경';

  @override
  String get settingsChangePwdCurrentLabel => '현재 비밀번호';

  @override
  String get settingsChangePwdCurrentRequired => '현재 비밀번호를 입력하세요';

  @override
  String get settingsChangePwdNewLabel => '새 비밀번호';

  @override
  String get settingsChangePwdConfirmLabel => '새 비밀번호 확인';

  @override
  String get settingsChangePwdInputHint => '비밀번호 입력';

  @override
  String get settingsChangePwdSuccess => '마스터 비밀번호를 변경했어요';

  @override
  String get settingsBackupFolder => '백업 폴더';

  @override
  String get settingsBackupNow => '지금 백업';

  @override
  String get settingsResetToDefaultFolder => '기본 폴더로 재설정';

  @override
  String get settingsCompleteIosSetup => 'iOS 설정 완료';

  @override
  String get settingsBackupNowUnlockFirst => '먼저 보관함의 잠금을 해제하세요';

  @override
  String get settingsBackupSuccess => '백업 완료';

  @override
  String get settingsBackupFailed => '백업에 실패했어요. 폴더 권한이나 클라우드 연결을 확인하세요';

  @override
  String get settingsAutoBackupDirSet => '백업 폴더를 설정했어요. iOS 자동 백업이 켜졌어요';

  @override
  String get settingsAutoBackupDirSetGeneric => '백업 폴더를 설정했어요';

  @override
  String get settingsPickFolderDialogTitle => '백업 폴더 선택';

  @override
  String get settingsBackupDirCleared =>
      '이 폴더에 백업하는 것을 중지했어요. 다시 설정할 때까지 자동 백업은 실행되지 않아요';

  @override
  String get settingsBackupDirClearedGeneric => '기본 백업 폴더로 되돌렸어요';

  @override
  String get settingsSandboxWarningTitle => '경고: 폴더가 앱 샌드박스 안에 있어요';

  @override
  String get settingsSandboxWarningContent =>
      '선택한 폴더가 현재 앱의 샌드박스 안에 있어요. 앱을 삭제하거나 다시 설치하면 모든 백업 파일이 영구 삭제돼요.\n\n앱 바깥의 폴더를 선택하세요. 예:\n• macOS: ~/Documents, 외장 드라이브, iCloud Drive\n• Android: 다운로드, Documents 또는 SD 카드의 공용 폴더\n• iOS: ‘파일’ 앱에서 iCloud Drive나 앱 바깥의 폴더 선택\n\n그래도 이 폴더를 사용할까요?';

  @override
  String get settingsSandboxWarningUseAnyway => '그래도 사용';

  @override
  String get settingsIosAutoBackupSetupTitle => 'iOS 자동 백업 켜기';

  @override
  String get settingsIosAutoBackupSetupContent =>
      '앱을 삭제하거나 다시 설치할 때 기본 Documents 폴더가 시스템에 의해 지워지지 않도록, iOS 자동 백업은 처음 한 번 설정해야 해요.\n\n다음 중 하나를 선택하세요.\n1. 앱 샌드박스 바깥의 폴더 선택(iCloud Drive 권장)\n2. iCloud Drive 클라우드 백업 켜기';

  @override
  String get settingsIosAutoBackupSetupEnableIcloud => 'iCloud 켜기';

  @override
  String get settingsIosAutoBackupSetupChooseFolder => '폴더 선택';

  @override
  String get iosBackupWirelessDataNote =>
      '폴더를 선택하면 iOS가 무선 데이터 사용을 허용할지 물어볼 수 있어요. 이는 폴더에 접근할 때 시스템이 표시하는 것으로, 백업은 선택한 폴더에만 저장되며 이 단계에는 네트워크 연결이 필요하지 않아요.';

  @override
  String get settingsBannerIosNotConfigured =>
      'iOS 자동 백업이 켜져 있지 않아요. 먼저 앱 샌드박스 바깥의 폴더를 선택하거나 클라우드 백업을 켜야 해요.';

  @override
  String get settingsBannerAndroidDefault =>
      '폴더를 설정하지 않으면 자동 백업은 시스템 ‘다운로드’ 폴더의 ‘PasswordVault Backups’에 저장되며, 앱을 삭제해도 남아 있어요. 하지만 휴대폰을 잃어버리거나 초기화하면 함께 사라지니, 백업 파일을 가끔 컴퓨터나 클라우드 저장소에 복사해 두세요.';

  @override
  String get settingsBannerIosCloudOnly =>
      'iOS에서 로컬 자동 백업을 하려면 ‘파일’ 앱에서 외부 폴더를 선택해야 해요. 지금은 클라우드 백업만 켜져 있어요. 이중으로 대비하려면 외부 폴더도 선택하는 것이 좋아요.';

  @override
  String get settingsBannerDefault =>
      '폴더를 설정하지 않으면 백업은 기본 위치에 저장돼요. 클라우드 백업도 켜거나 앱 바깥의 폴더를 선택하는 것이 좋아요.';

  @override
  String get settingsBannerSandboxWarning =>
      '⚠ 현재 백업 폴더가 앱 샌드박스 안에 있어요. 앱을 삭제하거나 다시 설치하면 모든 백업이 삭제돼요. 샌드박스 바깥의 폴더로 바꾸거나 클라우드 백업을 켜세요.';

  @override
  String get settingsBackupDirDetailNotConfigured => '설정 안 됨';

  @override
  String get settingsBackupDirDetailNoLocalFolder => '로컬 폴더를 선택하지 않음';

  @override
  String get settingsBackupDirDetailDefault => '기본값';

  @override
  String get settingsBackupDirDetailLoading => '불러오는 중…';

  @override
  String get settingsICloudUploaded => '최신 백업이 iCloud에 있어요';

  @override
  String get settingsICloudUploading => '이 기기에 저장됨, 업로드 대기 중';

  @override
  String get settingsICloudQuotaExceeded =>
      'iCloud 저장 공간이 가득 찼어요. 최신 백업이 업로드되지 않았어요';

  @override
  String get settingsICloudUploadFailed => '최신 백업을 업로드하지 못했어요';

  @override
  String get settingsICloudBackupMissing => '최신 백업이 없어요. ‘지금 백업’을 탭하세요';

  @override
  String get settingsICloudBackup => 'iCloud Drive 백업';

  @override
  String get settingsICloudUnavailableHint =>
      '사용할 수 없어요. iOS ‘설정’에서 iCloud Drive를 켠 다음 다시 돌아오세요';

  @override
  String get settingsICloudUnavailable =>
      'iCloud를 사용할 수 없어요. iCloud에 로그인되어 있고 iCloud Drive가 켜져 있는지 확인하세요. 그래도 안 되면 이 빌드에는 iCloud 접근 권한이 없는 것이니 대신 백업 폴더를 사용하세요.';

  @override
  String get settingsICloudEnabled => 'iCloud Drive 백업을 켰어요';

  @override
  String get settingsICloudDisabledIosWarning =>
      'iCloud Drive 백업을 껐어요. 이제 iOS 자동 백업이 일시 중지돼요';

  @override
  String get settingsICloudDisabled => 'iCloud Drive 백업을 껐어요';

  @override
  String get settingsGDriveSignInCanceled => 'Google 로그인을 완료하지 않았어요';

  @override
  String get settingsGDrivePermissionNeeded =>
      'Google Drive 접근 권한을 받지 못했어요. 다시 시도하고 Google 페이지에서 Google Drive 항목에 체크하세요';

  @override
  String get settingsGDrivePermissionMissing =>
      'Google Drive 접근 권한이 없어요. 탭해서 다시 허용하세요';

  @override
  String get settingsGDriveQuotaExceeded =>
      'Google Drive 저장 공간이 가득 찼어요. 최신 백업이 업로드되지 않았어요';

  @override
  String get settingsGDriveOffline => 'Google에 연결할 수 없어요. 네트워크를 확인하세요';

  @override
  String get settingsGDriveUploadFailed =>
      '마지막 Google Drive 요청이 실패했어요. ‘지금 백업’을 탭해 다시 시도하세요';

  @override
  String get settingsGDriveDisabledIosWarning =>
      'Google Drive 백업을 껐어요. 이제 iOS 자동 백업이 일시 중지돼요';

  @override
  String get settingsGDriveBackup => 'Google Drive 백업';

  @override
  String get settingsGDriveConnected => '연결됨';

  @override
  String get settingsGDriveSignInRequired => 'Google 로그인 필요';

  @override
  String get settingsGDriveSignInFailed => 'Google 로그인에 실패했어요. 다시 시도하세요';

  @override
  String get settingsGDriveEnabled => 'Google Drive 백업을 켰어요';

  @override
  String get settingsGDriveDisabled => 'Google Drive 백업을 껐어요';

  @override
  String get settingsExportEncryptedBackup => '암호화된 백업 내보내기';

  @override
  String get settingsImportBackup => '.pvbak 파일에서 가져오기';

  @override
  String get settingsExportBackupHint => '현재 마스터 비밀번호로 보호돼요';

  @override
  String get settingsImportBackupHint => '백업을 만들 때 사용한 마스터 비밀번호를 입력하세요';

  @override
  String get settingsImportBitwarden => 'Bitwarden CSV에서 가져오기';

  @override
  String get settingsExportCsv => 'CSV로 내보내기';

  @override
  String get settingsExportCsvTitle => '평문 CSV 내보내기';

  @override
  String get settingsExportCsvContent =>
      'CSV 파일에는 모든 비밀번호가 평문으로 들어 있어요(사용자 이름, 비밀번호, TOTP 키 포함).\n\n안전한 환경에서만 진행하세요. 내보낸 후에는 파일을 바로 삭제하고, 안전하지 않은 경로로 전송하지 마세요.';

  @override
  String get settingsExportCsvConfirm => '내보내기';

  @override
  String get settingsExportSubject => 'Keystow CSV 내보내기';

  @override
  String get settingsExportJson => 'JSON으로 내보내기';

  @override
  String get settingsExportJsonSubtitle => '카드와 신원 포함, 다시 가져올 수 있어요';

  @override
  String get settingsExportJsonContent =>
      'JSON 파일에는 모든 항목이 평문으로 들어 있어요. 사용자 이름, 비밀번호, TOTP 키, 카드 번호와 보안 코드, 신원, 메모가 포함돼요.\n\n안전한 환경에서만 진행하세요. 내보낸 후에는 파일을 바로 삭제하고, 안전하지 않은 경로로 전송하지 마세요.';

  @override
  String get settingsExportJsonNotIncluded =>
      '휴지통의 항목과 사용자 지정 아이콘은 포함되지 않아요. 모든 것을 새 기기로 옮기려면 암호화된 백업을 사용하세요.';

  @override
  String get settingsExportJsonSubject => 'Keystow JSON 내보내기';

  @override
  String settingsExportFailed(String error) {
    return '내보내기 실패: $error';
  }

  @override
  String get settingsImportModeTitle => '가져오기 방식 선택';

  @override
  String get settingsImportModeContent =>
      '덮어쓰기 복원: 백업의 항목이 기존 데이터를 덮어써요. 현재 보관함에만 있는 항목은 유지돼요.\n\n추가 병합: 보관함에 아직 없는 항목만 가져와요. 이미 있는 항목은 건너뛰어요.';

  @override
  String get settingsImportModeAppend => '추가 병합';

  @override
  String get settingsImportModeOverwrite => '덮어쓰기 복원';

  @override
  String get settingsImportPasswordTitle => '백업의 마스터 비밀번호 입력';

  @override
  String get settingsImportPasswordLabel => '마스터 비밀번호';

  @override
  String get settingsImportOk => '확인';

  @override
  String get settingsImportReadFileFailed => '파일을 읽을 수 없어요';

  @override
  String get settingsImportUnlockFirst => '먼저 보관함의 잠금을 해제하세요';

  @override
  String get settingsImportProgress => '가져오는 중…';

  @override
  String settingsImportProgressCount(int current, int total) {
    return '$current / $total개 항목';
  }

  @override
  String get settingsImportAnalyzing => '파일 분석 중…';

  @override
  String settingsImportBitwardenFailed(String error) {
    return '가져오기 실패: $error';
  }

  @override
  String settingsImportSuccess(
      int added, String replaced, String skipped, String errors) {
    return '백업을 복원했어요: $added개 추가$replaced$skipped$errors';
  }

  @override
  String settingsImportSuccessReplaced(int n) {
    return ', $n개 덮어씀';
  }

  @override
  String settingsImportSuccessSkipped(int n) {
    return ', $n개 건너뜀';
  }

  @override
  String settingsImportSuccessErrors(int n) {
    return ', $n개 실패';
  }

  @override
  String settingsImportBitwardenSuccess(
      int imported, String skipped, String errors) {
    String _temp0 = intl.Intl.pluralLogic(
      imported,
      locale: localeName,
      other: '항목 $imported개를 가져왔어요$skipped$errors',
    );
    return '$_temp0';
  }

  @override
  String settingsImportLostPasskeys(int n) {
    return '항목 $n개의 패스키를 가져오지 못했어요. 이전 보관함을 그대로 두세요. 그러지 않으면 해당 계정에 로그인하지 못할 수 있어요.';
  }

  @override
  String settingsImportLostAttachments(int n) {
    return '항목 $n개에 첨부 파일이 있지만 파일은 가져오지 못했어요. 원본 파일을 그대로 두세요.';
  }

  @override
  String get settingsVersionTitle => '버전';

  @override
  String vaultDetailTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분 전',
    );
    return '$_temp0';
  }

  @override
  String vaultDetailTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간 전',
    );
    return '$_temp0';
  }

  @override
  String routerLoadFailed(String error) {
    return '불러오기 실패: $error';
  }

  @override
  String get routerItemNotFound => '항목이 없거나 삭제되었어요';

  @override
  String routerPageNotFound(String error) {
    return '페이지를 찾을 수 없어요: $error';
  }

  @override
  String get brandCatPopular => '인기';

  @override
  String get brandCatCnSocial => '소셜·메신저(중국)';

  @override
  String get brandCatCnShopping => '쇼핑·생활(중국)';

  @override
  String get brandCatCnFinance => '금융(중국)';

  @override
  String get brandCatGlobalTech => '글로벌 테크';

  @override
  String get brandCatGlobalSocial => '글로벌 메신저';

  @override
  String get brandCatGlobalFinance => '글로벌 금융';

  @override
  String get brandCatGlobalShopping => '글로벌 쇼핑';

  @override
  String get brandCatGlobalMedia => '스트리밍·뉴스';

  @override
  String get brandCatTravel => '여행';

  @override
  String get brandCatFood => '음식·배달';

  @override
  String get brandCatCloud => '클라우드';

  @override
  String get brandCatEmail => '이메일';

  @override
  String get brandCatGaming => '게임';

  @override
  String get brandCatSecurity => '보안·도구';

  @override
  String get vaultErrorSetupFailed => '보관함을 초기화하지 못했어요. 다시 시도하세요';

  @override
  String get vaultErrorUnlockUnknown => '보관함에 오류가 발생했어요. 잠시 후 다시 시도하세요';

  @override
  String get vaultErrorBiometricFailed => '생체 인증 잠금 해제에 실패했어요. 마스터 비밀번호를 사용하세요';

  @override
  String get vaultEditDraftRestored => '보관함이 잠기기 전에 저장하지 않은 편집 내용을 되살렸어요';

  @override
  String get vaultErrorBiometricNeedsPassword =>
      '이번 업데이트 후에는 마스터 비밀번호로 한 번 잠금 해제해야 해요. 그다음부터는 생체 인증 잠금 해제를 다시 사용할 수 있어요.';

  @override
  String get vaultErrorOldPasswordWrong => '현재 비밀번호가 올바르지 않아요';

  @override
  String get vaultErrorSaveNewMasterFailed => '새 마스터 비밀번호를 저장하지 못했어요';

  @override
  String get vaultErrorChangeMasterRollbackFailed =>
      '마스터 비밀번호를 변경하지 못했고 롤백도 완료되지 않았어요. 지금 바로 데이터를 확인하세요';

  @override
  String get vaultErrorChangeMasterRolledBack =>
      '마스터 비밀번호를 변경하지 못했어요. 데이터는 롤백되었어요';

  @override
  String get vaultErrorBackupCorrupted => '백업 파일이 손상되었거나 지원되지 않는 백업이에요';

  @override
  String get authLockBiometricReason => '보관함의 잠금을 해제하려면 본인 확인을 해 주세요';

  @override
  String get settingsExportShareSubject => 'Keystow 백업';

  @override
  String get vaultDetailOpenUrlFailed => '이 링크를 열 수 없어요';

  @override
  String get vaultEditLabelUrl => 'URL';

  @override
  String get vaultEditLabelTotp => 'TOTP';

  @override
  String get vaultEditLabelCvv => 'CVV';

  @override
  String get vaultTotpUnsupportedCode =>
      '지원되지 않는 QR 코드예요. TOTP 이중 인증 코드를 스캔하세요.';

  @override
  String get catNameRequired => '카테고리 이름을 입력하세요';

  @override
  String get catNameDuplicate => '같은 이름의 카테고리가 이미 있어요';

  @override
  String catDeleteFailed(String error) {
    return '삭제 실패: $error';
  }

  @override
  String settingsBannerLastBackupFailed(String targets) {
    return '⚠ 마지막 백업이 실패해서($targets) 최근 변경 사항이 백업되지 않았을 수 있어요. 백업 폴더 권한이나 클라우드 연결을 확인한 다음 ‘지금 백업’을 탭해 다시 시도하세요.';
  }

  @override
  String get settingsExportCsvNotIncluded =>
      'Bitwarden CSV 형식에서 지원하지 않기 때문에 카드, 신원, 휴지통의 항목은 포함되지 않아요.';

  @override
  String get settingsBackupDirInsideApp =>
      '앱 자체의 폴더는 사용할 수 없어요. 앱을 삭제하면 그 안의 백업도 삭제돼요. iCloud Drive나 ‘나의 iPhone’의 다른 폴더를 선택하세요.';

  @override
  String settingsImportInterrupted(int imported, int total) {
    return '자동 잠금으로 가져오기가 중단되었어요. 전체 $total행 중 $imported개를 가져왔어요. 같은 파일을 다시 가져오면 마저 완료돼요. 이미 가져온 항목은 건너뛰어요.';
  }

  @override
  String get settingsImportBackupInterrupted =>
      '자동 잠금으로 복원이 중단되어 완료되지 않았어요. 다시 가져오세요.';

  @override
  String get vaultEditAddCustomField => '사용자 지정 필드 추가';

  @override
  String get vaultEditCustomFieldNameHint => '필드 이름';

  @override
  String get vaultEditCustomFieldValueHint => '값';

  @override
  String get vaultEditCustomFieldHide => '상세 화면에서 숨기기';

  @override
  String get vaultEditExpMonthInvalid => '만료 월은 1에서 12 사이여야 해요';

  @override
  String get vaultEditExpYearInvalid => '만료 연도는 2자리 또는 4자리 숫자여야 해요';

  @override
  String get vaultEditKeyboardNext => '다음';

  @override
  String get vaultEditKeyboardDone => '완료';

  @override
  String get settingsRebindBiometricsDone => '생체 인증 잠금 해제를 다시 설정했어요';

  @override
  String get bioPromptTitle => '본인 확인';

  @override
  String get bioPromptHint => '생체 인증을 진행하세요';

  @override
  String get bioNotRecognized => '인식하지 못했어요. 다시 시도하세요.';

  @override
  String get bioSuccess => '확인됨';

  @override
  String get bioRequiredTitle => '생체 인증 필요';

  @override
  String get bioScreenLockRequiredTitle => '화면 잠금 필요';

  @override
  String get bioScreenLockSetupDescription => '먼저 시스템 설정에서 화면 잠금을 설정하세요.';

  @override
  String get bioGoToSettings => '설정으로 이동';

  @override
  String get bioGoToSettingsDescription =>
      '이 기기에 등록된 생체 정보가 없어요. 시스템 설정에서 추가하세요.';

  @override
  String get bioLockedOut =>
      '시도 횟수가 너무 많아 생체 인증이 잠겼어요. 기기를 잠근 뒤 암호로 잠금 해제하면 다시 사용할 수 있어요.';

  @override
  String get commonErrorGeneric => '문제가 발생했어요. 다시 시도하세요.';

  @override
  String get vaultErrorBackupWrongPassword => '백업 비밀번호가 틀렸어요';

  @override
  String get vaultErrorBackupNewerVersion =>
      '이 백업은 더 새로운 버전의 앱에서 만들어졌어요. 먼저 앱을 업데이트하세요.';

  @override
  String get lockForgotPasswordLink => '마스터 비밀번호를 잊으셨나요?';

  @override
  String get lockForgotTitle => '마스터 비밀번호를 잊어버렸어요';

  @override
  String get lockForgotNoRecoveryTitle => '마스터 비밀번호는 복구할 수 없어요';

  @override
  String get lockForgotNoRecoveryBody =>
      '마스터 비밀번호는 나만 알고 있어요. 앱은 이를 저장하거나 업로드하지 않으며, 개발자도 확인하거나 재설정할 수 없어요. 마스터 비밀번호가 없으면 이 기기의 보관함을 열 수 없어요.';

  @override
  String lockForgotBiometricBody(String item) {
    return '얼굴이나 지문으로 아직 잠금을 해제할 수 있다면 먼저 잠금을 해제한 다음 설정에서 “$item”를 선택하세요. 내보낸 파일은 새 보관함으로 가져올 수 있어요. 암호화된 백업은 잊어버린 마스터 비밀번호가 필요하니 사용하지 마세요.';
  }

  @override
  String get lockForgotRestoreTitle => '데이터를 지우고 백업에서 복원할 수 있어요';

  @override
  String get lockForgotRestoreBody =>
      '백업을 만들어 두었다면 이 기기의 데이터를 지우고(앱을 삭제한 뒤 다시 설치하세요. Android에서는 시스템 설정에서 앱 데이터를 지울 수도 있어요) 새 보관함을 만든 다음 백업에서 복원하세요. 이 기기에서 백업하지 않은 내용은 모두 사라져요.';

  @override
  String get lockForgotRestoreIosBody =>
      '백업이 ‘파일’ 앱의 Keystow 폴더에 있다면 먼저 다른 곳으로 옮기세요. 앱을 삭제하면 이 폴더도 함께 삭제돼요.';

  @override
  String get lockForgotDesktopTitle => '새 보관함을 만들고 백업에서 복원할 수 있어요';

  @override
  String get lockForgotDesktopBody =>
      '이 컴퓨터에서는 앱을 제거해도 데이터가 지워지지 않아요. 백업을 만들어 두었다면 Keystow를 완전히 종료한 뒤 아래 폴더의 이름을 바꿔 보관하세요. 삭제하지는 마세요. 그런 다음 Keystow를 다시 열어 새 보관함을 만들고 백업에서 복원하세요. 백업하지 않은 내용은 이름을 바꾼 폴더에 남아 있어서 나중에 마스터 비밀번호가 기억나면 쓸 수 있어요.';

  @override
  String get lockForgotDesktopFolder => '데이터 폴더';

  @override
  String get lockForgotBackupTitle => '백업을 복원하려면 백업을 만들 때의 마스터 비밀번호가 필요해요';

  @override
  String get lockForgotBackupBody =>
      '백업은 만들 당시 사용하던 마스터 비밀번호로 암호화되며, 복원하려면 그 비밀번호가 필요해요. 잊어버린 비밀번호로 만든 백업이라면 그 백업도 복원할 수 없어요.';

  @override
  String get lockForgotBack => '잠금 해제로 돌아가기';

  @override
  String get lockShowPassword => '비밀번호 보기';

  @override
  String get lockHidePassword => '비밀번호 숨기기';

  @override
  String get setupNoRecoveryTitle => '마스터 비밀번호를 꼭 기억하세요';

  @override
  String get setupNoRecoveryBody =>
      '마스터 비밀번호는 복구하거나 재설정할 수 없어요. 잊어버리면 보관함도, 그 비밀번호로 암호화된 백업도 열 수 없어요. 적어서 안전한 곳에 보관하세요.';

  @override
  String get setupWeakTitle => '이 마스터 비밀번호는 약해요';

  @override
  String get setupWeakBody =>
      '이 마스터 비밀번호는 쉽게 추측될 수 있어요. 기기나 백업 파일을 손에 넣은 사람은 누구든 오프라인에서 원하는 만큼 비밀번호를 시도할 수 있어요. 대문자, 소문자, 숫자, 기호를 섞은 12자 이상의 비밀번호나 무작위 단어 몇 개를 조합해 사용하세요.';

  @override
  String get setupWeakUseAnyway => '그래도 사용';

  @override
  String get setupWeakChange => '변경';

  @override
  String get setupHaveBackup => '백업이 있나요? 복원하기';

  @override
  String get appErrorTitle => '문제가 발생했어요';

  @override
  String get appErrorBody =>
      '화면의 이 부분을 표시하지 못했어요. 뒤로 돌아가 다시 시도하세요. 계속 발생하면 앱을 다시 시작하세요.';

  @override
  String get settingsLastBackupLocal => '마지막 로컬 백업';

  @override
  String get settingsLastBackupICloud => '마지막 iCloud 백업';

  @override
  String get settingsLastBackupGDrive => '마지막 Google Drive 백업';

  @override
  String get settingsLastBackupNever => '없음';

  @override
  String get settingsBackupLocalFailed => '로컬 백업에 실패했어요. 백업 폴더의 권한을 확인하세요.';

  @override
  String get settingsBackupICloudFailed =>
      'iCloud 백업에 실패했어요. iCloud 로그인 상태와 저장 공간을 확인하세요.';

  @override
  String get settingsBackupGDriveFailed =>
      'Google Drive 백업에 실패했어요. 원인은 설정의 Google Drive 항목에서 확인하세요.';

  @override
  String get settingsBackupTargetLocal => '로컬';

  @override
  String get settingsBackupTargetSeparator => ', ';

  @override
  String get settingsBackupUpToDate => '마지막 백업 이후 변경된 내용이 없어요. 최신 상태예요.';

  @override
  String get settingsBackupInProgress => '백업 중…';

  @override
  String get settingsGDriveSessionExpired => '로그아웃되었어요. 탭해서 다시 로그인하세요';

  @override
  String get settingsGDriveChecking => '확인 중…';

  @override
  String settingsBackupAfterSetup(String setting, String result) {
    return '$setting. $result';
  }

  @override
  String restoreBackupInfo(String time, int count) {
    return '$time 백업\n항목 $count개';
  }

  @override
  String restoreBackupInfoTrash(int n) {
    return ' (휴지통에 $n개)';
  }

  @override
  String get restoreBackupTimeUnknown => '알 수 없는 시간';

  @override
  String get restoreWrongPasswordRetry =>
      '비밀번호가 틀렸어요. 이 백업을 만들 때 사용한 마스터 비밀번호를 입력하세요.';

  @override
  String restoreFailedTitlesTitle(int n) {
    return '항목 $n개를 복원하지 못했어요';
  }

  @override
  String restoreFailedTitlesMore(int n) {
    return '…외 $n개';
  }

  @override
  String get restoreTitle => '백업에서 복원';

  @override
  String get restoreIntro => '복원할 백업을 선택하세요. 백업을 만들 때 사용한 마스터 비밀번호가 필요해요.';

  @override
  String get restoreNoVaultTitle => '먼저 보관함을 만드세요';

  @override
  String get restoreNoVaultAction => '마스터 비밀번호 설정';

  @override
  String get restoreSectionLocal => '백업 폴더';

  @override
  String get restoreSectionICloud => 'iCloud Drive';

  @override
  String get restoreEmpty => '백업을 찾을 수 없어요';

  @override
  String get restoreEmptyReinstallHint =>
      '앱을 다시 설치했다면 이전 백업은 여전히 이 휴대폰에 있어요. Android에서 앱이 목록을 표시하지 못할 뿐이에요. 아래의 ‘다른 백업 파일 선택…’을 탭하고 ‘다운로드 › PasswordVault Backups’에서 가장 최근 파일을 선택하세요.';

  @override
  String get restoreLoadFailed => '백업을 불러오지 못했어요';

  @override
  String get restoreSignInRequired => '백업을 보려면 Google Drive에 다시 로그인하세요';

  @override
  String get restoreGoogleSignIn => 'Google에 로그인해 Google Drive의 백업 보기';

  @override
  String get restoreTapToSignIn => '탭해서 로그인';

  @override
  String get restoreTapToRetry => '탭해서 다시 시도';

  @override
  String get restoreICloudEmptyHint =>
      '새 휴대폰이나 초기화한 휴대폰에서는 iCloud에 표시되기까지 시간이 걸릴 수 있어요. 탭해서 다시 확인';

  @override
  String get restoreICloudSignIn => '먼저 iCloud에 로그인하세요';

  @override
  String get restoreICloudSignInHint =>
      'iOS ‘설정’에서 iCloud에 로그인하고 iCloud Drive를 켠 다음 다시 돌아오세요';

  @override
  String get restoreSwitchAccountTitle => '앞으로 이 계정에 백업할까요?';

  @override
  String restoreSwitchAccountContent(String email) {
    return '$email은(는) 자동 백업에 사용하는 계정이 아니에요. ‘복원에만 사용’을 선택하면 이 페이지를 나갈 때 로그아웃돼요. 자동 백업은 이전 계정에 그대로 남아 있고, 설정에서 그 계정으로 다시 로그인해야 계속돼요.';
  }

  @override
  String get restoreSwitchAccountKeep => '복원에만 사용';

  @override
  String get restoreSwitchAccountUse => '이 계정에 백업';

  @override
  String get restoreThisVault => '이 보관함';

  @override
  String get restoreOtherVault => '다른 보관함';

  @override
  String get restorePickFile => '다른 백업 파일 선택…';

  @override
  String get restoreReadFailed => '이 백업을 읽을 수 없어요';

  @override
  String get settingsRestoreFromBackup => '백업에서 복원';

  @override
  String get settingsTimeoutImmediate => '즉시';

  @override
  String get settingsBiometricUnlock => '생체 인증 잠금 해제';

  @override
  String get settingsBiometricEnabled => '생체 인증 잠금 해제를 켰어요';

  @override
  String get settingsBiometricDisabled => '생체 인증 잠금 해제를 껐어요';

  @override
  String get settingsBiometricWeakFace =>
      '이 휴대전화의 얼굴 인식은 보안 등급이 낮아 잠금 해제와 자동 완성에 사용할 수 없어요. 시스템 설정에서 지문을 추가하세요.';

  @override
  String get settingsAllowScreenshots => '스크린샷 허용';

  @override
  String get settingsAllowScreenshotsDetail => '끄면 앱 화면이 스크린샷이나 화면 기록에 담기지 않아요';

  @override
  String get settingsAutofill => '자동 완성';

  @override
  String get settingsAutofillOn => '켬';

  @override
  String get settingsAutofillOff => '끔';

  @override
  String get settingsAutofillCopyCode => '인증 코드 복사';

  @override
  String get settingsAutofillCopyCodeDetail =>
      '자동 완성으로 비밀번호를 채울 때 해당 로그인의 현재 코드를 복사해요';

  @override
  String get settingsAutofillDialogTitle => '비밀번호 자동 완성';

  @override
  String get settingsAutofillStatusOn => '이 앱이 자동 완성 서비스로 설정되어 있어요.';

  @override
  String get settingsAutofillStatusOff =>
      '이 앱은 아직 자동 완성 서비스가 아니에요. 시스템 설정에서 선택하세요.';

  @override
  String get settingsAutofillRequirements =>
      '사용하기 전에:\n1. 이 설정에서 생체 인증 잠금 해제를 켜세요. 채우기 전에 매번 이것으로 확인해요.\n2. 웹 사이트가 아닌 앱이라면 항목에 주소를 androidapp://패키지 이름 형식으로 추가하세요. 예: androidapp://com.example.app\n3. Chrome에서 ‘설정 › 자동 완성 서비스’를 열고 ‘다른 서비스를 사용하여 자동 완성’을 선택하세요.\n\n페이지에 인증 코드 입력란이 표시되어 있으면 Keystow가 코드도 채울 수 있어요.';

  @override
  String get settingsAutofillStatusOnIos => '‘자동 완성 및 암호’에서 Keystow가 켜져 있어요.';

  @override
  String get settingsAutofillStatusOffIos =>
      '아직 켜져 있지 않아요. ‘설정 › 일반 › 자동 완성 및 암호’로 이동해 Keystow를 켜세요.';

  @override
  String get settingsAutofillRequirementsIos =>
      '사용 방법: Safari나 다른 앱의 로그인 화면에서 키보드 위의 제안을 탭하거나 ‘암호’를 탭한 다음 Keystow를 선택하고, Face ID나 마스터 비밀번호로 잠금을 해제하세요.\n로그인 항목에 웹 사이트 주소를 추가하면 해당 사이트에서 제안으로 표시돼요.\niOS 18 이상에서는 인증 코드가 있는 로그인의 인증 코드도 Keystow가 채울 수 있어요.';

  @override
  String get settingsAutofillOpenSettings => '시스템 설정 열기';

  @override
  String get settingsExportBackupNote =>
      '이 백업은 현재 마스터 비밀번호로 보호돼요. 복원하려면 이 비밀번호가 필요해요. 나중에 마스터 비밀번호를 바꾸더라도 마찬가지예요.';

  @override
  String get settingsExportBackupContinue => '내보내기';

  @override
  String get settingsBackupInAppFolderTitle => '백업이 Keystow 폴더에 있어요';

  @override
  String get settingsBackupInAppFolderContent =>
      '앱을 삭제하면 이 폴더도 함께 삭제돼요. ‘파일’ 앱에서 백업을 다른 곳으로 옮기세요.';

  @override
  String get settingsBackupInAppFolderOk => '확인';

  @override
  String get settingsChangePwdSuccessOldBackups =>
      '마스터 비밀번호를 변경했어요. 지금까지 만든 백업을 복원하려면 여전히 이전 비밀번호가 필요해요.';

  @override
  String get settingsImportCsv => '다른 비밀번호 관리자에서 가져오기';

  @override
  String get settingsImportCsvSources =>
      'Bitwarden, 1Password, KeePass, LastPass, Enpass, Chrome, Safari 등에서 내보낸 파일';

  @override
  String get settingsImportCsvUnrecognized =>
      '이 파일을 인식할 수 없어요. 지원 형식: Bitwarden(CSV 또는 JSON, 비밀번호로 보호된 JSON 포함), 1Password(.1pux 또는 CSV), KeePass / KeePassXC(.kdbx, XML 또는 CSV), Enpass(JSON), Dashlane(내보낸 zip 또는 그 안의 CSV 파일), 그리고 LastPass, Proton Pass, NordPass, RoboForm, Chrome, Edge, Firefox, Safari에서 내보낸 CSV.';

  @override
  String get settingsImportEncryptedFile =>
      '이 Bitwarden 내보내기 파일은 계정 키로 암호화되어 있어 해당 Bitwarden 계정에서만 열 수 있어요. Bitwarden에서 .json으로, 또는 파일 비밀번호를 설정한 암호화된 .json으로 다시 내보내세요.';

  @override
  String get settingsImportFilePasswordBitwarden => '내보낸 파일의 비밀번호 입력';

  @override
  String get settingsImportFilePasswordKeePass => 'KeePass 마스터 비밀번호 입력';

  @override
  String get settingsImportFilePasswordLabel => '파일 비밀번호';

  @override
  String get settingsImportFileWrongPassword => '비밀번호가 틀렸어요. 다시 시도하세요.';

  @override
  String get settingsImportKeePassWrongPassword =>
      '마스터 비밀번호나 키 파일이 틀렸어요. 다시 시도하세요.';

  @override
  String get settingsImportKeyFile => '키 파일';

  @override
  String get settingsImportKeyFileNone => '없음(선택 사항)';

  @override
  String get settingsImportKeyFileChoose => '선택';

  @override
  String get settingsImportKeyFileRemove => '키 파일 사용 안 함';

  @override
  String settingsImportUnsupportedFile(String detail) {
    return '이 파일은 아직 지원하지 않는 버전이나 암호화 방식을 사용해요($detail). 원래 앱에서 XML 또는 CSV로 내보낸 다음 그 파일을 가져오세요.';
  }

  @override
  String get settingsBackupDirNotWritable => '이 폴더에 쓸 수 없어요. 다른 폴더를 선택하세요.';

  @override
  String get settingsIosStopLocalBackup => '이 폴더에 백업 중지';

  @override
  String get settingsIosStopLocalBackupTitle => '로컬 백업을 중지할까요?';

  @override
  String get settingsIosStopLocalBackupContent =>
      '이제 이 폴더에 자동 백업이 저장되지 않아요. 이미 있는 백업 파일은 그대로 남아요.';

  @override
  String get settingsIosStopLocalBackupNoCloud =>
      '클라우드 백업이 꺼져 있으므로 다시 설정할 때까지 자동 백업이 중지돼요.';

  @override
  String get settingsIosStopLocalBackupConfirm => '중지';

  @override
  String get settingsIosLocalBackupStopped =>
      '이 폴더에 백업하는 것을 중지했어요. 클라우드 백업은 계속돼요';

  @override
  String get settingsLicenses => '오픈 소스 라이선스';

  @override
  String get settingsFeedback => '피드백';

  @override
  String get settingsPrivacyPolicy => '개인정보 처리방침';

  @override
  String get settingsComingSoon => '곧 제공 예정';

  @override
  String get settingsOpenLinkFailed => '링크를 열 수 없어요';

  @override
  String get vaultDetailSectionPasswordHistory => '비밀번호 기록';

  @override
  String vaultDetailPasswordHistoryShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이전 비밀번호 $count개 보기',
    );
    return '$_temp0';
  }

  @override
  String get vaultDetailPasswordHistoryHide => '이전 비밀번호 숨기기';

  @override
  String vaultDetailPasswordHistoryEntry(String date) {
    return '$date에 변경됨';
  }

  @override
  String get vaultListQuickCopyCopyTotpCode => '인증 코드 복사';

  @override
  String get vaultListQuickCopyLabelTotpCode => '인증 코드';

  @override
  String get vaultListEmptyRestoreHint => '백업이 있나요? 복원하기';

  @override
  String vaultHealthReusedGroup(int count) {
    return '항목 $count개가 이 비밀번호를 함께 사용해요';
  }

  @override
  String get vaultTotpPermissionDeniedTitle => '카메라 접근이 꺼져 있어요';

  @override
  String get vaultTotpPermissionDeniedBody =>
      '스캔하려면 카메라가 필요해요. 시스템 설정에서 이 앱의 카메라 접근을 허용하거나 키를 직접 입력하세요.';

  @override
  String get vaultTotpCameraErrorTitle => '카메라를 사용할 수 없음';

  @override
  String get vaultTotpCameraErrorBody => '카메라를 시작하지 못했어요. 키를 직접 입력할 수 있어요.';

  @override
  String get vaultTotpOpenSettings => '설정 열기';

  @override
  String get vaultTotpOpenSettingsFailed =>
      '시스템 설정을 열 수 없어요. 시스템 설정에서 이 앱의 카메라 접근을 켜세요.';

  @override
  String get vaultA11yShow => '보기';

  @override
  String get vaultA11yHide => '숨기기';

  @override
  String get vaultA11yOpenUrl => '웹 사이트 열기';

  @override
  String get vaultA11yFavorite => '즐겨찾기에 추가';

  @override
  String get vaultA11yUnfavorite => '즐겨찾기에서 제거';

  @override
  String get vaultA11ySearch => '검색';

  @override
  String get vaultA11yLock => '보관함 잠그기';

  @override
  String get vaultA11yBack => '뒤로';

  @override
  String get vaultA11yGeneratePassword => '비밀번호 생성';

  @override
  String get vaultA11yNewItem => '새 항목';

  @override
  String get vaultA11yScanQr => 'QR 코드 스캔';

  @override
  String get vaultA11yRemove => '제거';

  @override
  String get catA11yReorder => '드래그해서 순서 변경';

  @override
  String vaultListBackupFailingBanner(int count) {
    return '백업이 $count번 연속으로 실패했어요. 탭해서 확인하세요.';
  }

  @override
  String vaultListSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개 검색',
      zero: '검색',
    );
    return '$_temp0';
  }

  @override
  String get vaultListFilterFavorites => '즐겨찾기';

  @override
  String vaultListHealthWeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '약한 비밀번호 $count개',
    );
    return '$_temp0';
  }

  @override
  String vaultListHealthReused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '재사용된 비밀번호 $count그룹',
    );
    return '$_temp0';
  }

  @override
  String get vaultListRecentlyUsed => '최근 사용';

  @override
  String vaultA11yCopyPasswordOf(String title) {
    return '$title의 비밀번호 복사';
  }

  @override
  String get vaultA11ySort => '정렬';

  @override
  String get vaultA11yRefresh => '새로 고침';

  @override
  String get vaultDetailTotpCode => '인증 코드';

  @override
  String get settingsSectionVault => '보관함';

  @override
  String get settingsSectionBackupSync => '백업 및 동기화';

  @override
  String get settingsBackupLocalGroup => '이 기기';

  @override
  String get settingsBackupCloudGroup => '클라우드';

  @override
  String get settingsDataTransfer => '가져오기 및 내보내기';

  @override
  String get genA11yHistory => '생성 기록';

  @override
  String get settingsAppearance => '화면 모드';

  @override
  String get appearanceTitle => '화면 모드';

  @override
  String get themeModeSystem => '시스템 설정 따르기';

  @override
  String get themeModeLight => '라이트';

  @override
  String get themeModeDark => '다크';

  @override
  String syncJoin(String a, String b) {
    return '$a, $b';
  }

  @override
  String get syncNameSeparator => ', ';

  @override
  String syncTimeToday(String time) {
    return '오늘 $time';
  }

  @override
  String syncTimeYesterday(String time) {
    return '어제 $time';
  }

  @override
  String get syncedJustNow => '방금 동기화됨';

  @override
  String get syncLinkOffline => '이 네트워크에 없음';

  @override
  String get syncLinkConnecting => '연결 중';

  @override
  String get syncLinkConnected => '연결됨';

  @override
  String get syncLinkPeerLocked => '상대 기기 잠김';

  @override
  String get syncLinkPeerTooOld => '상대 기기의 Keystow 업데이트 필요';

  @override
  String get syncLinkSelfTooOld => '이 기기의 Keystow 업데이트 필요';

  @override
  String get syncLinkSyncing => '동기화 중';

  @override
  String syncHintPeerLocked(String name) {
    return '$name 기기가 잠겨 있어요. 잠금을 해제하면 동기화가 다시 시작돼요.';
  }

  @override
  String syncHintPeerTooOld(String name) {
    return '$name의 Keystow를 최신 버전으로 업데이트하세요.';
  }

  @override
  String get syncHintSelfTooOld => '이 기기의 Keystow를 최신 버전으로 업데이트하세요.';

  @override
  String syncHintOffline(String name) {
    return '$name 기기를 찾을 수 없어요. 두 기기가 같은 Wi-Fi에 연결되어 있어야 해요.';
  }

  @override
  String get syncUnnamedDevice => '다른 기기';

  @override
  String get syncErrBadCodeTitle => '페어링 코드가 아니에요';

  @override
  String get syncErrBadCodeBody => '다른 기기의 Keystow에 표시된 QR 코드를 스캔하세요.';

  @override
  String get syncErrExpiredTitle => 'QR 코드가 만료되었어요';

  @override
  String get syncErrExpiredBody =>
      'QR 코드는 2분 동안 유효하고 한 번만 사용할 수 있어요. 다른 기기에서 새 코드를 표시한 다음 다시 스캔하세요.';

  @override
  String syncErrUnreachableTitle(String name) {
    return '$name에 연결할 수 없어요';
  }

  @override
  String get syncErrUnreachableBody =>
      '두 기기가 같은 Wi-Fi에 연결되어 있어야 해요. 방문자 네트워크는 기기 간 연결을 막는 경우가 많으니 다른 네트워크로 시도하세요.';

  @override
  String get syncErrRejectedTitle => '페어링이 취소되었어요';

  @override
  String syncErrRejectedBody(String name) {
    return '$name에서 확인하지 않았거나 본인 확인에 실패했어요. 데이터는 전혀 전송되지 않았어요.';
  }

  @override
  String get syncErrNotMergedTitle => '병합되지 않았어요';

  @override
  String syncErrNotMergedBody(String name) {
    return '$name에서 취소했거나 연결이 끊겼어요. 미리보기를 위해 전송된 데이터는 저장되지 않았고, 양쪽 보관함 모두 변경되지 않았어요.';
  }

  @override
  String get syncErrPeerTooOldTitle => '상대 기기의 버전이 너무 오래되었어요';

  @override
  String get syncErrSelfTooOldTitle => '이 기기의 버전이 너무 오래되었어요';

  @override
  String get syncErrNoPermissionTitle => '‘로컬 네트워크’ 권한이 없어요';

  @override
  String get syncErrNoPermissionBody =>
      'Keystow가 같은 Wi-Fi에 있는 다른 기기를 찾는 데 필요해요. 시스템 설정에서 켜세요.';

  @override
  String get syncErrFailedTitle => '페어링이 완료되지 않았어요';

  @override
  String get syncErrFailedBody => '문제가 발생했어요. 보관함은 변경되지 않았어요. 다시 시도하세요.';

  @override
  String get syncSendTooLong => '텍스트가 너무 길어요. 최대 100 KB까지 보낼 수 있어요';

  @override
  String get syncSendEmpty => '클립보드에 텍스트가 없어요';

  @override
  String get syncSendOffline => '보내지 못했어요. 상대 기기가 오프라인이에요';

  @override
  String get syncTitle => '기기 및 동기화';

  @override
  String get syncNow => '지금 동기화';

  @override
  String get syncNowFailed => '동기화를 완료하지 못했어요. 다시 시도하세요';

  @override
  String get syncNowDone => '동기화 완료';

  @override
  String get syncOtherDevices => '다른 기기';

  @override
  String get syncPairedDevices => '페어링된 기기';

  @override
  String get syncClipboard => '클립보드';

  @override
  String syncClipboardOnWith(String names) {
    return '켜짐, $names';
  }

  @override
  String get syncClipboardOnNone => '켜짐, 선택한 기기 없음';

  @override
  String get syncClipboardOff => '꺼짐';

  @override
  String get syncHowTitle => '동기화 방법';

  @override
  String get syncHowBody =>
      '두 기기를 같은 Wi-Fi에 연결하고 각각 Keystow를 열어 잠금 해제하면 자동으로 동기화돼요. 데이터는 암호화되어 직접 전송되고 서버를 거치지 않아요.';

  @override
  String get syncScanToPair => '스캔해서 새 기기 페어링';

  @override
  String get syncShowMyCode => '이 휴대폰의 코드 표시';

  @override
  String syncConflictsBanner(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '항목 $n개가 양쪽 기기에서 변경되었어요',
    );
    return '$_temp0';
  }

  @override
  String get syncEmptyTitle => '컴퓨터와 동기화';

  @override
  String get syncEmptyBody =>
      '보관함과 클립보드를 같은 Wi-Fi에서 직접 동기화해요. 데이터는 암호화되어 직접 전송되고 서버를 거치지 않아요.';

  @override
  String get syncEmptyStep1 => '컴퓨터에 Keystow 설치';

  @override
  String get syncEmptyStep1Body => '컴퓨터와 휴대폰이 같은 Wi-Fi에 연결되어 있어야 해요';

  @override
  String get syncEmptyStep2Body => '컴퓨터에 QR 코드가 표시돼요';

  @override
  String get syncEmptyStep3 => '이 휴대폰으로 스캔';

  @override
  String get syncEmptyStep3Body => '다른 휴대폰과도 같은 방법으로 페어링할 수 있어요';

  @override
  String get syncUndoTitle => '첫 병합 실행 취소';

  @override
  String get syncUndoConfirm => '병합 실행 취소';

  @override
  String get syncUndoDone => '실행 취소했어요. 보관함이 병합 전 상태로 돌아갔어요';

  @override
  String get syncPausedTitle => '동기화가 일시 정지됨';

  @override
  String get syncPausedBody => '방금 백업에서 보관함을 복원했어요. 다른 기기에도 반영할지 선택하세요.';

  @override
  String get syncPausedPush => '복원한 내용으로 다른 기기 업데이트';

  @override
  String get syncPausedPushConfirm => '업데이트';

  @override
  String get syncPausedOnlyHere => '이 기기만 복원';

  @override
  String get syncPausedOnlyHereBody =>
      '모든 기기의 페어링이 해제되고 다른 기기는 그대로 유지돼요. 다시 동기화하려면 다시 페어링해야 해요.';

  @override
  String get syncPausedOnlyHereConfirm => '페어링 해제';

  @override
  String get syncProblemUnavailable =>
      '지금은 동기화할 수 없어요. Keystow를 종료했다가 다시 여세요. 그래도 안 되면 기기를 재시동하세요.';

  @override
  String get syncOpenSettings => '설정 열기';

  @override
  String get syncOpenSettingsFailed =>
      '시스템 설정을 열 수 없어요. 직접 시스템 설정을 열고 Keystow를 찾으세요';

  @override
  String get syncDeviceTitle => '기기';

  @override
  String get syncConnect => '연결';

  @override
  String get syncRename => '이름';

  @override
  String get syncRenameTitle => '이름 변경';

  @override
  String get syncRenameNote => '이 기기에서 보이는 이름만 바뀌어요.';

  @override
  String get syncVaultSwitch => '보관함 동기화';

  @override
  String get syncVaultSwitchBody => '항목, 카테고리, 아이콘, 휴지통';

  @override
  String get syncClipboardSwitch => '클립보드 동기화';

  @override
  String get syncClipboardSwitchBody => 'Keystow가 열려 있는 동안 텍스트를 주고받아요';

  @override
  String get syncLastSync => '마지막 동기화';

  @override
  String get syncLastSyncNever => '아직 동기화한 적 없음';

  @override
  String syncLastSyncCounts(int received, int sent) {
    return '변경 사항 $received개 받음, $sent개 보냄';
  }

  @override
  String get syncPairedAt => '페어링 날짜';

  @override
  String syncPairedOn(String date) {
    return '$date에 페어링';
  }

  @override
  String syncNamePaired(String name, String date) {
    return '$name($date에 페어링)';
  }

  @override
  String get syncPairedAtBody => '연결이 암호화되고 매번 기기의 신원을 확인해요';

  @override
  String get syncRemoveNote =>
      '제거하면 더 이상 동기화되지 않아요. 해당 기기에 이미 동기화된 데이터는 삭제되지 않아요.';

  @override
  String get syncRemove => '기기 제거';

  @override
  String syncRemoveTitle(String name) {
    return '$name을(를) 제거할까요?';
  }

  @override
  String get syncRemoveConfirm => '제거';

  @override
  String get syncTroubleLink => '연결이 안 되나요?';

  @override
  String syncedAt(String time) {
    return '$time 동기화됨';
  }

  @override
  String syncedAgo(String time) {
    return '$time 동기화됨';
  }

  @override
  String get syncScanTitle => '스캔해서 페어링';

  @override
  String get syncScanHint => '다른 기기의 Keystow에 표시된 QR 코드에 맞추세요';

  @override
  String get syncScanCameraDenied =>
      '스캔하려면 카메라가 필요해요. 시스템 설정에서 Keystow의 카메라 사용을 허용하세요.';

  @override
  String get syncScanCameraError =>
      '카메라를 시작하지 못했어요. 대신 이 휴대폰에 QR 코드를 표시하고 다른 휴대폰으로 스캔할 수 있어요.';

  @override
  String get syncTorch => '손전등';

  @override
  String get syncPairTitle => '페어링';

  @override
  String get syncPairConnecting => '연결 중';

  @override
  String syncPairConnectingTo(String name) {
    return '$name에 연결 중';
  }

  @override
  String get syncPairKeepOpen => '두 기기 모두에서 Keystow를 닫지 마세요.';

  @override
  String get syncPairTargetComputer => '페어링할 컴퓨터';

  @override
  String get syncPairTargetPhone => '페어링할 휴대폰';

  @override
  String get syncPairAfter => '페어링하면';

  @override
  String get syncPairMergeTitle => '두 기기의 보관함이 병합돼요';

  @override
  String get syncPairMergeBody => '이후의 변경 사항은 페어링된 모든 기기에 동기화돼요';

  @override
  String get syncPairMasterTitle => '마스터 비밀번호는 기기마다 따로 사용해요';

  @override
  String get syncPairMasterBody => '한 기기에서 변경해도 다른 기기에는 영향을 주지 않아요';

  @override
  String get syncPairSecureTitle => '모든 전송을 암호화';

  @override
  String get syncPairSecureBody => '같은 Wi-Fi에 있는 다른 사람은 아무 내용도 볼 수 없어요';

  @override
  String get syncPairSameCode => '다른 기기에도 같은 숫자가 표시되어야 해요';

  @override
  String get syncPairConfirmFace => 'Face ID로 페어링 확인';

  @override
  String get syncPairConfirmTouch => 'Touch ID로 페어링 확인';

  @override
  String get syncPairConfirmBiometric => '본인 확인 후 페어링';

  @override
  String get syncPairConfirmPassword => '마스터 비밀번호로 페어링 확인';

  @override
  String syncPairReason(String name) {
    return '$name에 보관함을 동기화하려면 본인 확인을 해 주세요';
  }

  @override
  String get syncPairNotVerified => '본인 확인이 되지 않아 페어링하지 않았어요';

  @override
  String get syncPairCodeTitle => '숫자가 일치하나요?';

  @override
  String syncPairCodeBody(String name) {
    return '$name에도 숫자 6자리가 표시돼요. 숫자가 같을 때만 계속하세요.';
  }

  @override
  String get syncPairCodeSame => '일치함, 페어링 확인';

  @override
  String get syncPairCodeDifferent => '일치하지 않음';

  @override
  String syncPairWaiting(String name) {
    return '$name의 확인을 기다리는 중';
  }

  @override
  String get syncPairWaitingBody => '해당 기기에서 확인하세요.';

  @override
  String get syncMerging => '병합 중';

  @override
  String syncMergingBody(String name) {
    return '$name의 보관함과 병합하고 있어요. 곧 끝나요. Keystow를 닫지 마세요.';
  }

  @override
  String syncDoneTitle(String name) {
    return '$name 페어링 완료';
  }

  @override
  String get syncDoneBody =>
      '이제 두 기기가 같은 Wi-Fi에 연결되어 있고 양쪽에서 Keystow가 열려 있으면 자동으로 동기화돼요. 7일 이내에는 ‘기기 및 동기화’에서 이 병합을 실행 취소할 수 있어요.';

  @override
  String get syncPairRescan => '다시 스캔';

  @override
  String get syncPairNewCode => '새 코드 받기';

  @override
  String get syncShowCodeTitle => '다른 휴대폰으로 스캔';

  @override
  String get syncShowCodeBody =>
      '다른 휴대폰에서 Keystow를 열고 ‘기기 및 동기화’로 이동해 ‘스캔해서 새 기기 페어링’을 탭하세요.';

  @override
  String syncShowCodeLeft(String time) {
    return '$time 후 만료, 한 번만 사용 가능';
  }

  @override
  String get syncShowCodeA11y => '페어링 QR 코드';

  @override
  String get syncMergeTitle => '보관함 병합';

  @override
  String syncMergeSummary(int local, String name, int remote, int total) {
    return '이 휴대폰에는 항목이 $local개, $name에는 $remote개 있어요. 병합하면 양쪽 모두 $total개가 돼요.';
  }

  @override
  String get syncMergeGainPhone => '휴대폰에 추가';

  @override
  String get syncMergeGainComputer => '컴퓨터에 추가';

  @override
  String get syncMergeGainPeer => '상대 기기에 추가';

  @override
  String get syncMergeSame => '동일, 병합';

  @override
  String get syncMergeSimilar => '중복 가능성 있음';

  @override
  String syncMergeSimilarCount(int n) {
    return '$n개, 모두 유지';
  }

  @override
  String get syncMergeRemoved => '한쪽에서 삭제한 항목';

  @override
  String get syncMergeRemovedBody =>
      '삭제를 선택한 항목은 양쪽 휴지통으로 이동해요. 30일 안에 복구할 수 있어요.';

  @override
  String get syncMergeRemovedPhone => '이 휴대폰에서 삭제함';

  @override
  String get syncMergeRemovedComputer => '이 컴퓨터에서 삭제함';

  @override
  String syncMergeRemovedPeer(String name) {
    return '$name에서 삭제함';
  }

  @override
  String get syncMergeKeep => '유지';

  @override
  String get syncMergeDiffPassword => '비밀번호 다름';

  @override
  String get syncMergeDiffWebsite => '웹 사이트 다름';

  @override
  String get syncMergeDiffUsername => '사용자 이름 다름';

  @override
  String get syncMergeSnapshot =>
      '병합하기 전에 두 기기에 각각 스냅샷을 저장해요. 7일 이내에는 실행 취소할 수 있어요.';

  @override
  String get syncMergeStart => '병합 시작';

  @override
  String get syncMergeLater => '나중에';

  @override
  String get syncClipToComputer => '컴퓨터로 보내기';

  @override
  String get syncClipToPhone => '휴대폰으로 보내기';

  @override
  String get syncClipToDevices => '다른 기기로 보내기';

  @override
  String get syncClipToHint => '보낸 다음 상대 기기에서 바로 붙여넣으세요. 30초 후 지워져요';

  @override
  String get syncClipToComputerHint => '보낸 다음 컴퓨터에서 바로 붙여넣으세요. 30초 후 지워져요';

  @override
  String get syncClipAllDevices => '온라인 상태인 모든 기기';

  @override
  String get syncClipPick => '받는 기기';

  @override
  String get syncClipPasteSend => '붙여넣고 보내기';

  @override
  String get syncClipRecent => '최근';

  @override
  String get syncClipRecentNote => '잠그면 지워져요';

  @override
  String get syncClipRecentEmpty => '아직 기록이 없어요';

  @override
  String get syncClipClear => '기록 지우기';

  @override
  String get syncClipThisPhone => '이 휴대폰';

  @override
  String get syncClipCopied => '복사됨';

  @override
  String get syncClipLimit => 'Keystow가 열려 있을 때만 주고받을 수 있어요. 휴대폰 시스템의 제한이에요.';

  @override
  String get syncClipSwitch => '클립보드 동기화';

  @override
  String get syncClipOffTitle => '컴퓨터와 휴대폰 간에 텍스트 주고받기';

  @override
  String get syncClipOffBody =>
      '컴퓨터에서 복사한 텍스트는 휴대폰에서 Keystow가 열려 있을 때 도착해요. 탭하면 복사돼요. 휴대폰에서 ‘붙여넣고 보내기’를 탭하면 컴퓨터에서 바로 붙여넣을 수 있어요.';

  @override
  String get syncClipOffPrivacy =>
      '페어링된 기기 사이에서만 암호화되어 전송되고 서버를 거치지 않아요. 다른 비밀번호 관리자가 가려진 것으로 표시한 내용은 자동으로 보내지 않아요.';

  @override
  String get syncClipChoose => '동기화할 기기';

  @override
  String get syncClipNoPeer => '텍스트를 주고받으려면 먼저 기기를 페어링하세요.';

  @override
  String get syncSendTitle => '다른 기기로 보내기';

  @override
  String get syncSendBody => '상대 기기에서 바로 붙여넣을 수 있어요. 30초 후 자동으로 지워져요.';

  @override
  String get syncSendPassword => '비밀번호';

  @override
  String get syncSendCode => '인증 코드';

  @override
  String get syncSendUsername => '사용자 이름';

  @override
  String get syncSend => '보내기';

  @override
  String syncSendTo(String name) {
    return '$name에 보내기';
  }

  @override
  String syncSendDone(String name) {
    return '$name에 보냈어요. 30초 후 지워져요';
  }

  @override
  String get syncSendNothing => '이 항목에는 보낼 수 있는 비밀번호, 인증 코드, 사용자 이름이 없어요.';

  @override
  String get syncSendNoPeer => '아직 페어링된 기기가 없어요.';

  @override
  String get syncClose => '닫기';

  @override
  String get syncTroubleComputer => '컴퓨터에 연결할 수 없어요';

  @override
  String get syncTroublePhone => '휴대폰에 연결할 수 없어요';

  @override
  String syncTroubleNotFound(String name) {
    return '$name 기기를 찾을 수 없어요';
  }

  @override
  String get syncTroubleSteps => '다음 순서대로 확인하세요:';

  @override
  String get syncTroubleWifi => '같은 Wi-Fi 사용';

  @override
  String get syncTroubleWifiBody => '방문자 네트워크는 기기 간 연결을 막는 경우가 많아요';

  @override
  String get syncTroubleOpenComputer => '컴퓨터에서 Keystow를 열고 잠금 해제하세요';

  @override
  String get syncTroubleOpenComputerBody => '컴퓨터가 잠자기 상태이면 연결할 수 없어요';

  @override
  String get syncTroubleOpenPhone => '다른 휴대폰에서 Keystow를 열고 잠금 해제하세요';

  @override
  String get syncTroubleOpenPhoneBody => '다른 앱으로 전환하면 연결이 끊겨요';

  @override
  String get syncTroublePermission => '로컬 네트워크 접근 허용';

  @override
  String get syncTroublePermissionBody => '시스템 설정에서 Keystow를 찾아 켜세요';

  @override
  String get syncTroubleRetry => '다시 찾기';

  @override
  String get syncTroubleManualComputer => '컴퓨터 주소 직접 입력';

  @override
  String get syncTroubleManualPhone => '휴대폰 주소 직접 입력';

  @override
  String syncTroubleStillNot(String name) {
    return '아직 $name 기기를 찾을 수 없어요';
  }

  @override
  String syncTroubleFound(String name) {
    return '$name에 연결됨';
  }

  @override
  String get syncAddressLabel => '주소';

  @override
  String get syncAddressHint => '예: 192.168.1.8';

  @override
  String get syncAddressBody => '해당 기기의 네트워크 설정에서 확인할 수 있어요.';

  @override
  String get syncAddressInvalid =>
      '올바른 주소가 아니에요. 192.168.1.8 또는 192.168.1.8:51234 형식으로 입력하세요';

  @override
  String get syncAddressFailed => '이 주소에 연결할 수 없어요. 확인한 다음 다시 시도하세요';

  @override
  String get syncDesktopAdd => '추가';

  @override
  String get syncDesktopIntro => '로컬 네트워크에서 직접 동기화하고 서버를 거치지 않아요.';

  @override
  String get syncDesktopThisComputer => '이 컴퓨터';

  @override
  String get syncDesktopPaired => '페어링됨';

  @override
  String get syncDesktopNearby => '근처 컴퓨터';

  @override
  String get syncDesktopNotPaired => '아직 페어링 안 됨';

  @override
  String syncDesktopItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '항목 $n개',
    );
    return '$_temp0';
  }

  @override
  String syncDesktopClipOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '켜짐, 기기 $n대',
    );
    return '$_temp0';
  }

  @override
  String get syncDesktopClipHintPhone =>
      '여기서 복사한 텍스트는 휴대폰에서 Keystow가 열려 있을 때 도착해요';

  @override
  String get syncDesktopClipHintComputer => '한 컴퓨터에서 복사하고 다른 컴퓨터에서 바로 붙여넣기';

  @override
  String get syncDesktopClipNeedsMain => '왼쪽에서 ‘클립보드 동기화’를 먼저 켜야 적용돼요';

  @override
  String get syncDesktopSelfNameNote => '다른 기기에 이 이름으로 표시돼요.';

  @override
  String get syncDesktopTroubleComputer => '다른 컴퓨터에서 Keystow를 열고 잠금 해제하세요';

  @override
  String get syncDesktopTroublePhone => '휴대폰에서 Keystow를 열고 잠금 해제하세요';

  @override
  String get syncDesktopAddPhone => '휴대폰 추가';

  @override
  String get syncDesktopAddPhoneSub => '휴대폰의 Keystow로 스캔';

  @override
  String get syncDesktopStep1 => '휴대폰에서 Keystow 열기';

  @override
  String get syncDesktopStep2 => '‘설정’에서 ‘기기 및 동기화’ 선택';

  @override
  String get syncDesktopStep3 => '‘스캔해서 새 기기 페어링’을 탭하고 QR 코드에 맞추기';

  @override
  String syncDesktopCodeLeft(String time) {
    return 'QR 코드는 $time 후에 만료되고 한 번만 사용할 수 있어요.';
  }

  @override
  String get syncDesktopCodeExpired => 'QR 코드가 만료되었어요';

  @override
  String get syncDesktopNewCode => '새 코드';

  @override
  String syncDesktopPairWith(String name) {
    return '$name 페어링';
  }

  @override
  String get syncDesktopPairWithSub => '두 컴퓨터에 같은 숫자가 표시될 때만 계속하세요';

  @override
  String syncDesktopPairCheck(String name, String different) {
    return '$name의 화면을 확인하세요. 숫자가 다르면 다른 기기가 $name 기기를 사칭하고 있는 거예요. ‘$different’을 클릭하세요.';
  }

  @override
  String get syncDesktopSameTouch => '일치함, Touch ID로 확인';

  @override
  String get syncDesktopSamePassword => '일치함, 마스터 비밀번호로 확인';

  @override
  String syncDesktopMergeSummary(
      int local, String name, int remote, int total) {
    return '이 컴퓨터에는 항목이 $local개, $name에는 $remote개 있어요. 병합하면 양쪽 모두 $total개가 돼요.';
  }

  @override
  String get syncDesktopMergeGainSelf => '이 컴퓨터에 추가';

  @override
  String get syncDesktopDoneBody =>
      '이제 두 기기가 같은 Wi-Fi에 연결되어 있고 양쪽에서 Keystow가 열려 있고 잠금 해제되어 있으면 자동으로 동기화돼요. 7일 이내에는 ‘기기’에서 이 병합을 실행 취소할 수 있어요.';

  @override
  String get syncDesktopRetry => '다시 시도';

  @override
  String get syncDesktopClipSub => '한 기기에서 복사하고 다른 기기에서 붙여넣기';

  @override
  String get syncDesktopClipMainHint =>
      '컴퓨터끼리는 자동으로, 휴대폰은 Keystow가 열려 있을 때 주고받아요';

  @override
  String get syncDesktopClipSkip => '가려진 내용 건너뛰기';

  @override
  String get syncDesktopClipSkipHint =>
      '가려진 것으로 표시된 내용만 건너뛰어요. 표시하지 않는 비밀번호 관리자도 있어서, 거기서 복사한 비밀번호는 그대로 전송돼요.';

  @override
  String get syncDesktopClipFooter => '텍스트만 동기화해요. 기록은 메모리에만 최대 20개까지 보관돼요.';

  @override
  String get syncDesktopClipBlocked => '시스템이 Keystow의 클립보드 접근을 차단하고 있어요';

  @override
  String get syncDesktopClipBlockedBody =>
      '‘시스템 설정 › 개인정보 보호 및 보안 › 다른 앱에서 붙여넣기’에서 Keystow를 ‘허용’으로 설정하세요.';

  @override
  String syncDesktopClipNoDevice(String toggle) {
    return '아직 사용 중인 기기가 없어요. 페어링된 기기를 선택하고 ‘$toggle’를 켜세요.';
  }

  @override
  String get syncDesktopOpenSettings => '시스템 설정 열기';

  @override
  String get syncDesktopConflictTitle => '양쪽에서 변경됨';

  @override
  String get syncDesktopConflictSub => '양쪽 기기에서 변경됨';

  @override
  String get syncDesktopConflictSubLong => '연결이 끊긴 동안 양쪽 기기에서 이 항목을 변경했어요';

  @override
  String get syncDesktopConflictIntro => '지금은 더 나중 버전을 사용하고 있어요. 다른 부분만 표시돼요:';

  @override
  String syncDesktopConflictCurrent(String time) {
    return '$time, 사용 중';
  }

  @override
  String get syncDesktopConflictKeep => '이 버전 계속 사용';

  @override
  String get syncDesktopConflictUse => '이 버전 사용';

  @override
  String get syncDesktopConflictBoth => '둘 다 유지';

  @override
  String get syncDesktopConflictNotePassword => '선택하지 않은 비밀번호는 비밀번호 기록에 보관돼요.';

  @override
  String syncDesktopConflictNoteOther(String both) {
    return '선택하지 않은 버전은 삭제돼요. 둘 다 필요하면 ‘$both’를 선택하세요.';
  }

  @override
  String get syncDesktopConflictEmpty => '비어 있음';

  @override
  String get syncDesktopConflictDone => '모두 처리했어요';

  @override
  String get syncDesktopConflictDoneBody => '양쪽 기기에서 변경된 항목이 없어요.';

  @override
  String get syncDesktopConflictOtherField => '기타 내용';

  @override
  String get shellMenuAbout => 'Keystow에 관하여';

  @override
  String get shellMenuSettings => '설정…';

  @override
  String get shellMenuServices => '서비스';

  @override
  String get shellMenuHide => 'Keystow 가리기';

  @override
  String get shellMenuHideOthers => '기타 가리기';

  @override
  String get shellMenuShowAll => '모두 보기';

  @override
  String get shellMenuQuit => 'Keystow 종료';

  @override
  String get shellMenuFile => '파일';

  @override
  String get shellMenuLock => '보관함 잠그기';

  @override
  String get shellMenuCloseWindow => '윈도우 닫기';

  @override
  String get shellMenuEdit => '편집';

  @override
  String get shellMenuUndo => '실행 취소';

  @override
  String get shellMenuRedo => '실행 복귀';

  @override
  String get shellMenuCut => '오려두기';

  @override
  String get shellMenuCopy => '복사하기';

  @override
  String get shellMenuPaste => '붙여넣기';

  @override
  String get shellMenuSelectAll => '전체 선택';

  @override
  String get shellMenuFind => '찾기';

  @override
  String get shellMenuView => '보기';

  @override
  String get shellMenuFullScreen => '전체 화면 시작/종료';

  @override
  String get shellMenuWindow => '윈도우';

  @override
  String get shellMenuMinimize => '최소화';

  @override
  String get shellMenuZoom => '확대/축소';

  @override
  String get shellMenuBringAllToFront => '모두 앞으로 가져오기';

  @override
  String get shellOpenMain => '메인 윈도우 열기';

  @override
  String shellHotkeyHint(String keys) {
    return '$keys 눌러서 열기';
  }

  @override
  String get shellOpenItem => '열기';

  @override
  String get shellLocked => '보관함이 잠겨 있어요';

  @override
  String get shellUnlockTouchId => 'Touch ID로 잠금 해제';

  @override
  String get shellPasswordOr => '또는 마스터 비밀번호 입력';

  @override
  String get shellSetup => '아직 보관함이 없어요. 메인 윈도우에서 만드세요.';

  @override
  String get shellEmpty => '아직 항목이 없어요';

  @override
  String shellCopied(String label) {
    return '$label 복사됨. 30초 후 지워져요.';
  }

  @override
  String shellMissing(String label) {
    return '이 항목에는 $label 정보가 없어요';
  }

  @override
  String shellSynced(String name) {
    return '$name 동기화됨';
  }

  @override
  String get desktopSyncOk => '동기화됨';

  @override
  String get desktopSyncBusy => '동기화 중';

  @override
  String get desktopSyncAttention => '확인 필요';

  @override
  String get desktopSyncOffline => '연결 안 됨';

  @override
  String get desktopSendButton => '기기로 보내기';

  @override
  String get desktopTotpFromImage => '이미지에서 읽기';

  @override
  String get desktopTotpNoCode => '이 이미지에서 인증 코드 QR 코드를 찾지 못했어요';

  @override
  String get desktopClipboardA11y => '클립보드';

  @override
  String desktopClipboardOnlineA11y(String name) {
    return '클립보드, $name에 연결됨';
  }

  @override
  String get syncDesktopConflictKeepShort => '계속 사용';

  @override
  String get syncDesktopConflictIconDiff => '다른 버전과 달라요';

  @override
  String syncUndoUntil(String date) {
    return '$date까지 실행 취소할 수 있어요';
  }

  @override
  String get desktopEntryHint => '이미 휴대폰에서 사용 중인가요? 휴대폰에서 바로 동기화하세요.';

  @override
  String get desktopEntryFromDevice => '다른 기기에서 동기화';

  @override
  String get desktopEntryNew => '새 보관함 만들기';

  @override
  String get desktopSetupForSync => '먼저 이 컴퓨터의 마스터 비밀번호를 설정하세요. 휴대폰과 달라도 돼요.';

  @override
  String get desktopUnlockTouchId => 'Touch ID로 잠금 해제';

  @override
  String get desktopOrMasterPassword => '또는 마스터 비밀번호 입력';

  @override
  String get desktopLockSyncNote =>
      '잠겨 있는 동안 보관함 동기화가 일시 정지되고, 잠금 해제하면 자동으로 이어져요.';

  @override
  String get desktopGenNewItem => '이걸로 새 항목 만들기';

  @override
  String desktopGenAnother(String key) {
    return '다시 생성($key)';
  }

  @override
  String get desktopSectionBackup => '백업';

  @override
  String get desktopOnlyHere => '이 컴퓨터에만 적용되고 동기화되지 않아요.';

  @override
  String get desktopWindow => '윈도우';

  @override
  String get desktopOpenAtLogin => '로그인 시 열기';

  @override
  String get desktopOpenAtLoginDetail => '윈도우를 열지 않고 메뉴 막대에서 실행돼요';

  @override
  String get desktopMenuBar => '메뉴 막대에 표시';

  @override
  String get desktopMenuBarDetail => '끄면 윈도우를 닫을 때 앱이 종료되고 클립보드와 보관함 동기화도 중단돼요';

  @override
  String get desktopHotkey => '빠른 패널 단축키';

  @override
  String get desktopHotkeyDetail => '어느 앱에서나 사용할 수 있어요';

  @override
  String get desktopHotkeyTaken => '다른 앱에서 이 단축키를 사용하고 있어요. 다른 단축키를 선택하세요.';

  @override
  String get desktopHotkeyNone => '설정 안 됨';

  @override
  String get desktopHotkeyPress => '새 단축키를 누르세요. ⌘, ⌥, ⌃ 중 하나를 포함해야 해요.';

  @override
  String get desktopHotkeyClear => '단축키 사용 안 함';

  @override
  String get desktopCloseAfterCopy => '복사 후 빠른 패널 닫기';

  @override
  String get desktopAutoLockDetail => '이 시간 동안 사용하지 않으면 잠겨요';

  @override
  String get desktopSleepLock => '컴퓨터가 잠자거나 화면이 잠기면 잠금';

  @override
  String get desktopSleepLockDetail => '항상 켜져 있으며 끌 수 없어요';

  @override
  String get desktopTouchIdUnlock => 'Touch ID 잠금 해제';

  @override
  String get desktopChangePwdDetail => '다른 기기의 마스터 비밀번호는 그대로 유지돼요';

  @override
  String get desktopScreenCaptureDetail =>
      '끄면 Keystow 윈도우가 스크린샷이나 화면 기록에 담기지 않아요';

  @override
  String get desktopClipClear => '클립보드 자동 지우기';

  @override
  String get desktopClipClearDetail => '비밀번호나 인증 코드를 복사한 후';

  @override
  String get desktopBackupNote =>
      '동기화는 백업을 대신할 수 없어요. 삭제한 항목은 다른 기기에서도 사라지지만 백업이 있으면 되찾을 수 있어요.';

  @override
  String get desktopBackupChange => '변경';

  @override
  String desktopBackedUpAt(String time) {
    return '$time 백업됨';
  }

  @override
  String get desktopCropHint => '드래그해서 이동하고, 스크롤하거나 두 손가락으로 확대 및 축소하세요.';

  @override
  String desktopBackedUpAgo(String time) {
    return '$time 백업됨';
  }

  @override
  String get syncDesktopScannedSub => '방금 QR 코드를 스캔했어요';

  @override
  String syncDesktopScannedBody(String name) {
    return '‘$name’이(가) 내 기기일 때만 계속하세요. 직접 스캔한 것이 아니라면 ‘취소’를 클릭하세요.';
  }

  @override
  String get syncDesktopPairAfter =>
      '확인하면 두 기기의 보관함이 병합돼요. 마스터 비밀번호는 기기마다 그대로 유지돼요.';

  @override
  String get syncEmptyStep2 => '‘기기’를 열고 ‘추가’ 클릭';

  @override
  String get syncUndoConfirmBody =>
      '이 기기의 보관함이 병합 전 상태로 돌아가고 상대 기기에서 온 항목은 제거돼요. 병합 후 여기에서 추가하거나 변경한 항목은 유지돼요.\n\n이 기기의 페어링이 모두 해제돼요. 다른 기기는 영향을 받지 않으므로 그 기기에서 따로 실행 취소해야 해요.';

  @override
  String get syncPausedPushBody =>
      '다른 기기의 내용이 이번에 복원한 내용으로 바뀌어요. 아직 동기화되지 않은 변경 사항이 있으면 두 버전을 모두 유지해 선택할 수 있게 해요.';

  @override
  String get navDevices => '기기';

  @override
  String get shellTotpFromClipboard => '클립보드 이미지 읽기';

  @override
  String get shellClipboardNoImage => '클립보드에 이미지가 없어요';

  @override
  String get desktopTotpHint => '스캔하거나 키 입력';

  @override
  String get restoreNoVaultBody =>
      '복원하려면 복원할 보관함이 있어야 해요. 먼저 마스터 비밀번호를 설정한 다음 백업을 선택하세요.\n\n복원할 때는 백업을 만들 때 사용한 마스터 비밀번호를 입력해야 해요. 새 보관함에는 같은 마스터 비밀번호를 써도 되고 새 비밀번호를 써도 돼요.';

  @override
  String settingsImportSuccessInTrash(int n) {
    return '(휴지통에 $n개)';
  }

  @override
  String get syncErrKeyringTitle => '시스템 키링을 사용할 수 없어요';

  @override
  String get syncErrKeyringBody =>
      'Keystow는 페어링 키를 시스템 키링(GNOME 키링 또는 KWallet)에 저장해요. 키링을 잠금 해제하거나, 시스템에 없으면 설치한 다음 다시 시도하세요. 보관함은 변경되지 않았어요.';

  @override
  String get syncTroubleFirewall => 'Keystow의 네트워크 연결 허용';

  @override
  String get syncTroubleFirewallBody => '이 컴퓨터의 네트워크 보안 설정이 연결을 막고 있을 수 있어요';

  @override
  String get vaultErrorAlreadyExists =>
      '이 기기에 이미 보관함이 있어요. 그 보관함의 마스터 비밀번호를 입력하세요';

  @override
  String get vaultErrorBiometricsChanged =>
      '이 기기에 등록된 생체 정보가 변경되어 생체 인증 잠금 해제를 껐어요. 마스터 비밀번호로 잠금을 해제한 다음 설정에서 다시 켜세요';

  @override
  String get syncDesktopClipWaylandHint =>
      '이 컴퓨터에서 복사한 텍스트는 Keystow로 돌아와야 전송돼요. 받은 텍스트는 클립보드에 자동으로 들어가요';

  @override
  String get settingsImportUntitled => '제목 없음';

  @override
  String get settingsBannerBackupDirLost =>
      '⚠ 백업 폴더를 열 수 없어 최근 변경 사항이 백업되지 않고 있어요. 외장 드라이브에 있다면 드라이브를 연결하세요. 아니면 백업 폴더를 다시 선택하세요.';

  @override
  String syncSendOffHere(String name, String toggle) {
    return '보내지 못했어요. 이 기기에서 $name 기기를 선택하고 ‘$toggle’를 켜세요. 상대 기기에서도 켜야 해요.';
  }

  @override
  String syncSendOffThere(String name, String toggle) {
    return '보내지 못했어요. $name 기기에서 ‘$toggle’가 꺼져 있거나 화면이 잠겨 있어요. $name 기기의 Keystow에서 이 기기를 선택하고 ‘$toggle’를 켜세요.';
  }

  @override
  String syncSendPeerLocked(String name) {
    return '보내지 못했어요. $name 기기가 잠겨 있어요. 잠금을 해제한 뒤 다시 보내세요.';
  }

  @override
  String syncSendPartly(String names, String toggle) {
    return '다음 기기에는 보내지 못했어요: $names. 온라인 상태인지, ‘$toggle’가 켜져 있는지 확인하세요.';
  }

  @override
  String get syncMergeDiffOther => '다른 내용이 다름';

  @override
  String get syncConflictChanged => '이 항목이 방금 다시 변경되었어요. 새 내용을 확인한 뒤 선택하세요.';
}
