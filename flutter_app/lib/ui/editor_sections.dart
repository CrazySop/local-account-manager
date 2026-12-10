import '../core/vault_models.dart';
import '../l10n/app_localizations.dart';
import 'entry_config.dart';

enum EditorSection {
  basics, security, billing, schedule, more;

  String label(AppLocalizations l) => switch (this) {
    basics => l.basics, security => l.secrets, billing => l.billing, schedule => l.schedule, more => l.extras,
  };
}

EditorSection sectionFor(VaultEntryType type, FieldSpec field) {
  final key = field.key;
  return switch (type) {
    VaultEntryType.credential => const {'totpSecret', 'notes'}.contains(key) ? EditorSection.security : EditorSection.basics,
    VaultEntryType.bankCard => const {'cardNumber', 'cvv', 'expiryDate', 'billingAddress', 'notes'}.contains(key)
        ? EditorSection.billing : EditorSection.basics,
    VaultEntryType.subscription || VaultEntryType.vpsServer =>
      const {'cost', 'currency', 'billingCycle', 'paymentMethod'}.contains(key) ? EditorSection.billing :
      const {'renewalDate', 'createRenewalReminder', 'notes'}.contains(key) ? EditorSection.schedule :
      const {'sshPort', 'username', 'sshPassword', 'privateKey', 'privateKeyPassphrase'}.contains(key)
          ? EditorSection.security : EditorSection.basics,
    VaultEntryType.reminder => const {'dueDate', 'recurrence', 'recurrenceInterval'}.contains(key)
        ? EditorSection.schedule : EditorSection.basics,
  };
}
