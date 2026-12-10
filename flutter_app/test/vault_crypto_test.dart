import 'dart:convert';

import 'package:account_manager/core/vault_crypto.dart';
import 'package:account_manager/core/vault_models.dart';
import 'package:flutter_test/flutter_test.dart';

KdfParams fastParams() => const KdfParams(
      salt: <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16],
      memoryKib: 1024,
      iterations: 1,
      parallelism: 1,
    );

void main() {
  test('vault encrypts and decrypts a round trip without plaintext in envelope', () async {
    final params = fastParams();
    final key = await VaultCrypto.deriveKey('correct horse battery', params);
    final vault = VaultData.blank();
    vault.upsert(VaultEntryType.credential, <String, Object?>{
      'title': 'example',
      'username': 'user',
      'password': 'super-secret-password',
    });

    final envelope = await VaultCrypto.encryptData(data: vault, key: key, kdfParams: params);
    expect(jsonEncode(envelope), isNot(contains('super-secret-password')));

    final opened = await VaultCrypto.decryptEnvelope(envelope, 'correct horse battery');
    expect(opened.data.activeEntries(VaultEntryType.credential), hasLength(1));
    expect(
      opened.data.activeEntries(VaultEntryType.credential).single.data['password'],
      'super-secret-password',
    );
    key.destroy();
    opened.key.destroy();
  });

  test('wrong password is rejected', () async {
    final params = fastParams();
    final key = await VaultCrypto.deriveKey('right-password', params);
    final envelope = await VaultCrypto.encryptData(data: VaultData.blank(), key: key, kdfParams: params);
    key.destroy();

    await expectLater(
      VaultCrypto.decryptEnvelope(envelope, 'wrong-password'),
      throwsA(isA<VaultCryptoException>()),
    );
  });

  test('tampered ciphertext is rejected', () async {
    final params = fastParams();
    final key = await VaultCrypto.deriveKey('right-password', params);
    final envelope = await VaultCrypto.encryptData(data: VaultData.blank(), key: key, kdfParams: params);
    key.destroy();
    final cipher = Map<String, Object?>.from(envelope['cipher']! as Map);
    final payload = cipher['payload'] as String;
    cipher['payload'] = payload[0] == 'A' ? 'B${payload.substring(1)}' : 'A${payload.substring(1)}';
    envelope['cipher'] = cipher;

    await expectLater(
      VaultCrypto.decryptEnvelope(envelope, 'right-password'),
      throwsA(isA<VaultCryptoException>()),
    );
  });

  test('unsafe kdf parameters are rejected', () {
    expect(
      () => const KdfParams(salt: <int>[1], memoryKib: 1024).validate(),
      throwsA(isA<VaultCryptoException>()),
    );
    expect(
      () => const KdfParams(
        salt: <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16],
        memoryKib: 10,
      ).validate(),
      throwsA(isA<VaultCryptoException>()),
    );
  });
}
