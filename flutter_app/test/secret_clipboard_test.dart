import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:account_manager/main.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:account_manager/ui/secret_clipboard.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features_test.dart' show MemoryVaultStore;

void main() {
  testWidgets('expiry queued during a new copy does not erase that copy', (tester) async {
    var clipboard = '';
    final secondWrite = Completer<void>();
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        final value = (call.arguments as Map)['text'] as String;
        if (value == 'second') await secondWrite.future;
        clipboard = value;
      }
      return call.method == 'Clipboard.getData' ? {'text': clipboard} : null;
    });
    try {
      await SecretClipboard.copy('first', sensitive: true);
      final copying = SecretClipboard.copy('second', sensitive: true);
      await tester.pump(const Duration(seconds: 91));
      secondWrite.complete();
      await copying;
      await tester.pump();
      expect(clipboard, 'second');
      await tester.pump(const Duration(seconds: 91));
      expect(clipboard, '');
    } finally {
      if (!secondWrite.isCompleted) secondWrite.complete();
      await SecretClipboard.clear();
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('expiry only clears our unchanged secret, never later copied text', (tester) async {
    String? clipboard;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          clipboard = (call.arguments as Map)['text'] as String?;
          return null;
        case 'Clipboard.getData':
          return {'text': clipboard};
      }
      return null;
    });
    try {
      await SecretClipboard.copy('temporary', sensitive: true);
      expect(clipboard, 'temporary');
      await tester.pump(const Duration(seconds: 91));
      expect(clipboard, '');
      await SecretClipboard.copy('second', sensitive: true);
      clipboard = 'copied elsewhere';
      await tester.pump(const Duration(seconds: 91));
      expect(clipboard, 'copied elsewhere');
      await SecretClipboard.copy('third', sensitive: true);
      await SecretClipboard.clear();
      expect(clipboard, '');
    } finally {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('a denied read is retried after focus returns, without deleting a replacement', (t) async {
    final messenger = t.binding.defaultBinaryMessenger;
    var value = '';
    var focused = true;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') value = (call.arguments as Map)['text'] as String;
      return call.method == 'Clipboard.getData' && focused ? {'text': value} : null;
    });
    try {
      for (final replaced in [false, true]) {
        await SecretClipboard.copy('fixture', sensitive: true);
        focused = false;
        await t.pump(const Duration(seconds: 91));
        expect(value, 'fixture');
        if (replaced) value = 'another app';
        focused = true;
        await SecretClipboard.onResume();
        expect(value, replaced ? 'another app' : '');
      }
    } finally {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('Android cleanup retries only its receipt after resume, even on the locked screen', (t) async {
    const channel = MethodChannel('account_manager/secret_clipboard');
    final messenger = t.binding.defaultBinaryMessenger;
    var reads = 0;
    final calls = <MethodCall>[];
    var focused = false;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData' || call.method == 'Clipboard.setData') reads++;
      return null;
    });
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'copySensitive' ? 'receipt' : focused;
    });
    try {
      final controller = VaultController(MemoryVaultStore());
      addTearDown(controller.dispose);
      await t.runAsync(() => controller.createVault('temporary-fixture'));
      await controller.lock();
      await t.pumpWidget(AccountManagerApp(controller: controller));
      await SecretClipboard.copy('synthetic', sensitive: true);
      await SecretClipboard.onResume();
      expect(calls.map((c) => c.method), ['copySensitive']);
      for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        t.binding.handleAppLifecycleStateChanged(state);
      }
      await t.pump(const Duration(seconds: 91));
      expect(calls.map((c) => c.method), ['copySensitive', 'clearOwned']);
      focused = true;
      for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        t.binding.handleAppLifecycleStateChanged(state);
      }
      await t.pump();
      await SecretClipboard.onResume();
      expect(calls.map((c) => c.method), ['copySensitive', 'clearOwned', 'clearOwned']);
      expect(calls.skip(1).map((c) => c.arguments), ['receipt', 'receipt']);
      expect(reads, 0);
    } finally {
      await SecretClipboard.clear();
      messenger.setMockMethodCallHandler(channel, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
