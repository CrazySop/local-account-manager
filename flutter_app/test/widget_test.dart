import 'dart:async';
import 'dart:io';

import 'package:account_manager/core/vault_store.dart';
import 'package:account_manager/main.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryVaultStore extends VaultStore {
  MemoryVaultStore() : super(File('memory-vault.json'));

  Map<String, Object?>? envelope;

  @override
  bool get exists => envelope != null;

  @override
  Future<Map<String, Object?>?> readEnvelope() async => envelope;

  @override
  Future<void> writeEnvelope(Map<String, Object?> value, {bool rekey = false, void Function()? beforeCommit}) async {
    beforeCommit?.call();
    envelope = value;
  }
}

void main() {
  Future<(VaultController, Directory)> pumpApp(WidgetTester tester, {bool unlocked = false}) async {
    final tempDir = Directory.systemTemp.createTempSync('lam-widget-test-');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });
    final store = MemoryVaultStore();
    final controller = VaultController(store);
    addTearDown(controller.dispose);
    if (unlocked) {
      await tester.runAsync(() => controller.createVault('widget-test-password'));
    } else {
      await controller.initialize();
    }
    await tester.pumpWidget(AccountManagerApp(controller: controller));
    await tester.pumpAndSettle();
    return (controller, tempDir);
  }

  testWidgets('new vault setup screen is shown', (tester) async {
    await pumpApp(tester);

    expect(find.text('创建本地保险库'), findsOneWidget);
    expect(find.text('主密码'), findsOneWidget);
    expect(find.text('从加密备份恢复'), findsOneWidget);
  });

  testWidgets('create vault, add credential and inspect masked detail', (tester) async {
    final (controller, _) = await pumpApp(tester, unlocked: true);

    expect(find.text('记录数量'), findsOneWidget);

    await tester.tap(find.text('账号密码').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('新建账号'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '测试账号');
    await tester.enterText(fields.at(1), 'user@example.com');
    await tester.enterText(fields.at(4), ' detail-secret-password ');
    await tester.tap(find.text('保存'));
    // Vault setup used runAsync for the KDF; release its real-zone queue
    // continuation before pumping the UI's fake clock.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    for (var index = 0; index < 10; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(controller.data.entries.map((e) => e.data['title']), ['测试账号']);
    expect(find.text('测试账号'), findsOneWidget);
    await tester.tap(find.text('测试账号'));
    await tester.pumpAndSettle();

    expect(find.text('••••••••'), findsWidgets);
    expect(find.text(' detail-secret-password '), findsNothing);
    await tester.pump(const Duration(minutes: 10));
    await tester.tap(find.byTooltip('显示'));
    await tester.pump();
    await tester.pump(const Duration(minutes: 10));
    expect(find.text(' detail-secret-password '), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump(const Duration(minutes: 10));
    expect(find.text(' detail-secret-password '), findsOneWidget);
    await tester.pump(const Duration(minutes: 6));
    await tester.pump();
    expect(find.text('解锁保险库'), findsOneWidget);
    expect(find.text(' detail-secret-password ', skipOffstage: false), findsNothing);
    expect(find.byType(AlertDialog, skipOffstage: false), findsNothing);
  });

  testWidgets('unlocked vault locks after inactivity timeout', (tester) async {
    await pumpApp(tester, unlocked: true);
    expect(find.text('记录数量'), findsOneWidget);

    await tester.pump(const Duration(minutes: 16));
    await tester.pump();

    expect(find.text('解锁保险库'), findsOneWidget);
  });

  testWidgets('mobile pause locks, but opening the system file picker does not', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final (controller, _) = await pumpApp(tester, unlocked: true);
      final picked = Completer<void>();
      final picking = controller.withFilePicker(() => picked.future);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      expect(controller.isUnlocked, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      picked.complete();
      await picking;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      expect(controller.isUnlocked, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('解锁保险库'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
