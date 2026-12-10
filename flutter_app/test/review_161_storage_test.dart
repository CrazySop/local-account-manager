import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:account_manager/core/vault_crypto.dart';
import 'package:account_manager/core/vault_error.dart';
import 'package:account_manager/core/vault_models.dart';
import 'package:account_manager/core/vault_store.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

class _RekeyGate extends VaultStore {
  _RekeyGate(super.file, this.afterCommit);
  final bool afterCommit;
  final entered = Completer<void>();
  final resume = Completer<void>();

  Future<void> pause() async {
    entered.complete();
    await resume.future;
  }

  @override
  Future<void> writeEnvelope(Map<String, Object?> envelope, {bool rekey = false, void Function()? beforeCommit}) async {
    if (rekey && !afterCommit) await pause();
    await super.writeEnvelope(envelope, rekey: rekey, beforeCommit: beforeCommit);
    if (rekey && afterCommit) await pause();
  }
}

void main() {
  File tempVault() {
    final dir = Directory.systemTemp.createTempSync('review-161-synthetic-');
    addTearDown(() => dir.deleteSync(recursive: true));
    return File('${dir.path}/vault.json');
  }

  const old = 'synthetic-old';
  const next = 'synthetic-new';
  for (final committed in [false, true]) {
    test('F1 lock ${committed ? 'after' : 'before'} commit: notice matches BOTH files, session stays locked', () async {
      final store = _RekeyGate(tempVault(), committed);
      final c = VaultController(store);
      addTearDown(c.dispose);
      await c.createVault(old);
      await c.saveEntry(VaultEntryType.credential, {'title': 'fixture'});
      final rekey = c.changePassword(old, next);
      final result = committed ? rekey : expectLater(rekey, throwsA(isA<VaultException>()));
      await store.entered.future;
      await c.lock();
      expect(c.passwordChange, PasswordChangeStatus.working);
      store.resume.complete();
      await result;
      expect(c.isUnlocked, false);
      expect(() => c.data, throwsA(isA<VaultException>()));
      expect(c.passwordChange, committed ? PasswordChangeStatus.changed : PasswordChangeStatus.unchanged);
      for (final file in [store.file, File('${store.path}.bak')]) {
        final envelope = VaultCrypto.parseEnvelopeText(await file.readAsString());
        final opened = await VaultCrypto.decryptEnvelope(envelope, committed ? next : old);
        opened.key.destroy();
        await expectLater(VaultCrypto.decryptEnvelope(envelope, committed ? old : next),
            throwsA(isA<VaultAuthenticationException>()));
      }
      await c.unlock(committed ? next : old);
      expect(c.passwordChange, PasswordChangeStatus.none);
    });
  }

  test('F6 production derived key owns erasable bytes and invalidates outstanding views', () async {
    final key = await VaultCrypto.deriveKey(old, KdfParams.generate());
    final bytes = await key.extractBytes() as SensitiveBytes;
    expect(bytes.length, 32);
    expect(bytes.overwriteWhenDestroyed, true);
    expect(bytes.any((b) => b != 0), true);
    key.destroy();
    expect(bytes.hasBeenDestroyed, true);
    expect(() => bytes[0], throwsStateError);
  });

  for (final conflict in ['none', 'primary', 'backup']) {
    test('F7 verified local recovery preserves originals and rejects conflict: $conflict', () async {
      final file = tempVault();
      final backup = File('${file.path}.bak');
      final c = VaultController(VaultStore(file));
      addTearDown(c.dispose);
      await c.createVault(old);
      await c.saveEntry(VaultEntryType.credential, {'title': 'recoverable'});
      await c.saveEntry(VaultEntryType.credential, {'title': 'newer'});
      await c.lock();
      final bytes = await backup.readAsBytes();
      final damaged = VaultCrypto.parseEnvelopeText(await file.readAsString());
      final cipher = damaged['cipher'] as Map;
      final payload = base64Decode(cipher['payload'] as String);
      payload.last ^= 1;
      cipher['payload'] = base64Encode(payload);
      final before = jsonEncode(damaged);
      await file.writeAsString(before);
      await expectLater(c.unlock(old), throwsA(isA<VaultAuthenticationException>()));
      expect(c.isUnlocked, false);
      expect(c.canRestoreLocalCopy, true);
      await expectLater(c.restoreLocalCopy('wrong'), throwsA(isA<VaultAuthenticationException>()));
      expect(await file.readAsString(), before);
      expect(await backup.readAsBytes(), bytes);
      if (conflict != 'none') {
        final changed = conflict == 'primary' ? file : backup;
        await changed.writeAsString(' ', mode: FileMode.append);
        final newMain = await file.readAsBytes();
        final newBak = await backup.readAsBytes();
        await expectLater(c.restoreLocalCopy(old), throwsA(isA<VaultException>()));
        expect(await file.readAsBytes(), newMain);
        expect(await backup.readAsBytes(), newBak);
        expect(c.isUnlocked, false);
        return;
      }
      await c.restoreLocalCopy(old);
      expect(await file.readAsBytes(), bytes);
      expect(await backup.readAsBytes(), bytes);
      expect(c.entriesOf(VaultEntryType.credential).single.data['title'], 'recoverable');
      final archive = file.parent.listSync().whereType<File>().singleWhere((f) => f.path.endsWith('.pre-recovery.enc'));
      expect(await archive.readAsString(), before);
      await c.lock();
      await expectLater(c.unlock('wrong'), throwsA(isA<VaultAuthenticationException>()));
      expect(c.canRestoreLocalCopy, false, reason: 'identical backup is not an alternative');
      await c.unlock(old);
    });
  }
}
