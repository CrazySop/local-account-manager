import 'dart:io';

import 'package:account_manager/core/vault_error.dart';
import 'package:account_manager/ui/secret_field.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI only displays messages intended for users', () {
    expect(userFacingMessage(const VaultException('主密码至少需要 8 个字符')), '主密码至少需要 8 个字符');
    for (final error in [
      const FileSystemException('private-path'),
      Exception('private-path'),
      StateError('private-path'),
      const FormatException('private-path'),
    ]) {
      expect(userFacingMessage(error), isNot(contains('private-path')));
    }
  });

  testWidgets('legacy Unicode is preserved; Windows IME follows focus, not timers', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final calls = <Object?>[];
    const channel = MethodChannel('account_manager/ime_control');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.arguments);
      return null;
    });
    final first = TextEditingController();
    final second = TextEditingController();
    try {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                PasswordTextField(controller: first, label: '原密码'),
                PasswordTextField(controller: second, label: '确认'),
                const TextField(),
              ],
            ),
          ),
        ),
      );
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), ' 中文 pass ');
      await tester.pump();
      expect(first.text, ' 中文 pass ');
      await tester.tap(fields.at(1));
      await tester.pump(const Duration(seconds: 2));
      expect(calls, [false]);
      await tester.tap(fields.at(2));
      await tester.pump();
      expect(calls, [false, true]);
    } finally {
      await tester.pumpWidget(const SizedBox());
      first.dispose();
      second.dispose();
      messenger.setMockMethodCallHandler(channel, null);
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
