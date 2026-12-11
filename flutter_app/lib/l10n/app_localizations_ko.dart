// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get browserLink => '브라우저 연결';

  @override
  String get browserHint => '이번 세션에서 Chrome 또는 Edge를 연결합니다.';

  @override
  String get browserHelp =>
      '연결을 켠 뒤 확장 프로그램에 페어링 코드를 붙여 넣으세요. 이 코드는 해당 사이트의 로그인 정보에 접근할 수 있으므로 공유하지 마세요. 금고를 잠그거나 15분이 지나면 연결이 종료됩니다.';

  @override
  String get pairCode => '세션 페어링 코드';

  @override
  String get copyPairCode => '페어링 코드 복사';

  @override
  String get browserStart => '연결 켜기';

  @override
  String get browserStop => '연결 끊기';

  @override
  String get useNewMaster => '변경을 완료했습니다. 새 마스터 비밀번호로 잠금을 해제하세요.';

  @override
  String get useOriginalMaster => '변경을 완료하지 못했습니다. 기존 마스터 비밀번호를 사용하세요.';

  @override
  String get recoverLocalCopy => '입력한 비밀번호로 로컬 사본 복원';

  @override
  String get recoverLocalWarning =>
      '최근 변경 사항이 없을 수 있습니다. 확인되면 사본을 복원하고 현재 암호화 파일은 별도로 보관합니다.';

  @override
  String get amountFormat => '천 단위 구분 기호 없이 금액을 입력하세요. 예: 9.99';

  @override
  String get clearDate => '날짜 지우기';

  @override
  String get appName => '로컬 계정 관리자';

  @override
  String get vaultTag => '오프라인 암호화 보관함';

  @override
  String get language => '표시 언어';

  @override
  String get system => '시스템 기본값';

  @override
  String get overview => '개요';

  @override
  String get search => '검색';

  @override
  String get security => '보안 및 백업';

  @override
  String get accounts => '로그인 정보';

  @override
  String get account => '로그인';

  @override
  String get cards => '은행 카드';

  @override
  String get card => '카드';

  @override
  String get subscriptions => 'AI 구독';

  @override
  String get subscription => '구독';

  @override
  String get servers => 'VPS 서버';

  @override
  String get server => 'VPS';

  @override
  String get reminders => '알림 및 반복 일정';

  @override
  String get reminder => '알림';

  @override
  String createKind(String kind) {
    return '새 항목 · $kind';
  }

  @override
  String editKind(String kind) {
    return '편집 · $kind';
  }

  @override
  String deleteKind(String kind) {
    return '삭제 · $kind';
  }

  @override
  String emptyKind(String kind) {
    return '$kind에 아직 항목이 없습니다';
  }

  @override
  String noKind(String kind) {
    return '$kind에 일치하는 항목이 없습니다';
  }

  @override
  String get addHint => '＋ 버튼으로 항목을 추가하세요.';

  @override
  String findKind(String kind) {
    return '$kind 검색';
  }

  @override
  String groupCount(String kind, int n) {
    return '$kind ($n)';
  }

  @override
  String created(String kind) {
    return '생성됨: $kind';
  }

  @override
  String saved(String kind) {
    return '저장됨: $kind';
  }

  @override
  String synced(String result) {
    return '$result. 앱 내 갱신 알림도 반영했습니다.';
  }

  @override
  String moveTrash(String name) {
    return '‘$name’을 휴지통으로 옮길까요? 보안 및 백업에서 복원할 수 있습니다.';
  }

  @override
  String get trashMoved => '휴지통으로 옮겼습니다';

  @override
  String get favorite => '즐겨찾기';

  @override
  String get unfavorite => '즐겨찾기 해제';

  @override
  String get complete => '완료 후 다음 일정으로';

  @override
  String get more => '기타 작업';

  @override
  String get details => '상세 보기';

  @override
  String get edit => '편집';

  @override
  String get delete => '삭제';

  @override
  String get cancel => '취소';

  @override
  String get close => '닫기';

  @override
  String get save => '저장';

  @override
  String get saving => '저장 중…';

  @override
  String get ok => '확인';

  @override
  String get reminderUpdated => '알림을 업데이트했습니다';

  @override
  String get overdue => '기한 경과';

  @override
  String get dueToday => '오늘 마감';

  @override
  String get weekAhead => '향후 7일';

  @override
  String get renewMonth => '30일 내 갱신';

  @override
  String get recordCounts => '항목 현황';

  @override
  String get upcoming => '다가오는 일정';

  @override
  String get noOpen => '대기 중인 알림이 없습니다';

  @override
  String daysLate(String date, int n) {
    return '$date · $n일 지남';
  }

  @override
  String todayDate(String date) {
    return '$date · 오늘 마감';
  }

  @override
  String daysUntil(String date, int n) {
    return '$date · $n일 후';
  }

  @override
  String get anySearch => '로그인, 카드, 구독, 서버, 알림 검색';

  @override
  String get searchHint => '모든 종류의 항목을 검색합니다. 비밀 필드는 제외됩니다.';

  @override
  String get noResults => '일치하는 항목이 없습니다';

  @override
  String get clearSearch => '검색 지우기';

  @override
  String get setup => '로컬 보관함 만들기';

  @override
  String get unlockTitle => '보관함 잠금 해제';

  @override
  String get localOnly => '데이터는 이 기기에만 저장되며 마스터 비밀번호로 암호화됩니다.';

  @override
  String get master => '마스터 비밀번호';

  @override
  String get passHint => '인쇄 가능한 ASCII 문자 8자 이상(12자 이상 권장)';

  @override
  String get pasteOriginal => '기존 비밀번호를 붙여넣을 수 있습니다';

  @override
  String get confirmMaster => '마스터 비밀번호 확인';

  @override
  String get working => '처리 중…';

  @override
  String get createEnter => '만들고 열기';

  @override
  String get unlock => '잠금 해제';

  @override
  String get restoreBackup => '암호화된 백업에서 복원';

  @override
  String get lostWarning => '마스터 비밀번호는 재설정할 수 없습니다. 긴 비밀번호를 사용하고 정기적으로 백업하세요.';

  @override
  String get backupPassDialog => '백업 비밀번호 입력';

  @override
  String get backupPass => '백업 비밀번호';

  @override
  String get chooseBackup => '암호화된 백업 선택';

  @override
  String get restore => '복원';

  @override
  String get lock => '지금 잠그기';

  @override
  String get tools => '보안 도구';

  @override
  String get audit => '비밀번호 점검';

  @override
  String get auditHint => '기기에서 취약하거나 재사용된 비밀번호 찾기';

  @override
  String get trash => '휴지통';

  @override
  String get trashHint => '삭제한 항목 복원';

  @override
  String get changeMaster => '마스터 비밀번호 변경';

  @override
  String get changeHint => '잠금 해제 비밀번호 변경. 분실 시 재설정할 수 없습니다.';

  @override
  String get encryptedBackup => '암호화 백업';

  @override
  String get exportBackup => '암호화 백업 내보내기';

  @override
  String get exportHint => '원하는 위치에 암호화된 사본 저장';

  @override
  String get importBackup => '백업 가져오기';

  @override
  String get importHint => '백업 비밀번호로 열고 병합 또는 교체 선택';

  @override
  String get storage => '저장 위치';

  @override
  String get fileOnDevice => '이 기기의 암호화 파일';

  @override
  String get licenses => '외부 라이선스';

  @override
  String get licenseHint => '글꼴, 프레임워크 및 패키지 라이선스';

  @override
  String get session => '보관함 세션';

  @override
  String get unlocked => '잠금 해제됨';

  @override
  String get minutes => '분';

  @override
  String get idleLock => '미사용 시 자동 잠금';

  @override
  String get exportCancelled => '내보내기가 취소되었습니다';

  @override
  String get exported => '암호화 백업을 내보냈습니다';

  @override
  String get imported => '백업을 가져왔습니다';

  @override
  String get passwordChanged => '마스터 비밀번호가 변경되었습니다';

  @override
  String get importTitle => '암호화 백업 가져오기';

  @override
  String get merge => '병합';

  @override
  String get mergeHint => '항목별로 최신 버전 유지';

  @override
  String get replace => '교체';

  @override
  String get replaceHint => '현재 항목을 백업 내용으로 교체';

  @override
  String get importAction => '가져오기';

  @override
  String get currentMaster => '현재 마스터 비밀번호';

  @override
  String get newMaster => '새 마스터 비밀번호';

  @override
  String get confirmNew => '새 비밀번호 확인';

  @override
  String get change => '변경';

  @override
  String get newShort => '새 비밀번호를 8자 이상 입력하세요.';

  @override
  String get newMismatch => '새 비밀번호가 서로 다릅니다.';

  @override
  String get mismatch => '마스터 비밀번호가 서로 다릅니다.';

  @override
  String get noPasswords => '점검할 비밀번호가 없습니다';

  @override
  String auditCounts(int total, int weak, int reused) {
    return '점검 $total개 · 취약 $weak개 · 재사용 $reused개';
  }

  @override
  String get auditScope =>
      '이 기기에서 로그인·SSH 비밀번호와 키 암호를 점검합니다. 유출 데이터베이스는 조회하지 않습니다.';

  @override
  String get auditAdvice => '먼저 해당 서비스에서 변경한 다음 여기에서 갱신하세요.';

  @override
  String get weak => '취약';

  @override
  String get reused => '재사용';

  @override
  String get editRecord => '항목 편집';

  @override
  String get trashEmpty => '휴지통이 비어 있습니다';

  @override
  String deletedCount(int n) {
    return '삭제된 항목 $n개';
  }

  @override
  String get trashDetail => '삭제된 항목은 암호화된 상태로 남습니다. 복원해도 해제된 알림 연결은 복구되지 않습니다.';

  @override
  String deletedOn(String kind, String date) {
    return '$kind · $date 삭제';
  }

  @override
  String get unknownDate => '날짜 알 수 없음';

  @override
  String get restored => '원래 분류로 복원했습니다';

  @override
  String get name => '이름';

  @override
  String get bank => '은행';

  @override
  String get type => '유형';

  @override
  String get lastFour => '끝 네 자리';

  @override
  String get cardNumber => '카드 번호';

  @override
  String get expiry => '만료일';

  @override
  String get billingAddress => '청구지 주소';

  @override
  String get notes => '메모';

  @override
  String get user => '사용자 이름';

  @override
  String get url => '웹사이트';

  @override
  String get category => '분류';

  @override
  String get password => '비밀번호';

  @override
  String get totpSecret => '인증 키';

  @override
  String get service => '서비스 이름';

  @override
  String get plan => '요금제';

  @override
  String get cost => '요금';

  @override
  String get currency => '통화';

  @override
  String get billingCycle => '청구 주기';

  @override
  String get renewalDate => '갱신일';

  @override
  String get payment => '결제 방법';

  @override
  String get hintAccount => '계정 힌트';

  @override
  String get status => '상태';

  @override
  String get syncRenewal => '저장할 때 갱신 알림 생성 또는 업데이트';

  @override
  String get provider => '제공업체';

  @override
  String get region => '지역';

  @override
  String get ip => 'IP 주소';

  @override
  String get port => 'SSH 포트';

  @override
  String get sshPassword => 'SSH 비밀번호';

  @override
  String get privateKey => 'SSH 개인 키';

  @override
  String get passphrase => '개인 키 암호';

  @override
  String get title => '제목';

  @override
  String get description => '설명';

  @override
  String get dueDate => '마감일';

  @override
  String get repeat => '반복';

  @override
  String get interval => '반복 간격';

  @override
  String get linked => '연결된 항목';

  @override
  String get unnamed => '이름 없음';

  @override
  String get debit => '직불카드';

  @override
  String get credit => '신용카드';

  @override
  String get prepaid => '선불카드';

  @override
  String get other => '기타';

  @override
  String get bankTransfer => '계좌 이체';

  @override
  String get balance => '계정 잔액';

  @override
  String get giftCard => '기프트 카드';

  @override
  String get alipay => '알리페이';

  @override
  String get weChatPay => '위챗페이';

  @override
  String get free => '무료';

  @override
  String get personal => '개인';

  @override
  String get pro => '프로';

  @override
  String get team => '팀';

  @override
  String get enterprise => '기업';

  @override
  String get metered => '종량제';

  @override
  String get active => '사용 중';

  @override
  String get paused => '일시 중지';

  @override
  String get cancelled => '취소됨';

  @override
  String get running => '실행 중';

  @override
  String get stopped => '중지됨';

  @override
  String get retired => '운영 종료';

  @override
  String get openStatus => '대기 중';

  @override
  String get done => '완료';

  @override
  String get oneOff => '일회성';

  @override
  String get noRepeat => '반복 안 함';

  @override
  String get daily => '매일';

  @override
  String get weekly => '매주';

  @override
  String get monthly => '매월';

  @override
  String get quarterly => '분기별';

  @override
  String get halfYear => '반기별';

  @override
  String get yearly => '매년';

  @override
  String get customDays => '일수 지정';

  @override
  String everyDays(int n) {
    return '$n일마다';
  }

  @override
  String everyWeeks(int n) {
    return '$n주마다';
  }

  @override
  String everyMonths(int n) {
    return '$n개월마다';
  }

  @override
  String everyYears(int n) {
    return '$n년마다';
  }

  @override
  String get exampleCard => '예: 급여 카드';

  @override
  String get exampleCategory => '예: 업무, AI, 이메일';

  @override
  String get exampleInterval => '2주마다 반복하려면 2 입력';

  @override
  String get otherManual => '기타(직접 입력)';

  @override
  String get chooseOrType => '선택하거나 직접 입력';

  @override
  String chooseField(String field) {
    return '선택: $field';
  }

  @override
  String get keepReminder => '끄면 기존 알림은 유지됩니다.';

  @override
  String get pickRenewalFirst => '갱신일을 먼저 선택하세요.';

  @override
  String get inAppOnly => '앱 내에서만 표시되며 종료 후에는 알림이 없습니다.';

  @override
  String get unknownRule => '기존 규칙은 유지됩니다. 다음 일정으로 넘기려면 지원되는 규칙을 선택하세요.';

  @override
  String originalValue(String value) {
    return '기존 값: $value';
  }

  @override
  String get dateHint => '앱 내 알림입니다. 종료 후에는 알리지 않습니다.';

  @override
  String get chooseDate => '날짜 선택';

  @override
  String get billingHint => '사용자 지정 주기는 갱신일에 한 번만 알립니다.';

  @override
  String get statusHint => '대기 중인 알림만 개요에 표시됩니다.';

  @override
  String get noLink => '연결 안 함';

  @override
  String get keepLink => '기존 연결 유지(항목 없음)';

  @override
  String get linkHint => '연결은 선택 사항입니다. 자세한 내용은 설명에 적으세요.';

  @override
  String get requiredField => '필수';

  @override
  String get needDate => '갱신일을 선택하세요';

  @override
  String get invalidTotp => 'Base32 키 또는 올바른 otpauth://totp 링크를 입력하세요.';

  @override
  String get needNumber => '숫자를 입력하세요';

  @override
  String get positiveInterval => '양의 정수를 입력하세요.';

  @override
  String get invalidDate => '날짜가 올바르지 않습니다';

  @override
  String get noDetail => '표시할 내용이 없습니다';

  @override
  String get lastCompleted => '마지막 완료';

  @override
  String get createdAt => '생성일';

  @override
  String get updatedAt => '수정일';

  @override
  String get show => '표시';

  @override
  String get hide => '숨기기';

  @override
  String get showPassword => '비밀번호 표시';

  @override
  String get hidePassword => '비밀번호 숨기기';

  @override
  String get copy => '복사';

  @override
  String get copied => '복사됨';

  @override
  String get copiedSecret => '복사했습니다. 90초 후 삭제를 시도합니다';

  @override
  String get copyFailed => '복사하지 못했습니다. 다시 시도하세요.';

  @override
  String get generator => '비밀번호 생성기';

  @override
  String get generated => '생성된 비밀번호';

  @override
  String get regenerate => '다시 생성';

  @override
  String length(int n) {
    return '길이: $n';
  }

  @override
  String get digits => '숫자 포함';

  @override
  String get symbols => '기호 포함';

  @override
  String get excludeSimilar => '혼동하기 쉬운 문자 제외';

  @override
  String get similarHint => 'I, l, 1, L, o, 0, O 제외';

  @override
  String get usePassword => '이 비밀번호 사용';

  @override
  String get veryWeak => '매우 취약';

  @override
  String get weakGrade => '취약';

  @override
  String get medium => '보통';

  @override
  String get strong => '강함';

  @override
  String get veryStrong => '매우 강함';

  @override
  String get totpInvalid =>
      '코드를 생성할 수 없습니다. 키 또는 otpauth 링크를 확인하세요. 원본은 유지됩니다.';

  @override
  String get totp => '인증 코드';

  @override
  String get showCode => '코드 표시';

  @override
  String get hideCode => '코드 숨기기';

  @override
  String get copyCode => '코드 복사';

  @override
  String get basics => '기본';

  @override
  String get secrets => '보안';

  @override
  String get billing => '청구';

  @override
  String get schedule => '일정';

  @override
  String get extras => '추가';

  @override
  String renewTitle(String name) {
    return '$name 갱신';
  }

  @override
  String get autoRenew => '자동 생성된 갱신 알림';

  @override
  String get noSession => '먼저 잠금을 해제하세요.';

  @override
  String get alreadyExists => '이미 보관함이 있습니다. 먼저 잠금을 해제하세요.';

  @override
  String get conflict => '항목이 변경되었습니다. 다시 여세요.';

  @override
  String get reminderChanged => '알림이 변경되었습니다. 새 마감일을 확인하세요.';

  @override
  String get lockedAgain => '보관함이 잠겼습니다. 다시 해제하세요.';

  @override
  String get shortPassword => '마스터 비밀번호는 8자 이상이어야 합니다.';

  @override
  String get asciiPassword => '새 비밀번호는 인쇄 가능한 ASCII 문자만 사용할 수 있습니다.';

  @override
  String get renewalFirst => '갱신 알림을 설정하기 전에 날짜를 선택하세요.';

  @override
  String get unsupportedRule => '완료하기 전에 지원되는 반복 규칙을 선택하세요.';

  @override
  String get badPassword => '비밀번호가 틀렸거나 백업이 손상되었습니다.';

  @override
  String get badFile => '보관함 또는 백업 형식이 올바르지 않습니다.';

  @override
  String get ioError => '파일에 접근할 수 없습니다. 저장 공간, 권한, 열린 창을 확인하세요.';

  @override
  String get retry => '다시 시도하세요. 문제가 지속되면 보관함과 백업을 보존하세요.';

  @override
  String get badCrypto => '암호화 설정이 잘못되었거나 지원되지 않습니다.';

  @override
  String get noRecovery => '보관함이 손상되었고 사용 가능한 로컬 사본이 없습니다.';

  @override
  String get otherWindow => '다른 창에서 변경했습니다. 잠근 후 다시 해제하세요.';

  @override
  String get inTrash => '먼저 휴지통에서 복원하세요.';

  @override
  String get notInTrash => '이 항목은 더 이상 휴지통에 없습니다.';

  @override
  String get recentEntries => '최근 변경';

  @override
  String get starredEntries => '즐겨찾기';

  @override
  String get noStarred => '항목의 별을 눌러 여기에 고정하세요.';
}
