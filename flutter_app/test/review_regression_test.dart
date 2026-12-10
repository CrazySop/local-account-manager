import 'dart:async';
import 'dart:io';

import 'package:account_manager/core/passwords.dart';
import 'package:account_manager/core/totp.dart';
import 'package:account_manager/core/vault_error.dart';
import 'package:account_manager/core/vault_models.dart';
import 'package:account_manager/core/vault_store.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _PausedWrite extends VaultStore {
  _PausedWrite(super.file);
  final entered = Completer<void>();
  final resume = Completer<void>();
  bool pause = false;

  @override
  Future<void> writeEnvelope(
    Map<String, Object?> envelope, {
    bool rekey = false,
    void Function()? beforeCommit,
  }) async {
    if (pause) {
      entered.complete();
      await resume.future;
    }
    await super.writeEnvelope(envelope, rekey: rekey, beforeCommit: beforeCommit);
  }
}

void main() {
  test('locking before replacement leaves both encrypted files unchanged', () async {
    final dir = await Directory.systemTemp.createTemp('lam-review-');
    addTearDown(() => dir.delete(recursive: true));
    final store = _PausedWrite(File('${dir.path}/vault.json'));
    final controller = VaultController(store);
    addTearDown(controller.dispose);
    await controller.createVault('fixture-only');
    await controller.saveEntry(VaultEntryType.credential, {'title': 'before'});
    final backup = File('${store.path}.bak');
    final mainBefore = await store.file.readAsBytes();
    final backupBefore = await backup.readAsBytes();
    store.pause = true;
    final saving = expectLater(
      controller.saveEntry(VaultEntryType.credential, {'title': 'after'}),
      throwsA(isA<VaultException>()),
    );
    await store.entered.future;
    await controller.lock();
    store.resume.complete();
    await saving;
    expect(await store.file.readAsBytes(), equals(mainBefore), reason: 'no new primary after lock');
    expect(await backup.readAsBytes(), equals(backupBefore), reason: 'no backup rotation after lock');
  });

  test('an edit started before deletion cannot resurrect the entry', () async {
    final dir = await Directory.systemTemp.createTemp('lam-edit-');
    addTearDown(() => dir.delete(recursive: true));
    final c = VaultController(VaultStore(File('${dir.path}/vault.json')));
    addTearDown(c.dispose);
    await c.createVault('fixture-only');
    final original = await c.saveEntry(VaultEntryType.credential, {'title': 'before'});
    await c.deleteEntry(original.id);
    await expectLater(
      c.saveEntry(original.type, {...original.data, 'favorite': true}, id: original.id),
      throwsA(isA<VaultException>()),
    );
    expect(c.data.entries.single.isDeleted, isTrue);
  });

  test('explicit unsupported OTP algorithm is not interpreted as SHA1', () {
    expect(parseTotp('otpauth://totp/example?secret=MZXW6&algorithm=other'), isNull);
  });

  test('a percent sign in a valid OTP account label is decoded just once', () {
    expect(parseTotp('otpauth://totp/100%25?secret=MZXW6')?.label, '100%');
  });

  test('repeating a short block is not rated as a strong password', () {
    expect(estimatePasswordStrength('aB!4' * 10).score, lessThanOrEqualTo(1));
  });
}
