import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import 'vault_error.dart';
import 'vault_models.dart';

class VaultCryptoException extends VaultException {
  VaultCryptoException(super.message);
}

class VaultAuthenticationException extends VaultCryptoException {
  VaultAuthenticationException() : super('主密码错误或备份文件已损坏');
}

class KdfParams {
  const KdfParams({
    required this.salt,
    this.memoryKib = 19456,
    this.iterations = 2,
    this.parallelism = 1,
    this.hashLength = 32,
  });

  final List<int> salt;
  final int memoryKib;
  final int iterations;
  final int parallelism;
  final int hashLength;

  static KdfParams generate() {
    final random = Random.secure();
    return KdfParams(
      salt: List<int>.generate(16, (_) => random.nextInt(256)),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'name': 'argon2id',
        'memoryKib': memoryKib,
        'iterations': iterations,
        'parallelism': parallelism,
        'hashLength': hashLength,
        'salt': base64Encode(salt),
      };

  factory KdfParams.fromJson(Map<String, Object?> json) {
    if (json['name'] != 'argon2id') {
      throw VaultCryptoException('不支持的密钥派生算法');
    }
    final params = KdfParams(
      salt: base64Decode(json['salt'] as String),
      memoryKib: (json['memoryKib'] as num).toInt(),
      iterations: (json['iterations'] as num).toInt(),
      parallelism: (json['parallelism'] as num).toInt(),
      hashLength: (json['hashLength'] as num).toInt(),
    );
    params.validate();
    return params;
  }

  void validate() {
    if (salt.length < 16 || salt.length > 64) {
      throw VaultCryptoException('密钥盐长度无效');
    }
    if (memoryKib < 1024 || memoryKib > 262144) {
      throw VaultCryptoException('Argon2id 内存参数无效');
    }
    if (iterations < 1 || iterations > 20 || parallelism < 1 || parallelism > 8) {
      throw VaultCryptoException('Argon2id 参数无效');
    }
    if (hashLength != 32) {
      throw VaultCryptoException('密钥长度无效');
    }
  }
}

class OpenedVault {
  OpenedVault({required this.data, required this.key, required this.kdfParams});

  final VaultData data;
  final SecretKey key;
  final KdfParams kdfParams;
}

class VaultCrypto {
  static const String format = 'local-account-manager-vault';
  static const int version = 1;
  static final List<int> aad = utf8.encode('local-account-manager-vault:v1');

  static Future<SecretKey> deriveKey(String password, KdfParams params) async {
    params.validate();
    final state = DartArgon2id(
      parallelism: params.parallelism,
      memory: params.memoryKib,
      iterations: params.iterations,
      hashLength: params.hashLength,
    ).newState();
    final encoded = utf8.encode(password);
    try {
      // Take ownership of the writable KDF output without leaving a second
      // default (non-erasing) SecretKey around it.
      final bytes = await state.deriveKeyBytes(password: encoded, nonce: params.salt);
      return SecretKeyData(bytes, overwriteWhenDestroyed: true);
    } finally {
      encoded.fillRange(0, encoded.length, 0);
      state.tryReleaseMemory();
    }
  }

  static Future<Map<String, Object?>> encryptData({
    required VaultData data,
    required SecretKey key,
    required KdfParams kdfParams,
  }) async {
    final cipher = AesGcm.with256bits();
    final secretBox = await cipher.encrypt(
      utf8.encode(data.encode()),
      secretKey: key,
      nonce: cipher.newNonce(),
      aad: aad,
    );
    return <String, Object?>{
      'format': format,
      'version': version,
      'kdf': kdfParams.toJson(),
      'cipher': <String, Object?>{
        'name': 'aes-256-gcm',
        'payload': base64Encode(secretBox.concatenation()),
      },
    };
  }

  static Future<OpenedVault> decryptEnvelope(
    Map<String, Object?> envelope,
    String password,
  ) async {
    if (envelope['format'] != format) {
      throw VaultCryptoException('不是本应用的加密保险库文件');
    }
    if ((envelope['version'] as num?)?.toInt() != version) {
      throw VaultCryptoException('不支持的保险库文件版本');
    }
    final kdfJson = envelope['kdf'];
    final cipherJson = envelope['cipher'];
    if (kdfJson is! Map || cipherJson is! Map) {
      throw VaultCryptoException('保险库文件结构不完整');
    }
    final params = KdfParams.fromJson(Map<String, Object?>.from(kdfJson));
    if (cipherJson['name'] != 'aes-256-gcm') {
      throw VaultCryptoException('不支持的加密算法');
    }
    final key = await deriveKey(password, params);
    try {
      final cipher = AesGcm.with256bits();
      final payload = base64Decode(cipherJson['payload'] as String);
      final secretBox = SecretBox.fromConcatenation(
        payload,
        nonceLength: cipher.nonceLength,
        macLength: cipher.macAlgorithm.macLength,
      );
      final clearText = await cipher.decrypt(secretBox, secretKey: key, aad: aad);
      final data = VaultData.decode(utf8.decode(clearText));
      return OpenedVault(data: data, key: key, kdfParams: params);
    } on SecretBoxAuthenticationError {
      key.destroy();
      throw VaultAuthenticationException();
    } on FormatException {
      key.destroy();
      throw VaultCryptoException('保险库文件格式无效');
    } catch (error) {
      key.destroy();
      if (error is VaultCryptoException) {
        rethrow;
      }
      throw VaultCryptoException('保险库文件格式无效');
    }
  }

  static Map<String, Object?> parseEnvelopeText(String text) {
    final decoded = jsonDecode(text);
    if (decoded is! Map) {
      throw VaultCryptoException('保险库文件不是 JSON 对象');
    }
    return Map<String, Object?>.from(decoded);
  }
}
