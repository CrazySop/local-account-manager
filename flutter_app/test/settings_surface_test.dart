import 'package:account_manager/main.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:account_manager/ui/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features_test.dart' show MemoryVaultStore;

void main() {
  Future<void> open(WidgetTester tester, {Size size = const Size(1024, 620)}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final controller = VaultController(MemoryVaultStore());
    addTearDown(controller.dispose);
    await tester.runAsync(() => controller.createVault('temporary-fixture'));
    await tester.pumpWidget(AccountManagerApp(controller: controller));
    await tester.pumpAndSettle();
    if (size.width < 760) {
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('安全与备份'));
    }
    await tester.tap(find.text('安全与备份').first);
    await tester.pumpAndSettle();
  }

  String? paintedFamily(WidgetTester tester, Finder label) {
    final rich = tester.widget<RichText>(find.descendant(of: label, matching: find.byType(RichText)).first);
    return rich.text.style?.fontFamily;
  }

  for (final brightness in Brightness.values) {
    testWidgets('actual sidebar, title, field and buttons share one family ($brightness)', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await open(tester);
      for (final name in ['保险库会话', '安全工具', '无操作后自动锁定', '立即锁定', '安全与备份']) {
        for (var i = 0; i < find.text(name).evaluate().length; i++) {
          expect(paintedFamily(tester, find.text(name).at(i)), vaultFontFamily, reason: name);
        }
      }
      await tester.tap(find.text('修改主密码'));
      await tester.pumpAndSettle();
      for (final name in ['修改主密码', '取消', '修改']) {
        expect(paintedFamily(tester, find.text(name).last), vaultFontFamily, reason: name);
      }
      expect(tester.widget<EditableText>(find.byType(EditableText).first).style.fontFamily, vaultFontFamily);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('backup drawer moves continuously and can change destination mid-flight', (tester) async {
    await open(tester);
    final backup = find.text('加密备份');
    final start = tester.getCenter(backup).dy;
    expect(find.text('导出加密备份'), findsNothing);
    await tester.tap(backup);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 65));
    final midway = tester.getCenter(backup).dy;
    expect(midway, lessThan(start - 10));
    expect(find.text('导出加密备份'), findsOneWidget);
    await tester.tap(find.text('存储位置'));
    await tester.pump();
    expect(tester.getCenter(backup).dy, closeTo(midway, 1));
    await tester.pumpAndSettle();
    expect(tester.getCenter(backup).dy, lessThan(midway - 10));
    expect(find.text('导出加密备份', skipOffstage: false), findsNothing);
    expect(find.text('密码安全检查', skipOffstage: false), findsNothing);
    expect(find.text('查看第三方许可'), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
  });

  testWidgets('large text at 360 px remains reachable; reduced motion has no outgoing drawer', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester, size: const Size(360, 740));
    await tester.ensureVisible(find.text('加密备份'));
    await tester.pumpAndSettle();
    expect(find.text('加密备份').hitTestable(), findsOneWidget);
    await tester.tap(find.text('加密备份'));
    await tester.pump();
    expect(find.text('回收站', skipOffstage: false), findsNothing);
    await tester.ensureVisible(find.text('导入备份'));
    await tester.pumpAndSettle();
    expect(find.text('导入备份').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
