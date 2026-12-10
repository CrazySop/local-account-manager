import 'passwords.dart';
import 'vault_models.dart';

/// The only fields eligible for password checks. Never scan notes, keys or cards.
enum PasswordSlot {
  login(VaultEntryType.credential, 'password'),
  ssh(VaultEntryType.vpsServer, 'sshPassword'),
  keyPassphrase(VaultEntryType.vpsServer, 'privateKeyPassphrase');

  const PasswordSlot(this.type, this.key);
  final VaultEntryType type;
  final String key;
}

/// An actionable field reference, without the password or a fingerprint of it.
typedef PasswordFinding = ({String entryId, PasswordSlot slot, bool weak, bool reused});

/// Numbers count password fields rather than records (one VPS may have two).
typedef PasswordAudit = ({int checked, List<PasswordFinding> findings});

/// Scan unlocked, active records locally. Plaintext comparisons last only for this call.
PasswordAudit auditPasswords(Iterable<VaultEntry> entries) {
  final slots = <({String id, PasswordSlot slot, String value})>[];
  final counts = <String, int>{};
  for (final entry in entries) {
    if (entry.isDeleted) continue;
    for (final slot in PasswordSlot.values) {
      if (slot.type != entry.type) continue;
      final value = entry.data[slot.key];
      if (value is! String || value.isEmpty) continue;
      slots.add((id: entry.id, slot: slot, value: value));
      counts.update(value, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  final findings = <PasswordFinding>[];
  for (final field in slots) {
    final weak = field.value.length < 8 || estimatePasswordStrength(field.value).score <= 1;
    final reused = counts[field.value]! > 1;
    if (weak || reused) {
      findings.add((entryId: field.id, slot: field.slot, weak: weak, reused: reused));
    }
  }
  return (checked: slots.length, findings: findings);
}
