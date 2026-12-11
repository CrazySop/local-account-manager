// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get browserLink => 'ブラウザー接続';

  @override
  String get browserHint => 'このセッションで Chrome または Edge をペアリングします。';

  @override
  String get browserHelp =>
      '接続を有効にして、専用の拡張機能にペアリングコードを貼り付けてください。このコードで該当サイトのログイン情報にアクセスできます。共有しないでください。保管庫をロックするか、15 分経過すると切断されます。';

  @override
  String get pairCode => 'このセッションのペアリングコード';

  @override
  String get copyPairCode => 'ペアリングコードをコピー';

  @override
  String get browserStart => '接続を有効にする';

  @override
  String get browserStop => '切断';

  @override
  String get useNewMaster => '変更が完了しました。新しいマスターパスワードで解除してください。';

  @override
  String get useOriginalMaster => '変更は完了していません。元のマスターパスワードで解除してください。';

  @override
  String get recoverLocalCopy => '入力したパスワードでローカルコピーを復元';

  @override
  String get recoverLocalWarning =>
      '直近の変更が含まれていない場合があります。認証後にコピーを復元し、現在の暗号化ファイルは別に保存します。';

  @override
  String get amountFormat => '桁区切りを使わずに金額を入力してください（例：9.99）。';

  @override
  String get clearDate => '日付をクリア';

  @override
  String get appName => 'ローカルアカウント管理';

  @override
  String get vaultTag => 'オフライン暗号化保管庫';

  @override
  String get language => '表示言語';

  @override
  String get system => 'システムに合わせる';

  @override
  String get overview => '概要';

  @override
  String get search => '検索';

  @override
  String get security => 'セキュリティとバックアップ';

  @override
  String get accounts => 'ログイン情報';

  @override
  String get account => 'ログイン';

  @override
  String get cards => '銀行カード';

  @override
  String get card => 'カード';

  @override
  String get subscriptions => 'AI サブスクリプション';

  @override
  String get subscription => 'サブスク';

  @override
  String get servers => 'VPS サーバー';

  @override
  String get server => 'VPS';

  @override
  String get reminders => 'リマインダー';

  @override
  String get reminder => 'リマインダー';

  @override
  String createKind(String kind) {
    return '新規：$kind';
  }

  @override
  String editKind(String kind) {
    return '編集：$kind';
  }

  @override
  String deleteKind(String kind) {
    return '削除：$kind';
  }

  @override
  String emptyKind(String kind) {
    return '$kindに項目はありません';
  }

  @override
  String noKind(String kind) {
    return '$kindに一致する項目はありません';
  }

  @override
  String get addHint => '＋で項目を追加できます。';

  @override
  String findKind(String kind) {
    return '$kindを検索';
  }

  @override
  String groupCount(String kind, int n) {
    return '$kind（$n）';
  }

  @override
  String created(String kind) {
    return '作成しました：$kind';
  }

  @override
  String saved(String kind) {
    return '保存しました：$kind';
  }

  @override
  String synced(String result) {
    return '$result。更新リマインダーも反映しました。';
  }

  @override
  String moveTrash(String name) {
    return '「$name」をごみ箱に移しますか？後で復元できます。';
  }

  @override
  String get trashMoved => 'ごみ箱に移しました';

  @override
  String get favorite => 'お気に入り';

  @override
  String get unfavorite => 'お気に入りを解除';

  @override
  String get complete => '完了して次回へ';

  @override
  String get more => 'その他の操作';

  @override
  String get details => '詳細を表示';

  @override
  String get edit => '編集';

  @override
  String get delete => '削除';

  @override
  String get cancel => 'キャンセル';

  @override
  String get close => '閉じる';

  @override
  String get save => '保存';

  @override
  String get saving => '保存中…';

  @override
  String get ok => '確定';

  @override
  String get reminderUpdated => 'リマインダーを更新しました';

  @override
  String get overdue => '期限超過';

  @override
  String get dueToday => '今日期限';

  @override
  String get weekAhead => '今後7日間';

  @override
  String get renewMonth => '30日以内の更新';

  @override
  String get recordCounts => '記録の内訳';

  @override
  String get upcoming => '期限が近い項目';

  @override
  String get noOpen => '未完了のリマインダーはありません';

  @override
  String daysLate(String date, int n) {
    return '$date · $n日超過';
  }

  @override
  String todayDate(String date) {
    return '$date · 今日期限';
  }

  @override
  String daysUntil(String date, int n) {
    return '$date · $n日後';
  }

  @override
  String get anySearch => 'ログイン、カード、サブスク、サーバー、リマインダーを検索';

  @override
  String get searchHint => 'すべての分類を検索します。秘密の項目は対象外です。';

  @override
  String get noResults => '一致する項目はありません';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String get setup => '保管庫を作成';

  @override
  String get unlockTitle => '保管庫のロックを解除';

  @override
  String get localOnly => 'データはこの端末だけに保存し、マスターパスワードで暗号化します。';

  @override
  String get master => 'マスターパスワード';

  @override
  String get passHint => '印字可能なASCII文字8字以上（12字以上推奨）';

  @override
  String get pasteOriginal => '元のパスワードを貼り付けできます';

  @override
  String get confirmMaster => 'マスターパスワードを確認';

  @override
  String get working => '処理中…';

  @override
  String get createEnter => '作成して開く';

  @override
  String get unlock => 'ロック解除';

  @override
  String get restoreBackup => '暗号化バックアップから復元';

  @override
  String get lostWarning => 'パスワードを忘れると復旧できません。長いパスワードを使い、定期的にバックアップしてください。';

  @override
  String get backupPassDialog => 'バックアップパスワードを入力';

  @override
  String get backupPass => 'バックアップパスワード';

  @override
  String get chooseBackup => '暗号化バックアップを選択';

  @override
  String get restore => '復元';

  @override
  String get lock => '今すぐロック';

  @override
  String get tools => 'セキュリティツール';

  @override
  String get audit => 'パスワード診断';

  @override
  String get auditHint => '弱いパスワードと使い回しを端末内で検出';

  @override
  String get trash => 'ごみ箱';

  @override
  String get trashHint => '削除した項目を復元';

  @override
  String get changeMaster => 'マスターパスワードを変更';

  @override
  String get changeHint => 'ロック解除のパスワードを変更します。再発行はできません。';

  @override
  String get encryptedBackup => '暗号化バックアップ';

  @override
  String get exportBackup => '暗号化バックアップを書き出す';

  @override
  String get exportHint => '暗号化したコピーを指定先に保存';

  @override
  String get importBackup => 'バックアップを読み込む';

  @override
  String get importHint => 'パスワードで開き、結合または置換を選択';

  @override
  String get storage => '保存場所';

  @override
  String get fileOnDevice => 'この端末の暗号化ファイル';

  @override
  String get licenses => 'サードパーティライセンス';

  @override
  String get licenseHint => 'フォント、フレームワーク、依存パッケージのライセンス';

  @override
  String get session => '保管庫セッション';

  @override
  String get unlocked => 'ロック解除済み';

  @override
  String get minutes => ' 分';

  @override
  String get idleLock => '操作しないと自動ロック';

  @override
  String get exportCancelled => '書き出しをキャンセルしました';

  @override
  String get exported => '暗号化バックアップを書き出しました';

  @override
  String get imported => 'バックアップを読み込みました';

  @override
  String get passwordChanged => 'マスターパスワードを変更しました';

  @override
  String get importTitle => '暗号化バックアップの読み込み';

  @override
  String get merge => '結合';

  @override
  String get mergeHint => '各項目の新しいリビジョンを保持';

  @override
  String get replace => '置換';

  @override
  String get replaceHint => '現在の項目をバックアップの内容で置き換える';

  @override
  String get importAction => '読み込む';

  @override
  String get currentMaster => '現在のマスターパスワード';

  @override
  String get newMaster => '新しいマスターパスワード';

  @override
  String get confirmNew => '新しいパスワードを確認';

  @override
  String get change => '変更';

  @override
  String get newShort => '新しいパスワードは8文字以上必要です。';

  @override
  String get newMismatch => '新しいパスワードが一致しません。';

  @override
  String get mismatch => 'マスターパスワードが一致しません。';

  @override
  String get noPasswords => '確認するパスワードはありません';

  @override
  String auditCounts(int total, int weak, int reused) {
    return '確認：$total件　弱い：$weak件　使い回し：$reused件';
  }

  @override
  String get auditScope => 'ログイン、SSH、秘密鍵のパスワードを端末内で確認します。漏えいデータベースは使用しません。';

  @override
  String get auditAdvice => '先にサービス側で変更してから、ここで記録を更新してください。';

  @override
  String get weak => '弱い';

  @override
  String get reused => '使い回し';

  @override
  String get editRecord => '項目を編集';

  @override
  String get trashEmpty => 'ごみ箱は空です';

  @override
  String deletedCount(int n) {
    return '削除済み：$n件';
  }

  @override
  String get trashDetail => '削除後も暗号化したまま保管されます。復元しても解除済みの関連付けは戻りません。';

  @override
  String deletedOn(String kind, String date) {
    return '$kind · $dateに削除';
  }

  @override
  String get unknownDate => '日付不明';

  @override
  String get restored => '元の分類に復元しました';

  @override
  String get name => '名前';

  @override
  String get bank => '銀行';

  @override
  String get type => '種類';

  @override
  String get lastFour => '末尾4桁';

  @override
  String get cardNumber => 'カード番号';

  @override
  String get expiry => '有効期限';

  @override
  String get billingAddress => '請求先住所';

  @override
  String get notes => 'メモ';

  @override
  String get user => 'ユーザー名';

  @override
  String get url => 'ウェブサイト';

  @override
  String get category => '分類';

  @override
  String get password => 'パスワード';

  @override
  String get totpSecret => '認証キー';

  @override
  String get service => 'サービス名';

  @override
  String get plan => 'プラン';

  @override
  String get cost => '料金';

  @override
  String get currency => '通貨';

  @override
  String get billingCycle => '請求周期';

  @override
  String get renewalDate => '更新日';

  @override
  String get payment => '支払方法';

  @override
  String get hintAccount => 'アカウントのヒント';

  @override
  String get status => '状態';

  @override
  String get syncRenewal => '保存時に更新リマインダーを作成・更新';

  @override
  String get provider => 'プロバイダー';

  @override
  String get region => '地域';

  @override
  String get ip => 'IPアドレス';

  @override
  String get port => 'SSHポート';

  @override
  String get sshPassword => 'SSHパスワード';

  @override
  String get privateKey => 'SSH秘密鍵';

  @override
  String get passphrase => '秘密鍵のパスフレーズ';

  @override
  String get title => 'タイトル';

  @override
  String get description => '説明';

  @override
  String get dueDate => '期日';

  @override
  String get repeat => '繰り返し';

  @override
  String get interval => '繰り返し間隔';

  @override
  String get linked => '関連項目';

  @override
  String get unnamed => '名称未設定';

  @override
  String get debit => 'デビットカード';

  @override
  String get credit => 'クレジットカード';

  @override
  String get prepaid => 'プリペイドカード';

  @override
  String get other => 'その他';

  @override
  String get bankTransfer => '銀行振込';

  @override
  String get balance => 'アカウント残高';

  @override
  String get giftCard => 'ギフトカード';

  @override
  String get alipay => 'Alipay';

  @override
  String get weChatPay => 'WeChat Pay';

  @override
  String get free => '無料';

  @override
  String get personal => '個人';

  @override
  String get pro => 'プロ';

  @override
  String get team => 'チーム';

  @override
  String get enterprise => '法人';

  @override
  String get metered => '従量制';

  @override
  String get active => '利用中';

  @override
  String get paused => '一時停止';

  @override
  String get cancelled => '解約済み';

  @override
  String get running => '稼働中';

  @override
  String get stopped => '停止中';

  @override
  String get retired => '廃止';

  @override
  String get openStatus => '未完了';

  @override
  String get done => '完了';

  @override
  String get oneOff => '1回のみ';

  @override
  String get noRepeat => '繰り返さない';

  @override
  String get daily => '毎日';

  @override
  String get weekly => '毎週';

  @override
  String get monthly => '毎月';

  @override
  String get quarterly => '四半期ごと';

  @override
  String get halfYear => '半年ごと';

  @override
  String get yearly => '毎年';

  @override
  String get customDays => '日数を指定';

  @override
  String everyDays(int n) {
    return '$n日ごと';
  }

  @override
  String everyWeeks(int n) {
    return '$n週ごと';
  }

  @override
  String everyMonths(int n) {
    return '$nか月ごと';
  }

  @override
  String everyYears(int n) {
    return '$n年ごと';
  }

  @override
  String get exampleCard => '例：給与用カード';

  @override
  String get exampleCategory => '例：仕事、AI、メール';

  @override
  String get exampleInterval => '2週間ごとなら「2」';

  @override
  String get otherManual => 'その他（手入力）';

  @override
  String get chooseOrType => '選択または入力';

  @override
  String chooseField(String field) {
    return '選択：$field';
  }

  @override
  String get keepReminder => 'オフでも既存のリマインダーは残ります。';

  @override
  String get pickRenewalFirst => '先に更新日を選んでください。';

  @override
  String get inAppOnly => 'アプリ内のみ。終了後の通知はありません。';

  @override
  String get unknownRule => '元の規則を保持しています。次回に進めるには対応する規則を選んでください。';

  @override
  String originalValue(String value) {
    return '元の値：$value';
  }

  @override
  String get dateHint => 'アプリ内のみ。終了後は通知しません。';

  @override
  String get chooseDate => '日付を選択';

  @override
  String get billingHint => '任意の請求周期では更新日に1回だけ通知します。';

  @override
  String get statusHint => '未完了の項目のみ概要に表示します。';

  @override
  String get noLink => '関連付けなし';

  @override
  String get keepLink => '元の関連付けを保持（項目なし）';

  @override
  String get linkHint => '関連付けは任意です。詳細は説明に記入してください。';

  @override
  String get requiredField => '必須';

  @override
  String get needDate => '更新日を選んでください';

  @override
  String get invalidTotp => 'Base32キーまたは有効なotpauth://totpリンクを入力してください。';

  @override
  String get needNumber => '数値を入力してください';

  @override
  String get positiveInterval => '正の整数を入力してください。';

  @override
  String get invalidDate => '日付が無効です';

  @override
  String get noDetail => '表示する詳細はありません';

  @override
  String get lastCompleted => '前回の完了';

  @override
  String get createdAt => '作成日';

  @override
  String get updatedAt => '更新日';

  @override
  String get show => '表示';

  @override
  String get hide => '隠す';

  @override
  String get showPassword => 'パスワードを表示';

  @override
  String get hidePassword => 'パスワードを隠す';

  @override
  String get copy => 'コピー';

  @override
  String get copied => 'コピーしました';

  @override
  String get copiedSecret => 'コピーしました。90秒後に消去を試みます';

  @override
  String get copyFailed => 'コピーできませんでした。もう一度お試しください。';

  @override
  String get generator => 'パスワード生成';

  @override
  String get generated => '生成したパスワード';

  @override
  String get regenerate => '再生成';

  @override
  String length(int n) {
    return '長さ：$n';
  }

  @override
  String get digits => '数字を含める';

  @override
  String get symbols => '記号を含める';

  @override
  String get excludeSimilar => '紛らわしい文字を除く';

  @override
  String get similarHint => 'I、l、1、L、o、0、O は使いません';

  @override
  String get usePassword => 'このパスワードを使用';

  @override
  String get veryWeak => '非常に弱い';

  @override
  String get weakGrade => '弱い';

  @override
  String get medium => '普通';

  @override
  String get strong => '強い';

  @override
  String get veryStrong => '非常に強い';

  @override
  String get totpInvalid =>
      'コードを生成できません。キーまたはotpauthリンクを確認してください。元の値は保持されています。';

  @override
  String get totp => '認証コード';

  @override
  String get showCode => 'コードを表示';

  @override
  String get hideCode => 'コードを隠す';

  @override
  String get copyCode => 'コードをコピー';

  @override
  String get basics => '基本';

  @override
  String get secrets => '認証情報';

  @override
  String get billing => '請求';

  @override
  String get schedule => '日程';

  @override
  String get extras => '補足';

  @override
  String renewTitle(String name) {
    return '$name の更新';
  }

  @override
  String get autoRenew => '自動更新リマインダー';

  @override
  String get noSession => '先にロックを解除してください。';

  @override
  String get alreadyExists => '保管庫が既にあります。先にロックを解除してください。';

  @override
  String get conflict => '項目が変更されました。開き直してください。';

  @override
  String get reminderChanged => 'リマインダーが変更されました。期日を確認してください。';

  @override
  String get lockedAgain => '保管庫はロックされました。再度解除してください。';

  @override
  String get shortPassword => 'マスターパスワードは8文字以上必要です。';

  @override
  String get asciiPassword => '新しいパスワードには印字可能なASCII文字を使用してください。';

  @override
  String get renewalFirst => '更新リマインダーを設定する前に更新日を指定してください。';

  @override
  String get unsupportedRule => '先に対応する繰り返し規則を選んでください。';

  @override
  String get badPassword => 'パスワードが違うか、バックアップが破損しています。';

  @override
  String get badFile => '保管庫またはバックアップの形式が無効です。';

  @override
  String get ioError => 'ファイルにアクセスできません。空き容量、権限、他のウィンドウを確認してください。';

  @override
  String get retry => 'もう一度お試しください。問題が続く場合は保管庫とバックアップを保持してください。';

  @override
  String get badCrypto => '保管庫の暗号化設定が無効か未対応です。';

  @override
  String get noRecovery => '保管庫が破損し、有効なコピーがありません。';

  @override
  String get otherWindow => '別のウィンドウで変更されました。再度ロックして解除してください。';

  @override
  String get inTrash => '先にごみ箱から復元してください。';

  @override
  String get notInTrash => 'この項目はもうごみ箱にありません。';

  @override
  String get recentEntries => '最近の更新';

  @override
  String get starredEntries => 'お気に入り';

  @override
  String get noStarred => '星を付けた項目がここに表示されます。';
}
