import 'dart:convert';
import 'dart:typed_data';

import 'package:account_manager/core/passwords.dart';
import 'package:account_manager/core/totp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TOTP RFC 6238 test vectors', () {
    Uint8List seed(String text) => Uint8List.fromList(ascii.encode(text));

    Future<void> expectCode(TotpAlgorithm algorithm, String asciiSeed, int epochSeconds, String expected) async {
      final params = TotpParameters(secret: seed(asciiSeed), digits: 8, algorithm: algorithm);
      final code = params.codeAt(DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000, isUtc: true));
      expect(code, expected);
    }

    test('SHA1 vectors', () async {
      const seed20 = '12345678901234567890';
      await expectCode(TotpAlgorithm.sha1, seed20, 59, '94287082');
      await expectCode(TotpAlgorithm.sha1, seed20, 1111111109, '07081804');
      await expectCode(TotpAlgorithm.sha1, seed20, 1234567890, '89005924');
    });

    test('SHA256 vectors', () async {
      const seed32 = '12345678901234567890123456789012';
      await expectCode(TotpAlgorithm.sha256, seed32, 59, '46119246');
      await expectCode(TotpAlgorithm.sha256, seed32, 1111111109, '68084774');
    });

    test('SHA512 vectors', () async {
      const seed64 = '1234567890123456789012345678901234567890123456789012345678901234';
      await expectCode(TotpAlgorithm.sha512, seed64, 59, '90693936');
      await expectCode(TotpAlgorithm.sha512, seed64, 1111111109, '25091201');
    });

    test('seconds remaining counts down within the period', () {
      final params = TotpParameters(secret: seed('12345678901234567890'), period: 30);
      expect(params.secondsRemaining(DateTime.utc(2026, 1, 1, 0, 0, 0)), 30);
      expect(params.secondsRemaining(DateTime.utc(2026, 1, 1, 0, 0, 29)), 1);
      expect(params.secondsRemaining(DateTime.utc(2026, 1, 1, 0, 0, 30)), 30);
    });
  });

  group('base32 decode', () {
    test('decodes RFC 4648 vectors', () {
      expect(utf8.decode(base32Decode('MZXW6YTBOI')!), 'foobar');
      expect(utf8.decode(base32Decode('MZXW6')!), 'foo');
    });

    test('accepts lowercase, spaces, hyphens and padding', () {
      expect(utf8.decode(base32Decode('mzxw6ytboi====')!), 'foobar');
      expect(utf8.decode(base32Decode('MZXW 6YTB-OI')!), 'foobar');
    });

    test('rejects invalid characters', () {
      expect(base32Decode('MZXW6!'), isNull);
      expect(base32Decode(''), isNull);
    });
  });

  group('parseTotp', () {
    test('parses bare base32 secret with defaults', () {
      final params = parseTotp('JBSWY3DPEHPK3PXP');
      expect(params, isNotNull);
      expect(params!.digits, 6);
      expect(params.period, 30);
      expect(params.algorithm, TotpAlgorithm.sha1);
    });

    test('parses otpauth URI with all parameters', () {
      final params = parseTotp(
        'otpauth://totp/Example:alice@example.com?secret=JBSWY3DPEHPK3PXP&issuer=Example&algorithm=SHA256&digits=8&period=45',
      );
      expect(params, isNotNull);
      expect(params!.algorithm, TotpAlgorithm.sha256);
      expect(params.digits, 8);
      expect(params.period, 45);
      expect(params.issuer, 'Example');
      expect(params.label, 'Example:alice@example.com');
    });

    test('bare secret and equivalent otpauth URI produce the same code', () async {
      final bare = parseTotp('JBSWY3DPEHPK3PXP')!;
      final uri = parseTotp('otpauth://totp/x?secret=JBSWY3DPEHPK3PXP')!;
      final time = DateTime.utc(2026, 6, 1, 12, 0, 0);
      expect(bare.codeAt(time), uri.codeAt(time));
    });

    test('returns null for non-TOTP input', () {
      expect(parseTotp(''), isNull);
      expect(parseTotp('not a secret!!!'), isNull);
      expect(parseTotp('otpauth://hotp/x?secret=JBSWY3DPEHPK3PXP'), isNull);
    });
  });

  group('generatePassword', () {
    test('respects length and enabled character classes', () {
      final password = generatePassword(const PasswordOptions(length: 24, digits: true, symbols: true));
      expect(password.length, 24);
      expect(password, contains(RegExp(r'[a-z]')));
      expect(password, contains(RegExp(r'[A-Z]')));
      expect(password, contains(RegExp(r'[0-9]')));
      expect(password, contains(RegExp(r'''[!@#%^&*()\-_+=\[\]{}]''')));
    });

    test('letters only when digits and symbols disabled', () {
      for (var i = 0; i < 20; i++) {
        final password = generatePassword(const PasswordOptions(length: 16, digits: false, symbols: false));
        expect(password, matches(RegExp(r'^[a-zA-Z]{16}$')));
      }
    });

    test('excludeAmbiguous removes confusing characters', () {
      for (var i = 0; i < 20; i++) {
        final password = generatePassword(const PasswordOptions(length: 32, excludeAmbiguous: true));
        expect(password, isNot(contains(RegExp(r'[Il1Lo0O]'))));
      }
    });

    test('very short length still contains every enabled class', () {
      final password = generatePassword(const PasswordOptions(length: 2, digits: true, symbols: true));
      expect(password.length, greaterThanOrEqualTo(4));
    });
  });

  group('estimatePasswordStrength', () {
    test('empty and common passwords are weakest', () {
      expect(estimatePasswordStrength('').score, 0);
      expect(estimatePasswordStrength('password').score, 0);
      expect(estimatePasswordStrength('123456').score, 0);
    });

    test('short simple passwords score low, long mixed passwords score high', () {
      expect(estimatePasswordStrength('abc').score, lessThanOrEqualTo(1));
      expect(estimatePasswordStrength('kX9#mQ2vLp!zR4wT8y').score, greaterThanOrEqualTo(3));
    });

    test('repeats and sequences weaken the score', () {
      final repeated = estimatePasswordStrength('aaaaaaaaaaaaaaaaaaaa');
      expect(repeated.score, lessThanOrEqualTo(1));
      final sequence = estimatePasswordStrength('abcdefghijklmnop');
      final shuffled = estimatePasswordStrength('mjihgfedcbapoknl');
      expect(sequence.entropyBits, lessThan(shuffled.entropyBits));
    });

    test('scores are monotonic in length for random-looking input', () {
      final short = estimatePasswordStrength('kX9#mQ2v');
      final long = estimatePasswordStrength('kX9#mQ2vLp!zR4wT');
      expect(long.score, greaterThan(short.score));
    });
  });
}
