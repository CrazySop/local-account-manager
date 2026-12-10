import 'dart:async';

import 'package:account_manager/core/vault_models.dart';
import 'package:account_manager/main.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:account_manager/ui/app_motion.dart';
import 'package:account_manager/ui/copy_feedback_button.dart';
import 'package:account_manager/ui/entry_config.dart';
import 'package:account_manager/ui/entry_search.dart';
import 'package:account_manager/ui/secret_clipboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features_test.dart' show MemoryVaultStore;

class _CountedController extends VaultController {
  _CountedController() : super(MemoryVaultStore());
  int sortedReads = 0;

  @override
  List<VaultEntry> entriesOf(VaultEntryType type) {
    sortedReads++;
    return super.entriesOf(type);
  }
}

void main() {
  Future<VaultController> workspace(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1080, 720);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = VaultController(MemoryVaultStore());
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.createVault('temporary-fixture');
      await controller.saveEntry(VaultEntryType.credential, {'title': '演示条目', 'password': 'synthetic-only'});
    });
    await tester.pumpWidget(AccountManagerApp(controller: controller));
    await tester.pumpAndSettle();
    return controller;
  }

  testWidgets('selection retargets in flight without keeping the old page mounted', (tester) async {
    await workspace(tester);
    final indicator = find.byKey(const ValueKey('section-lens'));
    final start = tester.getCenter(indicator).dy;
    await tester.tap(find.text('安全与备份'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 45));
    final midway = tester.getCenter(indicator).dy;
    expect(midway, greaterThan(start));
    expect(midway, lessThan(tester.getCenter(find.text('安全与备份').first).dy));
    await tester.tap(find.text('账号密码').first);
    await tester.pump();
    expect(tester.getCenter(indicator).dy, closeTo(midway, 1));
    expect(find.text('存储位置', skipOffstage: false), findsNothing);
    expect(find.text('演示条目'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.getCenter(indicator).dy, closeTo(tester.getCenter(find.text('账号密码').first).dy, 1));
  });

  testWidgets('reduce motion lands on destination immediately, including modal entry and exit', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await workspace(tester);
    await tester.tap(find.text('账号密码').first);
    await tester.pump();
    expect(find.byType(AnimatedSlide), findsNothing);
    expect(
      find.descendant(of: find.byType(SectionArrival), matching: find.byType(TweenAnimationBuilder<double>)),
      findsNothing,
    );
    await tester.tap(find.text('演示条目'));
    await tester.pump();
    final route = ModalRoute.of(tester.element(find.byType(AlertDialog)))!;
    expect(route.transitionDuration, Duration.zero);
    expect(route.reverseTransitionDuration, Duration.zero);
    await tester.tap(find.text('关闭'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog, skipOffstage: false), findsNothing);
  });

  testWidgets('lock during dialog dismissal removes even the outgoing revealed secret next frame', (tester) async {
    final controller = await workspace(tester);
    await tester.tap(find.text('账号密码').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('演示条目'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('显示'));
    await tester.pump();
    expect(find.text('synthetic-only'), findsOneWidget);
    await tester.tap(find.text('关闭'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    expect(find.byType(AlertDialog, skipOffstage: false), findsOneWidget);
    await controller.lock();
    await tester.pump();
    expect(find.text('解锁保险库'), findsOneWidget);
    expect(find.byType(AlertDialog, skipOffstage: false), findsNothing);
    expect(find.text('synthetic-only', skipOffstage: false), findsNothing);
  });

  testWidgets('copy confirmation waits for the write and repeat taps extend it in place', (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    final firstWrite = Completer<void>();
    var writes = 0;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData' && ++writes == 1) await firstWrite.future;
      return null;
    });
    try {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: CopyFeedbackButton(readValue: () => 'synthetic-only', sensitive: true)),
        ),
      );
      await tester.tap(find.byTooltip('复制'));
      await tester.pump();
      const done = '已复制，90 秒后尝试清除';
      expect(find.byTooltip(done), findsNothing);
      firstWrite.complete();
      await tester.pump();
      expect(find.byTooltip(done), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('synthetic-only'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byTooltip(done));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byTooltip(done), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 650));
      expect(find.byTooltip('复制'), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await SecretClipboard.clear();
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  test('typing reuses the sorted snapshot; saving invalidates it without indexing secrets', () async {
    final controller = _CountedController();
    addTearDown(controller.dispose);
    await controller.createVault('temporary-fixture');
    final entry = await controller.saveEntry(VaultEntryType.credential, {
      'title': 'Demo record',
      'password': 'hidden-term',
      'custom': 'hidden-term',
    });
    final lookup = EntrySearchIndex();
    List<VaultEntry> search(String q) => lookup.matching(controller, credentialConfig, q);
    expect(search('d').single.id, entry.id);
    expect(search('dem').single.id, entry.id);
    expect(search('hidden-term'), isEmpty);
    expect(controller.sortedReads, 1);
    await controller.deleteEntry(entry.id, expectedRevision: entry.revision);
    expect(search('dem'), isEmpty);
    expect(controller.sortedReads, 2);
  });
}
