import 'dart:async';
import 'dart:io';

import 'package:account_manager/core/vault_crypto.dart';
import 'package:account_manager/core/vault_error.dart';
import 'package:account_manager/core/vault_models.dart';
import 'package:account_manager/core/vault_store.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _HeldStore extends VaultStore {
  _HeldStore(super.file);
  final started = Completer<void>();
  final release = Completer<void>();
  bool hold = false;

  @override
  Future<void> writeEnvelope(Map<String, Object?> envelope, {bool rekey = false, void Function()? beforeCommit}) async {
    if (hold) {
      started.complete();
      await release.future;
      throw const FileSystemException('simulated write failure');
    }
    await super.writeEnvelope(envelope, rekey: rekey, beforeCommit: beforeCommit);
  }
}

void main() {
  late Directory tempDir;
  late VaultStore store;
  late VaultController controller;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('lam-controller-test-');
    store = VaultStore(File('${tempDir.path}${Platform.pathSeparator}vault.json'));
    controller = VaultController(store);
  });

  tearDown(() async {
    controller.dispose();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('create, persist, unlock, auto renewal reminder and anchored completion', () async {
    const password = 'test-master-password';
    await controller.createVault(password);
    expect(controller.isUnlocked, isTrue);

    await controller.saveEntry(VaultEntryType.subscription, <String, Object?>{
      'serviceName': 'Example AI',
      'billingCycle': 'monthly',
      'renewalDate': '2026-01-31',
      'createRenewalReminder': true,
    });

    final reminders = controller.entriesOf(VaultEntryType.reminder);
    expect(reminders, hasLength(1));
    expect(reminders.single.data['title'], 'Example AI 续费');
    expect(reminders.single.data['dueDate'], '2026-01-31');

    await controller.completeReminder(reminders.single.id);
    expect(controller.entriesOf(VaultEntryType.reminder).single.data['dueDate'], '2026-02-28');
    final owner = controller.entriesOf(VaultEntryType.subscription).single;
    expect(owner.data['renewalDate'], '2026-02-28');
    await controller.saveEntry(owner.type, {
      ...owner.data,
      'plan': 'pro',
      'createRenewalReminder': true,
    }, id: owner.id);
    await controller.completeReminder(reminders.single.id);
    expect(controller.entriesOf(VaultEntryType.reminder).single.data['dueDate'], '2026-03-31');

    await controller.lock();
    expect(controller.isUnlocked, isFalse);
    await controller.unlock(password);
    expect(controller.entriesOf(VaultEntryType.subscription), hasLength(1));

    final rawFile = await store.file.readAsString();
    expect(rawFile, isNot(contains('Example AI')));
    expect(rawFile, isNot(contains('2026-03-31')));
  });

  test('wrong current password cannot change master password', () async {
    await controller.createVault('first-master-password');
    await expectLater(
      controller.changePassword('wrong-master-password', 'second-master-password'),
      throwsA(anything),
    );
    await controller.changePassword('first-master-password', 'second-master-password');
    await controller.lock();
    await controller.unlock('second-master-password');
    expect(controller.isUnlocked, isTrue);
  });

  test('replace import restores backup content while current password remains active', () async {
    await controller.createVault('current-master-password');
    await controller.saveEntry(VaultEntryType.credential, <String, Object?>{
      'title': 'old item',
      'password': 'old-secret',
    });
    final backup = await controller.exportText();

    await controller.saveEntry(VaultEntryType.credential, <String, Object?>{
      'title': 'newer item',
      'password': 'newer-secret',
    });
    expect(controller.entriesOf(VaultEntryType.credential), hasLength(2));

    await controller.importBackup(backup, 'current-master-password', ImportMode.replace);
    final credentials = controller.entriesOf(VaultEntryType.credential);
    expect(credentials, hasLength(1));
    expect(credentials.single.data['title'], 'old item');

    await controller.lock();
    await controller.unlock('current-master-password');
    expect(controller.entriesOf(VaultEntryType.credential).single.data['title'], 'old item');
  });

  test('merge import keeps records that only exist on either side', () async {
    await controller.createVault('merge-master-password');
    await controller.saveEntry(VaultEntryType.credential, <String, Object?>{'title': 'from backup'});
    final backup = await controller.exportText();

    await controller.importBackup(backup, 'merge-master-password', ImportMode.replace);
    await controller.saveEntry(VaultEntryType.credential, <String, Object?>{'title': 'local only'});
    await controller.importBackup(backup, 'merge-master-password', ImportMode.merge);

    expect(controller.entriesOf(VaultEntryType.credential), hasLength(2));
  });

  test('initial restore recreates an empty vault from an encrypted backup', () async {
    await controller.createVault('restore-master-password');
    await controller.saveEntry(VaultEntryType.credential, <String, Object?>{'title': 'restored item'});
    final backup = await controller.exportText();

    final secondStore = VaultStore(File('${tempDir.path}${Platform.pathSeparator}restored-vault.json'));
    final restored = VaultController(secondStore);
    addTearDown(restored.dispose);
    await restored.restoreInitialBackup(backup, 'restore-master-password');

    expect(restored.isUnlocked, isTrue);
    expect(restored.entriesOf(VaultEntryType.credential).single.data['title'], 'restored item');
  });

  test('unlock falls back to the encrypted backup copy when main vault JSON is corrupted', () async {
    await controller.createVault('fallback-master-password');
    await controller.saveEntry(VaultEntryType.credential, <String, Object?>{'title': 'first item'});
    await controller.saveEntry(VaultEntryType.credential, <String, Object?>{'title': 'second item'});
    await controller.lock();

    await store.file.writeAsString('corrupted-json', flush: true);
    await controller.unlock('fallback-master-password');

    expect(controller.isUnlocked, isTrue);
    expect(controller.entriesOf(VaultEntryType.credential).single.data['title'], 'first item');
    final copy = await VaultCrypto.decryptEnvelope(
      VaultCrypto.parseEnvelopeText(await controller.exportText()),
      'fallback-master-password',
    );
    expect(copy.data.entries.single.data['title'], 'first item');
    copy.key.destroy();
    final before = await File('${store.path}.bak').readAsBytes();
    await controller.saveEntry(VaultEntryType.credential, {'title': 'after recovery'});
    expect(await File('${store.path}.bak').readAsBytes(), before);
  });

  test('missing primary does not offer setup or overwrite the surviving backup', () async {
    await controller.createVault('recover-me');
    await controller.saveEntry(VaultEntryType.credential, {'title': 'keep'});
    await store.file.rename('${store.path}.bak'); // Legacy crash state.
    await controller.lock();
    final next = VaultController(VaultStore(store.file));
    addTearDown(next.dispose);
    await next.initialize();
    expect(next.lifecycle, VaultLifecycle.locked);
    await expectLater(next.createVault('new-password'), throwsA(isA<VaultException>()));
    await next.unlock('recover-me');
    expect(next.data.entries.single.data['title'], 'keep');
    await next.saveEntry(VaultEntryType.credential, {'title': 'new'});
    await next.lock();
    await next.unlock('recover-me');
    expect(next.data.entries, hasLength(2));
  });

  test('queued writes persist; stale writer is rejected until it reopens', () async {
    await controller.createVault('two-writers');
    final other = VaultController(VaultStore(store.file));
    addTearDown(other.dispose);
    await other.unlock('two-writers');
    await Future.wait([
      for (var i = 0; i < 5; i++) controller.saveEntry(VaultEntryType.credential, {'title': '$i'}),
    ]);
    await expectLater(
      other.saveEntry(VaultEntryType.credential, {'title': 'stale'}),
      throwsA(isA<VaultException>()),
    );
    expect(other.data.entries, isEmpty);
    await other.lock();
    await other.unlock('two-writers');
    expect(other.data.entries.map((e) => e.data['title']), ['0', '1', '2', '3', '4']);
  });

  test('lock invalidates pending and queued saves even when disk write fails', () async {
    final held = _HeldStore(store.file);
    final c = VaultController(held);
    addTearDown(c.dispose);
    await c.createVault('lock-test');
    await c.saveEntry(VaultEntryType.credential, {'password': 'already committed'});
    held.hold = true;
    final pending = expectLater(
      c.saveEntry(VaultEntryType.credential, {'title': 'pending'}),
      throwsA(isA<FileSystemException>()),
    );
    await held.started.future;
    final queued = expectLater(
      c.saveEntry(VaultEntryType.credential, {'title': 'queued'}),
      throwsA(isA<VaultException>()),
    );
    await c.lock();
    expect(() => c.data, throwsA(isA<VaultException>()));
    held.release.complete();
    await Future.wait([pending, queued]);
    expect(() => c.data, throwsA(isA<VaultException>()));
    await c.unlock('lock-test');
    expect(c.data.entries.single.data['password'], 'already committed');
  });

  test('legacy Unicode master password unlocks and both local copies rotate', () async {
    const old = ' 原主密码 example ';
    final params = KdfParams.generate();
    final key = await VaultCrypto.deriveKey(old, params);
    final envelope = await VaultCrypto.encryptData(data: VaultData.blank(), key: key, kdfParams: params);
    key.destroy();
    await store.writeEnvelope(envelope);
    await controller.unlock(old);
    await controller.saveEntry(VaultEntryType.credential, {'title': 'keep'});
    await expectLater(controller.changePassword(old, 'new-password中文'), throwsA(isA<VaultException>()));
    await controller.changePassword(old, 'new-password');
    for (final f in [store.file, File('${store.path}.bak')]) {
      final copy = VaultCrypto.parseEnvelopeText(await f.readAsString());
      await expectLater(VaultCrypto.decryptEnvelope(copy, old), throwsA(isA<VaultCryptoException>()));
      final opened = await VaultCrypto.decryptEnvelope(copy, 'new-password');
      expect(opened.data.entries.single.data['title'], 'keep');
      opened.key.destroy();
    }
  });
}
