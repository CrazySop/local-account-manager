import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart' show DartHmac;

/// TOTP（RFC 6238）参数。密钥以二进制保存，支持 SHA1/SHA256/SHA512、
/// 6-10 位码和自定义周期；兼容 otpauth:// 链接与裸 base32 密钥两种输入。
enum TotpAlgorithm { sha1, sha256, sha512 }

/// Owns the decoded seed. Call [destroy] when the detail view is discarded.
class TotpParameters {
  TotpParameters({
    required Uint8List secret,
    this.digits = 6,
    this.period = 30,
    this.algorithm = TotpAlgorithm.sha1,
    this.label,
    this.issuer,
  }) : _key = SecretKeyData(secret, overwriteWhenDestroyed: true);

  final SecretKeyData _key;
  final int digits;
  final int period;
  final TotpAlgorithm algorithm;
  final String? label;
  final String? issuer;

  DartHmac get _hmac => switch (algorithm) {
    TotpAlgorithm.sha1 => DartHmac.sha1(),
    TotpAlgorithm.sha256 => DartHmac.sha256(),
    TotpAlgorithm.sha512 => DartHmac.sha512(),
  };

  /// 计算指定时刻的验证码。
  String codeAt(DateTime time) {
    if (_key.isDestroyed || _key.bytes.isEmpty || digits < 6 || digits > 10 || period < 1) {
      throw const FormatException('无效的二次验证参数');
    }
    final counter = time.toUtc().millisecondsSinceEpoch ~/ 1000 ~/ period;
    final counterBytes = ByteData(8)..setUint64(0, counter, Endian.big);
    final mac = _hmac.calculateMacSync(
      counterBytes.buffer.asUint8List(),
      secretKeyData: _key,
      nonce: const [],
    );
    final bytes = mac.bytes;
    final offset = bytes[bytes.length - 1] & 0x0f;
    final binary =
        ((bytes[offset] & 0x7f) << 24) |
        ((bytes[offset + 1] & 0xff) << 16) |
        ((bytes[offset + 2] & 0xff) << 8) |
        (bytes[offset + 3] & 0xff);
    final modulus = _pow10(digits);
    return (binary % modulus).toString().padLeft(digits, '0');
  }

  /// Erase the decoded seed; the original vault string is managed by Dart.
  void destroy() => _key.destroy();

  /// 当前验证码距下一个周期还剩几秒（1..period）。
  int secondsRemaining(DateTime time) {
    final seconds = time.toUtc().millisecondsSinceEpoch ~/ 1000;
    return period - (seconds % period);
  }

  static int _pow10(int digits) {
    var result = 1;
    for (var i = 0; i < digits; i++) {
      result *= 10;
    }
    return result;
  }
}

/// 解析用户输入的二次验证密钥。接受两种形式：
/// - `otpauth://totp/标签?secret=…&issuer=…&algorithm=…&digits=…&period=…`
/// - 裸 base32 密钥（大小写、空格、连字符、补位 `=` 均可）
/// 无法解析时返回 null，调用方按普通文本处理。
TotpParameters? parseTotp(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  if (trimmed.toLowerCase().startsWith('otpauth://')) {
    try {
      return _parseOtpauthUri(trimmed);
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }
  final secret = base32Decode(trimmed);
  if (secret == null || secret.isEmpty) {
    return null;
  }
  return TotpParameters(secret: secret);
}

TotpParameters? _parseOtpauthUri(String input) {
  final uri = Uri.tryParse(input);
  if (uri == null || uri.scheme != 'otpauth' || uri.host != 'totp') {
    return null;
  }
  final params = uri.queryParametersAll;
  for (final key in ['secret', 'digits', 'period', 'algorithm']) {
    if ((params[key]?.length ?? 0) > 1) return null;
  }
  final algorithm = switch (params['algorithm']?.single.toUpperCase()) {
    null || 'SHA1' => TotpAlgorithm.sha1,
    'SHA256' => TotpAlgorithm.sha256,
    'SHA512' => TotpAlgorithm.sha512,
    _ => null,
  };
  final digits = int.tryParse(params['digits']?.single ?? '6');
  final period = int.tryParse(params['period']?.single ?? '30');
  if (algorithm == null || digits == null || digits < 6 || digits > 10 || period == null || period < 1) {
    return null;
  }
  final label = uri.pathSegments.firstOrNull;
  final secret = base32Decode(params['secret']?.single ?? '');
  if (secret == null) return null;
  return TotpParameters(
    secret: secret,
    digits: digits,
    period: period,
    algorithm: algorithm,
    label: label?.isEmpty == true ? null : label,
    issuer: params['issuer']?.first,
  );
}

const _base32Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

/// 宽松 base32 解码（RFC 4648）：忽略空白、连字符和补位，接受小写。
/// 遇到非法字符返回 null。
Uint8List? base32Decode(String input) {
  final compact = input.replaceAll(RegExp(r'[\s-]'), '');
  if (!RegExp(r'^[A-Za-z2-7]+=*$').hasMatch(compact)) return null;
  final cleaned = compact.split('=').first.toUpperCase();
  if (!const {0, 2, 4, 5, 7}.contains(cleaned.length % 8)) {
    return null;
  }
  final output = Uint8List(cleaned.length * 5 ~/ 8);
  var index = 0;
  var buffer = 0;
  var bits = 0;
  for (var i = 0; i < cleaned.length; i++) {
    buffer = (buffer << 5) | _base32Alphabet.indexOf(cleaned[i]);
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      output[index++] = (buffer >> bits) & 0xff;
      buffer &= (1 << bits) - 1;
    }
  }
  return output;
}
