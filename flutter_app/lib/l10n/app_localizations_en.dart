// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get browserLink => 'Browser connection';

  @override
  String get browserHint => 'Pair Chrome or Edge for this unlocked session.';

  @override
  String get browserHelp =>
      'Enable the connection, then paste the pairing code into the companion extension. The code can access matching logins; do not share it. Locking the vault or 15 minutes passing disconnects it.';

  @override
  String get pairCode => 'Session pairing code';

  @override
  String get copyPairCode => 'Copy pairing code';

  @override
  String get browserStart => 'Enable connection';

  @override
  String get browserStop => 'Disconnect';

  @override
  String get useNewMaster =>
      'Password changed. Unlock with your new master password.';

  @override
  String get useOriginalMaster =>
      'Password change did not finish. Use your original master password.';

  @override
  String get recoverLocalCopy => 'Restore local copy with the entered password';

  @override
  String get recoverLocalWarning =>
      'The copy may lack recent changes. After verification, it will be restored and the current encrypted file kept separately.';

  @override
  String get amountFormat =>
      'Enter an amount without thousands separators, for example 9.99.';

  @override
  String get clearDate => 'Clear date';

  @override
  String get appName => 'Local Account Manager';

  @override
  String get vaultTag => 'Offline encrypted vault';

  @override
  String get language => 'Language';

  @override
  String get system => 'System default';

  @override
  String get overview => 'Overview';

  @override
  String get search => 'Search';

  @override
  String get security => 'Security & backup';

  @override
  String get accounts => 'Logins';

  @override
  String get account => 'login';

  @override
  String get cards => 'Bank cards';

  @override
  String get card => 'bank card';

  @override
  String get subscriptions => 'AI subscriptions';

  @override
  String get subscription => 'subscription';

  @override
  String get servers => 'VPS servers';

  @override
  String get server => 'VPS';

  @override
  String get reminders => 'Reminders';

  @override
  String get reminder => 'reminder';

  @override
  String createKind(String kind) {
    return 'New $kind';
  }

  @override
  String editKind(String kind) {
    return 'Edit $kind';
  }

  @override
  String deleteKind(String kind) {
    return 'Delete $kind';
  }

  @override
  String emptyKind(String kind) {
    return 'No entries in $kind yet';
  }

  @override
  String noKind(String kind) {
    return 'No matches in $kind';
  }

  @override
  String get addHint => 'Use the + button to add an entry.';

  @override
  String findKind(String kind) {
    return 'Search in $kind';
  }

  @override
  String groupCount(String kind, int n) {
    return '$kind ($n)';
  }

  @override
  String created(String kind) {
    return 'Created: $kind';
  }

  @override
  String saved(String kind) {
    return 'Saved: $kind';
  }

  @override
  String synced(String result) {
    return '$result. In-app renewal reminder updated.';
  }

  @override
  String moveTrash(String name) {
    return 'Move “$name” to Trash? Restore it in Security & backup.';
  }

  @override
  String get trashMoved => 'Moved to Trash';

  @override
  String get favorite => 'Favorite';

  @override
  String get unfavorite => 'Remove favorite';

  @override
  String get complete => 'Complete & advance';

  @override
  String get more => 'More actions';

  @override
  String get details => 'View details';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get ok => 'OK';

  @override
  String get reminderUpdated => 'Reminder updated';

  @override
  String get overdue => 'Overdue';

  @override
  String get dueToday => 'Due today';

  @override
  String get weekAhead => 'Next 7 days';

  @override
  String get renewMonth => 'Renewals · 30 days';

  @override
  String get recordCounts => 'Inventory';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get noOpen => 'No pending reminders';

  @override
  String daysLate(String date, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days overdue',
      one: '1 day overdue',
    );
    return '$date · $_temp0';
  }

  @override
  String todayDate(String date) {
    return '$date · due today';
  }

  @override
  String daysUntil(String date, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n days',
      one: 'in 1 day',
    );
    return '$date · $_temp0';
  }

  @override
  String get anySearch =>
      'Search logins, cards, subscriptions, servers and reminders';

  @override
  String get searchHint => 'Search all categories. Secret fields are excluded.';

  @override
  String get noResults => 'No matching entries';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get setup => 'Create a local vault';

  @override
  String get unlockTitle => 'Unlock your vault';

  @override
  String get localOnly =>
      'Your data stays on this device, encrypted with your master password.';

  @override
  String get master => 'Master password';

  @override
  String get passHint =>
      '8 or more printable ASCII characters; 12+ recommended';

  @override
  String get pasteOriginal => 'You can paste the original password';

  @override
  String get confirmMaster => 'Confirm master password';

  @override
  String get working => 'Working…';

  @override
  String get createEnter => 'Create vault';

  @override
  String get unlock => 'Unlock';

  @override
  String get restoreBackup => 'Restore encrypted backup';

  @override
  String get lostWarning =>
      'There is no password reset. Use a long password and export encrypted backups regularly.';

  @override
  String get backupPassDialog => 'Enter backup password';

  @override
  String get backupPass => 'Backup password';

  @override
  String get chooseBackup => 'Choose encrypted backup';

  @override
  String get restore => 'Restore';

  @override
  String get lock => 'Lock now';

  @override
  String get tools => 'Security tools';

  @override
  String get audit => 'Password check';

  @override
  String get auditHint => 'Find weak or reused passwords on this device';

  @override
  String get trash => 'Trash';

  @override
  String get trashHint => 'Recover deleted entries';

  @override
  String get changeMaster => 'Change master password';

  @override
  String get changeHint =>
      'Change your unlock password. There is no reset option.';

  @override
  String get encryptedBackup => 'Encrypted backups';

  @override
  String get exportBackup => 'Export encrypted backup';

  @override
  String get exportHint => 'Save an encrypted copy to a location you choose';

  @override
  String get importBackup => 'Import backup';

  @override
  String get importHint =>
      'Open with the backup password, then merge or replace';

  @override
  String get storage => 'Storage location';

  @override
  String get fileOnDevice => 'Encrypted file on this device';

  @override
  String get licenses => 'Third-party licenses';

  @override
  String get licenseHint => 'Font, framework and package licenses';

  @override
  String get session => 'Vault session';

  @override
  String get unlocked => 'Unlocked';

  @override
  String get minutes => ' min';

  @override
  String get idleLock => 'Auto-lock after inactivity';

  @override
  String get exportCancelled => 'Export canceled';

  @override
  String get exported => 'Encrypted backup exported';

  @override
  String get imported => 'Backup imported';

  @override
  String get passwordChanged => 'Master password changed';

  @override
  String get importTitle => 'Import encrypted backup';

  @override
  String get merge => 'Merge';

  @override
  String get mergeHint => 'Keep the newer revision of each entry';

  @override
  String get replace => 'Replace';

  @override
  String get replaceHint => 'Replace current entries with the backup contents';

  @override
  String get importAction => 'Import';

  @override
  String get currentMaster => 'Current master password';

  @override
  String get newMaster => 'New master password';

  @override
  String get confirmNew => 'Confirm new password';

  @override
  String get change => 'Change';

  @override
  String get newShort => 'Use at least 8 characters for the new password.';

  @override
  String get newMismatch => 'The new passwords do not match.';

  @override
  String get mismatch => 'The master passwords do not match.';

  @override
  String get noPasswords => 'No passwords to check';

  @override
  String auditCounts(int total, int weak, int reused) {
    return 'Passwords checked: $total · Weak: $weak · Reused: $reused';
  }

  @override
  String get auditScope =>
      'Checks login passwords, SSH passwords and key passphrases on this device. No breach database is queried.';

  @override
  String get auditAdvice =>
      'Change the password with the service first, then update its entry here.';

  @override
  String get weak => 'Weak';

  @override
  String get reused => 'Reused';

  @override
  String get editRecord => 'Edit entry';

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String deletedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n deleted entries',
      one: '1 deleted entry',
    );
    return '$_temp0';
  }

  @override
  String get trashDetail =>
      'Deleted entries stay encrypted. Restoring an entry does not reconnect unlinked reminders.';

  @override
  String deletedOn(String kind, String date) {
    return '$kind · Deleted $date';
  }

  @override
  String get unknownDate => 'Unknown date';

  @override
  String get restored => 'Restored to its category';

  @override
  String get name => 'Name';

  @override
  String get bank => 'Bank';

  @override
  String get type => 'Type';

  @override
  String get lastFour => 'Last four digits';

  @override
  String get cardNumber => 'Card number';

  @override
  String get expiry => 'Expiry';

  @override
  String get billingAddress => 'Billing address';

  @override
  String get notes => 'Notes';

  @override
  String get user => 'Username';

  @override
  String get url => 'Website';

  @override
  String get category => 'Category';

  @override
  String get password => 'Password';

  @override
  String get totpSecret => 'Verification key';

  @override
  String get service => 'Service';

  @override
  String get plan => 'Plan';

  @override
  String get cost => 'Cost';

  @override
  String get currency => 'Currency';

  @override
  String get billingCycle => 'Billing cycle';

  @override
  String get renewalDate => 'Renewal date';

  @override
  String get payment => 'Payment method';

  @override
  String get hintAccount => 'Account hint';

  @override
  String get status => 'Status';

  @override
  String get syncRenewal => 'Update the renewal reminder on save';

  @override
  String get provider => 'Provider';

  @override
  String get region => 'Region';

  @override
  String get ip => 'IP address';

  @override
  String get port => 'SSH port';

  @override
  String get sshPassword => 'SSH password';

  @override
  String get privateKey => 'SSH private key';

  @override
  String get passphrase => 'Key passphrase';

  @override
  String get title => 'Title';

  @override
  String get description => 'Description';

  @override
  String get dueDate => 'Due date';

  @override
  String get repeat => 'Repeat';

  @override
  String get interval => 'Repeat interval';

  @override
  String get linked => 'Linked entry';

  @override
  String get unnamed => 'Untitled';

  @override
  String get debit => 'Debit card';

  @override
  String get credit => 'Credit card';

  @override
  String get prepaid => 'Prepaid card';

  @override
  String get other => 'Other';

  @override
  String get bankTransfer => 'Bank transfer';

  @override
  String get balance => 'Account balance';

  @override
  String get giftCard => 'Gift card';

  @override
  String get alipay => 'Alipay';

  @override
  String get weChatPay => 'WeChat Pay';

  @override
  String get free => 'Free';

  @override
  String get personal => 'Personal';

  @override
  String get pro => 'Professional';

  @override
  String get team => 'Team';

  @override
  String get enterprise => 'Enterprise';

  @override
  String get metered => 'Pay as you go';

  @override
  String get active => 'Active';

  @override
  String get paused => 'Paused';

  @override
  String get cancelled => 'Canceled';

  @override
  String get running => 'Running';

  @override
  String get stopped => 'Stopped';

  @override
  String get retired => 'Retired';

  @override
  String get openStatus => 'Pending';

  @override
  String get done => 'Done';

  @override
  String get oneOff => 'One-time';

  @override
  String get noRepeat => 'Does not repeat';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get quarterly => 'Quarterly';

  @override
  String get halfYear => 'Every six months';

  @override
  String get yearly => 'Yearly';

  @override
  String get customDays => 'Custom days';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String everyWeeks(int n) {
    return 'Every $n weeks';
  }

  @override
  String everyMonths(int n) {
    return 'Every $n months';
  }

  @override
  String everyYears(int n) {
    return 'Every $n years';
  }

  @override
  String get exampleCard => 'e.g. Payroll card';

  @override
  String get exampleCategory => 'e.g. Work, AI, email';

  @override
  String get exampleInterval => 'For every two weeks, enter 2';

  @override
  String get otherManual => 'Other (type your own)';

  @override
  String get chooseOrType => 'Select or type';

  @override
  String chooseField(String field) {
    return 'Choose: $field';
  }

  @override
  String get keepReminder => 'Leave off to keep the existing reminder.';

  @override
  String get pickRenewalFirst => 'Choose a renewal date first.';

  @override
  String get inAppOnly =>
      'In-app only. No notification when the app is closed.';

  @override
  String get unknownRule =>
      'Original rule kept. Select a supported repeat rule to advance.';

  @override
  String originalValue(String value) {
    return 'Original: $value';
  }

  @override
  String get dateHint => 'In-app reminder only; no notification after exit.';

  @override
  String get chooseDate => 'Choose date';

  @override
  String get billingHint =>
      'Custom billing cycles get one reminder on the renewal date.';

  @override
  String get statusHint => 'Only pending reminders appear in the overview.';

  @override
  String get noLink => 'No linked entry';

  @override
  String get keepLink => 'Keep existing link (entry unavailable)';

  @override
  String get linkHint =>
      'A link is optional. Use Description for other details.';

  @override
  String get requiredField => 'Required';

  @override
  String get needDate => 'Choose a renewal date';

  @override
  String get invalidTotp => 'Enter a Base32 key or valid otpauth://totp link.';

  @override
  String get needNumber => 'Enter a number';

  @override
  String get positiveInterval => 'Enter a positive whole number.';

  @override
  String get invalidDate => 'Invalid date';

  @override
  String get noDetail => 'No details to show';

  @override
  String get lastCompleted => 'Last completed';

  @override
  String get createdAt => 'Created';

  @override
  String get updatedAt => 'Updated';

  @override
  String get show => 'Show';

  @override
  String get hide => 'Hide';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get copiedSecret => 'Copied; cleanup attempted after 90 seconds';

  @override
  String get copyFailed => 'Copy failed. Try again.';

  @override
  String get generator => 'Password generator';

  @override
  String get generated => 'Generated password';

  @override
  String get regenerate => 'Generate again';

  @override
  String length(int n) {
    return 'Length: $n';
  }

  @override
  String get digits => 'Include numbers';

  @override
  String get symbols => 'Include symbols';

  @override
  String get excludeSimilar => 'Exclude lookalike characters';

  @override
  String get similarHint => 'Skip I, l, 1, L, o, 0, O';

  @override
  String get usePassword => 'Use this password';

  @override
  String get veryWeak => 'Very weak';

  @override
  String get weakGrade => 'Weak';

  @override
  String get medium => 'Fair';

  @override
  String get strong => 'Strong';

  @override
  String get veryStrong => 'Very strong';

  @override
  String get totpInvalid =>
      'Cannot generate a code. Check the key or otpauth link. The original is preserved.';

  @override
  String get totp => 'Verification code';

  @override
  String get showCode => 'Show code';

  @override
  String get hideCode => 'Hide code';

  @override
  String get copyCode => 'Copy code';

  @override
  String get basics => 'Basics';

  @override
  String get secrets => 'Security';

  @override
  String get billing => 'Billing';

  @override
  String get schedule => 'Schedule';

  @override
  String get extras => 'More';

  @override
  String renewTitle(String name) {
    return 'Renew $name';
  }

  @override
  String get autoRenew => 'Automatic renewal reminder';

  @override
  String get noSession => 'Unlock the vault first.';

  @override
  String get alreadyExists => 'A vault already exists. Unlock it first.';

  @override
  String get conflict => 'This entry changed. Reopen it before saving.';

  @override
  String get reminderChanged => 'The reminder changed. Check its new due date.';

  @override
  String get lockedAgain => 'The vault locked. Unlock it again.';

  @override
  String get shortPassword =>
      'Use at least 8 characters for the master password.';

  @override
  String get asciiPassword =>
      'Use printable ASCII letters, digits, spaces or symbols.';

  @override
  String get renewalFirst =>
      'Choose the renewal date before updating its reminder.';

  @override
  String get unsupportedRule =>
      'Edit the unsupported repeat rule before completing this reminder.';

  @override
  String get badPassword => 'Incorrect password or damaged backup.';

  @override
  String get badFile => 'Invalid vault or backup format.';

  @override
  String get ioError =>
      'Cannot access the file. Check storage, permissions and other open windows.';

  @override
  String get retry =>
      'Try again. If the problem persists, keep your vault and backups.';

  @override
  String get badCrypto => 'Unsupported or invalid vault encryption settings.';

  @override
  String get noRecovery => 'Vault damaged. No usable local copy was found.';

  @override
  String get otherWindow =>
      'Another window changed this vault. Lock and unlock again.';

  @override
  String get inTrash => 'Restore this entry from Trash first.';

  @override
  String get notInTrash => 'This entry is no longer in Trash.';

  @override
  String get recentEntries => 'Recent entries';

  @override
  String get starredEntries => 'Starred';

  @override
  String get noStarred => 'Star an entry to pin it here.';
}
