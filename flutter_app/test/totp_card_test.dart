import 'package:account_manager/core/totp.dart';
import 'package:account_manager/ui/secret_clipboard.dart';
import 'package:account_manager/ui/totp_code_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('copy computes the current interval even before the next repaint', (tester) async {
    const seed = 'JBSWY3DPEHPK3PXP';
    var now = DateTime.utc(2030, 1, 1, 0, 0, 29);
    final params = parseTotp(seed)!;
    final old = params.codeAt(now);
    String? clipboard;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clipboard = (call.arguments as Map)['text'] as String;
      return call.method == 'Clipboard.getData' ? {'text': clipboard} : null;
    });
    try {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TotpCodeCard(secretText: seed, now: () => now),
          ),
        ),
      );
      await tester.tap(find.byTooltip('显示验证码'));
      await tester.pump();
      expect(find.text('${old.substring(0, 3)} ${old.substring(3)}'), findsOneWidget);
      expect(find.byType(SelectableText), findsNothing);
      now = now.add(const Duration(seconds: 1));
      await tester.tap(find.byTooltip('复制验证码'));
      await tester.pump();
      expect(clipboard, params.codeAt(now));
      expect(clipboard, isNot(old));
      await SecretClipboard.clear();
      expect(clipboard, '');
    } finally {
      params.destroy();
      await tester.pumpWidget(const SizedBox.shrink());
      await SecretClipboard.clear();
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  test('invalid OTP options do not silently become defaults', () {
    for (final option in ['digits=six', 'period=0', 'period=abc', 'secret=MZXW6', 'algorithm=']) {
      expect(parseTotp('otpauth://totp/test?secret=MZXW6&$option'), isNull);
    }
    expect(parseTotp('otpauth://totp/%FF?secret=MZXW6'), isNull);
    expect(parseTotp('MZXW=6'), isNull);
  });
}
