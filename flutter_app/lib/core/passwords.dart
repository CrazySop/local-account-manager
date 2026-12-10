import 'dart:math';

/// 随机密码生成选项。字母（大小写）始终包含，数字和符号可选；
/// excludeAmbiguous 去掉容易混淆的字符（I/l/1/L/o/0/O）。
class PasswordOptions {
  const PasswordOptions({
    this.length = 20,
    this.digits = true,
    this.symbols = true,
    this.excludeAmbiguous = false,
  });

  final int length;
  final bool digits;
  final bool symbols;
  final bool excludeAmbiguous;

  PasswordOptions copyWith({int? length, bool? digits, bool? symbols, bool? excludeAmbiguous}) {
    return PasswordOptions(
      length: length ?? this.length,
      digits: digits ?? this.digits,
      symbols: symbols ?? this.symbols,
      excludeAmbiguous: excludeAmbiguous ?? this.excludeAmbiguous,
    );
  }
}

const _lowerChars = 'abcdefghijkmnpqrstuvwxyz';
const _lowerAmbiguous = 'lo';
const _upperChars = 'ABCDEFGHJKMNPQRSTUVWXYZ';
const _upperAmbiguous = 'ILO';
const _digitChars = '23456789';
const _digitAmbiguous = '10';
const _symbolChars = '!@#%^&*()-_=+[]{}';

String _charset(String unambiguous, String ambiguous, bool excludeAmbiguous) {
  return excludeAmbiguous ? unambiguous : unambiguous + ambiguous;
}

/// 生成随机密码。保证每个已启用的字符类至少出现一次：
/// 先每类各取一个字符，剩余位置从完整字符集取，最后安全随机打乱。
/// length 小于已启用字符类数量时自动提升到字符类数量。
String generatePassword(PasswordOptions options) {
  final lower = _charset(_lowerChars, _lowerAmbiguous, options.excludeAmbiguous);
  final upper = _charset(_upperChars, _upperAmbiguous, options.excludeAmbiguous);
  final digits = _charset(_digitChars, _digitAmbiguous, options.excludeAmbiguous);
  const symbols = _symbolChars;

  final classes = <String>[lower, upper, if (options.digits) digits, if (options.symbols) symbols];
  final all = classes.join();
  final length = max(options.length, classes.length);
  final random = Random.secure();

  String pick(String chars) => chars[random.nextInt(chars.length)];
  final chars = <String>[
    for (final charsClass in classes) pick(charsClass),
    for (var i = classes.length; i < length; i++) pick(all),
  ];
  // Fisher-Yates 洗牌，避免每类首字符固定出现在开头。
  for (var i = chars.length - 1; i > 0; i--) {
    final j = random.nextInt(i + 1);
    final tmp = chars[i];
    chars[i] = chars[j];
    chars[j] = tmp;
  }
  return chars.join();
}

/// 密码强度评估。返回 0-4 分与估算的熵位数。
/// 纯本地启发式估算：字符集大小 × 长度为基础熵，
/// 对重复、连续序列、常见弱密码施加惩罚。只用于提示，不是安全保证。
class PasswordStrength {
  const PasswordStrength(this.score, this.entropyBits);

  /// 0 很弱 / 1 弱 / 2 中等 / 3 强 / 4 很强
  final int score;
  final double entropyBits;

  String get label => switch (score) {
        0 => '很弱',
        1 => '弱',
        2 => '中等',
        3 => '强',
        _ => '很强',
      };
}

const _commonPasswords = <String>{
  'password', 'password1', '123456', '12345678', '123456789', '1234567890',
  'qwerty', 'qwerty123', 'abc123', '111111', '000000', 'iloveyou',
  'admin', 'admin123', 'letmein', 'welcome', 'monkey', 'dragon',
  'master', 'login', 'passw0rd', 'p@ssw0rd', '1q2w3e4r', 'qazwsx',
};

/// Estimate local guessability; the score is a hint, not proof of security.
PasswordStrength estimatePasswordStrength(String password) {
  if (password.isEmpty) {
    return const PasswordStrength(0, 0);
  }
  final lower = password.toLowerCase();
  if (_commonPasswords.contains(lower) ||
      (lower.length <= 48 && _commonPasswords.contains(lower.replaceFirst(RegExp(r'[0-9\W_]+$'), '')))) {
    return const PasswordStrength(0, 5);
  }
  // Repeating a short motif does not add independent characters.
  for (var width = 1; width <= 8 && width * 3 <= password.length; width++) {
    var i = width;
    while (i < password.length && password.codeUnitAt(i) == password.codeUnitAt(i % width)) {
      i++;
    }
    if (i == password.length) return const PasswordStrength(0, 10);
  }

  var charsetSize = 0;
  if (password.contains(RegExp(r'[a-z]'))) charsetSize += 26;
  if (password.contains(RegExp(r'[A-Z]'))) charsetSize += 26;
  if (password.contains(RegExp(r'[0-9]'))) charsetSize += 10;
  if (password.contains(RegExp(r'[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]'))) charsetSize += 32;
  if (password.contains(RegExp(r'[^\x00-\x7F]'))) charsetSize += 64;
  if (password.contains(' ')) charsetSize += 1;
  if (charsetSize == 0) return const PasswordStrength(0, 0);

  var entropy = password.length * (log(charsetSize) / ln2);

  // 重复字符惩罚：每个额外重复约减 2 位。
  final counts = <String, int>{};
  for (final rune in password.split('')) {
    counts[rune] = (counts[rune] ?? 0) + 1;
  }
  var repeats = 0;
  for (final count in counts.values) {
    if (count > 1) repeats += count - 1;
  }
  entropy -= repeats * 2;

  // 连续序列惩罚（abc、987 之类，长度 ≥3 每组减 4 位）。
  var sequences = 0;
  final codes = password.codeUnits;
  for (var i = 0; i + 2 < codes.length; i++) {
    final diff1 = codes[i + 1] - codes[i];
    final diff2 = codes[i + 2] - codes[i + 1];
    if ((diff1 == 1 && diff2 == 1) || (diff1 == -1 && diff2 == -1)) {
      sequences++;
    }
  }
  entropy -= sequences * 4;

  // 全是同一字符时直接很弱。
  if (counts.length == 1) {
    entropy = min(entropy, 10);
  }
  entropy = max(entropy, 0);

  final score = entropy < 35
      ? 0
      : entropy < 50
          ? 1
          : entropy < 70
              ? 2
              : entropy < 100
                  ? 3
                  : 4;
  return PasswordStrength(score, entropy);
}
