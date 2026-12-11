import 'dart:io';

import 'package:account_manager/core/vault_crypto.dart';
import 'package:account_manager/core/vault_models.dart';
import 'package:account_manager/core/vault_store.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const old = 'synthetic-old';
  const next = 'synthetic-next';
  late File mainFile, backup;
  late VaultController c;

  setUp(() async {
    final dir = await Directory.systemTemp.createTemp('rekey-synthetic-');
    addTearDown(() => dir.delete(recursive: true));
    mainFile = File('${dir.path}/vault.json');
    backup = File('${mainFile.path}.bak');
    c = VaultController(VaultStore(mainFile));
    addTearDown(c.dispose);
    await c.createVault(old);
    await c.saveEntry(VaultEntryType.credential, {'title': 'synthetic entry'});
  });

  Future<void> checkPassword(File file, String good, String wrong) async {
    final envelope = VaultCrypto.parseEnvelopeText(await file.readAsString());
    final opened = await VaultCrypto.decryptEnvelope(envelope, good);
    opened.key.destroy();
    await expectLater(VaultCrypto.decryptEnvelope(envelope, wrong), throwsA(isA<VaultAuthenticationException>()));
  }

  test('Windows primary replacement failure restores the exact original backup and permits retry', () async {
    final before = await mainFile.readAsBytes();
    final beforeBackup = await backup.readAsBytes();
    expect((await Process.run('attrib.exe', ['+R', mainFile.path])).exitCode, 0);
    try {
      await expectLater(c.changePassword(old, next), throwsA(isA<FileSystemException>()));
    } finally {
      expect((await Process.run('attrib.exe', ['-R', mainFile.path])).exitCode, 0);
    }
    expect(await mainFile.readAsBytes(), before);
    expect(await backup.readAsBytes(), beforeBackup);
    await checkPassword(mainFile, old, next);
    await checkPassword(backup, old, next);
    await c.changePassword(old, next);
    await c.lock();
    await c.unlock(next);
    expect(c.entriesOf(VaultEntryType.credential).single.data['title'], 'synthetic entry');
  }, skip: !Platform.isWindows);

  test('interrupted backup-only rekey is not mistaken for a new installation', () async {
    final oldCopy = await mainFile.readAsBytes();
    await c.changePassword(old, next);
    await c.lock();
    final journal = await Directory('${mainFile.path}.rekey').create();
    await mainFile.rename('${journal.path}/primary');
    await backup.rename('${journal.path}/backup');
    await File('${journal.path}/previous').writeAsBytes(oldCopy);
    final reopened = VaultController(VaultStore(mainFile));
    addTearDown(reopened.dispose);
    await reopened.initialize();
    expect(reopened.lifecycle, VaultLifecycle.locked);
    await reopened.unlock(old);
    expect(reopened.entriesOf(VaultEntryType.credential).single.data['title'], 'synthetic entry');
    expect(await mainFile.exists(), false);
    expect(await backup.readAsBytes(), oldCopy);
    expect(await journal.exists(), false);
  });

  for (final state in ['before-primary', 'after-primary', 'no-prior-backup']) {
    test('a fresh controller resolves an interrupted rekey: $state', () async {
      final before = await mainFile.readAsBytes();
      final beforeBackup = await backup.readAsBytes();
      await c.changePassword(old, next);
      final candidate = await mainFile.readAsBytes();
      await c.lock();

      // Materialize the disk state at the rename boundary, with no live writer.
      final journal = await Directory('${mainFile.path}.rekey').create();
      if (state != 'no-prior-backup') {
        await File('${journal.path}/previous').writeAsBytes(beforeBackup);
      }
      final committed = state == 'after-primary';
      if (!committed) {
        await File('${journal.path}/primary').writeAsBytes(candidate);
        await mainFile.writeAsBytes(before);
      }
      final reopened = VaultController(VaultStore(mainFile));
      addTearDown(reopened.dispose);
      final good = committed ? next : old, wrong = committed ? old : next;
      await reopened.unlock(good);
      expect(reopened.entriesOf(VaultEntryType.credential).single.data['title'], 'synthetic entry');
      expect(await journal.exists(), false);
      await checkPassword(mainFile, good, wrong);
      if (state == 'no-prior-backup') {
        expect(await backup.exists(), false);
      } else {
        expect(await backup.readAsBytes(), committed ? candidate : beforeBackup);
        await checkPassword(backup, good, wrong);
      }
    });
  }
}
