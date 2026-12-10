import 'dart:io';

import 'package:account_manager/core/password_audit.dart';
import 'package:account_manager/core/vault_error.dart';
import 'package:account_manager/core/vault_models.dart';
import 'package:account_manager/core/vault_store.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('audit compares exact active password fields only, and returns no values', () {
    final data = VaultData.blank();
    const shared = 'pX9@hd7TW#qQ8LDk';
    final first = data.upsert(VaultEntryType.credential, {'password': shared, 'totpSecret': '123456'});
    final vps = data.upsert(VaultEntryType.vpsServer, {
      'sshPassword': shared,
      'privateKeyPassphrase': '123456',
      'privateKey': shared,
    });
    data.upsert(VaultEntryType.credential, {'password': ' $shared'});
    data.upsert(VaultEntryType.credential, {'password': shared.toLowerCase()});
    data.upsert(VaultEntryType.credential, {'password': '', 'notes': '123456'});
    data.upsert(VaultEntryType.bankCard, {'cvv': '123456', 'password': shared});
    data.markDeleted(data.upsert(VaultEntryType.credential, {'password': shared.toLowerCase()}).id);
    final report = auditPasswords(data.entries);
    expect(report.checked, 5);
    expect(
      report.findings,
      unorderedEquals([
        (entryId: first.id, slot: PasswordSlot.login, weak: false, reused: true),
        (entryId: vps.id, slot: PasswordSlot.ssh, weak: false, reused: true),
        (entryId: vps.id, slot: PasswordSlot.keyPassphrase, weak: true, reused: false),
      ]),
    );
    expect(report.toString(), isNot(contains(shared)));
    expect(report.toString(), isNot(contains('123456')));
  });

  group('encrypted record changes', () {
    late Directory dir;
    late VaultController c;
    const password = 'test-vault-master';
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('lam-tools-');
      c = VaultController(VaultStore(File('${dir.path}/vault.json')));
      await c.createVault(password);
    });
    tearDown(() async {
      c.dispose();
      await dir.delete(recursive: true);
    });

    test('an actual 1.1.0 synthetic export can be opened, restored and reopened', () async {
      final legacy = await File('test/fixtures/synthetic_v110.json').readAsString();
      final imported = VaultController(VaultStore(File('${dir.path}/legacy.json')));
      addTearDown(imported.dispose);
      await imported.restoreInitialBackup(legacy, 'fixture-1.1-only');
      expect(imported.data.schemaVersion, 1);
      expect(imported.entriesOf(VaultEntryType.credential).single.data['favorite'], true);
      expect(imported.entriesOf(VaultEntryType.vpsServer), isEmpty);
      final tombstone = imported.data.entries.singleWhere((e) => e.isDeleted);
      await imported.restoreEntry(tombstone.id, expectedRevision: tombstone.revision);
      await imported.lock();
      await imported.unlock('fixture-1.1-only');
      expect(imported.entriesOf(VaultEntryType.vpsServer).single.data['sshPassword'], ' fixture ');
      expect(auditPasswords(imported.data.entries).findings.where((f) => f.reused), hasLength(2));
    });

    test('star follows the newest queued edit and stale forms cannot overwrite it', () async {
      final old = await c.saveEntry(VaultEntryType.credential, {'password': 'old'});
      final save = c.saveEntry(old.type, {'password': 'new'}, id: old.id, expectedRevision: old.revision);
      final star = c.toggleFavorite(old.id);
      await Future.wait<void>([save.then((_) {}), star]);
      await expectLater(
        c.saveEntry(old.type, old.data, id: old.id, expectedRevision: old.revision),
        throwsA(isA<VaultException>()),
      );
      await expectLater(
        c.deleteEntry(old.id, expectedRevision: old.revision),
        throwsA(isA<VaultException>()),
      );
      expect(c.data.entries.single.data, {'password': 'new', 'favorite': true});
    });

    test('restore survives reopen and merge with an older encrypted tombstone', () async {
      final e = await c.saveEntry(VaultEntryType.credential, {
        'title': 'fixture',
        'password': ' space-preserved ',
        'favorite': true,
        'futureField': 7,
      });
      await c.deleteEntry(e.id, expectedRevision: e.revision);
      final trashRevision = c.data.entries.single.revision;
      final older = await c.exportText();
      expect(c.entriesOf(e.type), isEmpty);
      await expectLater(c.toggleFavorite(e.id), throwsA(isA<VaultException>()));
      await c.lock();
      await expectLater(
        c.restoreEntry(e.id, expectedRevision: trashRevision),
        throwsA(isA<VaultException>()),
      );
      await c.unlock(password);
      await c.restoreEntry(e.id, expectedRevision: trashRevision);
      await expectLater(
        c.restoreEntry(e.id, expectedRevision: trashRevision),
        throwsA(isA<VaultException>()),
      );
      await c.importBackup(older, password, ImportMode.merge);
      await c.lock();
      await c.unlock(password);
      final restored = c.entriesOf(e.type).single;
      expect(restored.id, e.id);
      expect(restored.createdAt, e.createdAt);
      expect(restored.revision, trashRevision + 1);
      expect(restored.data, e.data);
      expect(await c.store.file.readAsString(), isNot(contains('space-preserved')));
    });

    test('rekey after backup-only recovery leaves two independently readable new-key copies', () async {
      final item = await c.saveEntry(VaultEntryType.credential, {'title': 'recover'});
      await c.lock();
      final file = c.store.file;
      final backup = File('${file.path}.bak');
      await file.rename(backup.path);
      await c.unlock(password);
      await c.changePassword(password, 'rotated-vault-password');
      for (final source in [file, backup]) {
        final isolated = VaultController(
          VaultStore(File('${dir.path}/${source == file ? 'main' : 'backup'}.json')),
        );
        addTearDown(isolated.dispose);
        await isolated.restoreInitialBackup(await source.readAsString(), 'rotated-vault-password');
        expect(isolated.entriesOf(VaultEntryType.credential).single.id, item.id);
      }
    });

    test('restoring a reminder never creates a dangling or duplicate automatic renewal', () async {
      final sub = await c.saveEntry(VaultEntryType.subscription, {
        'serviceName': 'demo',
        'billingCycle': 'monthly',
        'renewalDate': '2030-04-01',
        'createRenewalReminder': true,
      });
      final first = c.upcomingReminders().single;
      await c.deleteEntry(first.id);
      await c.saveEntry(sub.type, {...sub.data, 'createRenewalReminder': true}, id: sub.id);
      final second = c.upcomingReminders().single;
      await c.restoreEntry(first.id, expectedRevision: first.revision + 1);
      var reminders = c.upcomingReminders();
      expect(reminders.where((r) => r.data['entityId'] == sub.id).single.id, second.id);
      expect(reminders.firstWhere((r) => r.id == first.id).data['autoRenewal'], false);
      await c.deleteEntry(second.id);
      await c.deleteEntry(sub.id);
      await c.restoreEntry(second.id, expectedRevision: second.revision + 1);
      await c.restoreEntry(
        sub.id,
        expectedRevision: c.data.entries.firstWhere((e) => e.id == sub.id).revision,
      );
      reminders = c.upcomingReminders();
      expect(reminders, hasLength(2));
      expect(reminders.every((r) => r.data['entityId'] == null && r.data['autoRenewal'] == false), true);
    });
  });
}
