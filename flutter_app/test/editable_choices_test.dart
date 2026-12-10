import 'package:account_manager/core/vault_error.dart';
import 'package:account_manager/core/vault_models.dart';
import 'package:account_manager/main.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features_test.dart' show MemoryVaultStore;

void main() {
  Future<VaultController> workspace(WidgetTester tester, {bool narrow = false}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = narrow ? const Size(360, 740) : const Size(1160, 850);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = VaultController(MemoryVaultStore());
    addTearDown(c.dispose);
    await tester.runAsync(() => c.createVault('choice-test-only'));
    await tester.pumpWidget(AccountManagerApp(controller: c));
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> section(WidgetTester tester, String title, {bool narrow = false}) async {
    if (narrow) {
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
    }
    final nav = narrow
        ? find.descendant(of: find.byType(Drawer), matching: find.text(title))
        : find.text(title).first;
    await tester.tap(nav);
    await tester.pumpAndSettle();
  }

  Finder input(String key) => find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(TextFormField));

  Future<void> reveal(WidgetTester tester, Finder target) async {
    if (target.hitTestable().evaluate().isNotEmpty) return;
    if (target.evaluate().isEmpty) {
      final scroll = find.descendant(of: find.byType(Dialog), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(target, 150, scrollable: scroll);
    }
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, String label, String value) async {
    final billing = const {'支付方式', '币种', '计费周期'}.contains(label);
    await tester.tap(find.byKey(ValueKey(billing ? 'tab-billing' : 'tab-basics')));
    await tester.pumpAndSettle();
    final button = find.byTooltip('选择$label');
    await reveal(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    final option = find.widgetWithText(MenuItemButton, value);
    expect(option, findsOneWidget, reason: 'The $label menu must open on one tap and offer $value');
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pumpAndSettle();
  }

  Future<void> typeCustom(WidgetTester tester, String key, String text) async {
    final billing = const {'paymentMethod', 'currency', 'billingCycle'}.contains(key);
    await tester.tap(find.byKey(ValueKey(billing ? 'tab-billing' : 'tab-basics')));
    await tester.pumpAndSettle();
    final field = input(key);
    await reveal(tester, field);
    await tester.enterText(field, text);
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  }

  testWidgets('service-specific plans and payment presets allow manual text and round-trip canonical choices', (
    tester,
  ) async {
    final c = await workspace(tester);
    await section(tester, 'AI 订阅');
    await tester.tap(find.text('新建订阅'));
    await tester.pumpAndSettle();
    await pick(tester, '服务名称', 'ChatGPT');
    await pick(tester, '套餐', 'Plus');
    await pick(tester, '支付方式', '支付宝');
    await pick(tester, '状态', '暂停');
    await save(tester);
    var sub = c.entriesOf(VaultEntryType.subscription).single;
    expect(sub.data, containsPair('plan', 'Plus'));
    expect(sub.data, containsPair('paymentMethod', '支付宝'));
    expect(sub.data, containsPair('currency', 'USD'));
    expect(sub.data, containsPair('status', 'paused'));

    await tester.tap(find.byTooltip('更多操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    await typeCustom(tester, 'currency', 'CHF');
    await pick(tester, '服务名称', 'Claude');
    expect(
      tester
          .widget<TextField>(find.descendant(of: input('plan'), matching: find.byType(TextField)))
          .controller!
          .text,
      'Plus',
    );
    await pick(tester, '套餐', 'Max');
    await typeCustom(tester, 'plan', '部门专属年度包');
    await typeCustom(tester, 'paymentMethod', '单位代付');
    await typeCustom(tester, 'status', '试运行');
    await save(tester);
    await c.lock();
    await tester.pump();
    await tester.runAsync(() => c.unlock('choice-test-only'));
    sub = c.entriesOf(VaultEntryType.subscription).single;
    expect(sub.data['plan'], '部门专属年度包');
    expect(sub.data['paymentMethod'], '单位代付');
    expect(sub.data['status'], '试运行');
    expect(sub.data['currency'], 'CHF');
  });

  testWidgets('phone: unknown service, optional fields and a free-text fallback without selecting a suggestion', (
    tester,
  ) async {
    final c = await workspace(tester, narrow: true);
    await section(tester, 'AI 订阅', narrow: true);
    await tester.tap(find.text('新建订阅'));
    await tester.pumpAndSettle();
    await typeCustom(tester, 'serviceName', '自建服务');
    await pick(tester, '套餐', '其他（手动输入）');
    await typeCustom(tester, 'plan', '临时套餐');
    await typeCustom(tester, 'plan', '');
    await save(tester);
    final values = c.entriesOf(VaultEntryType.subscription).single.data;
    expect(values['serviceName'], '自建服务');
    expect(values.containsKey('paymentMethod'), isFalse);
    expect(values.containsKey('plan'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard can dismiss suggestions without losing typed text and select a filtered plan', (
    tester,
  ) async {
    await workspace(tester);
    await section(tester, 'AI 订阅');
    await tester.tap(find.text('新建订阅'));
    await tester.pumpAndSettle();
    final field = input('serviceName');
    await tester.enterText(field, 'Chat');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, 'ChatGPT'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, 'ChatGPT'), findsNothing);
    expect(tester.widget<TextFormField>(field).controller!.text, 'Chat');
    await tester.enterText(field, 'ChatG');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.widget<TextFormField>(field).controller!.text, 'ChatGPT');
  });

  testWidgets('imported unknown reminder rule, status and unavailable link survive unrelated editing', (
    tester,
  ) async {
    final c = await workspace(tester);
    final r = await tester.runAsync(
      () => c.saveEntry(VaultEntryType.reminder, {
        'title': '旧记录',
        'dueDate': '2030-01-15',
        'recurrence': 'vendor-rule',
        'status': '等待确认',
        'entityType': 'futureType',
        'entityId': 'missing-fixture-id',
      }),
    );
    await section(tester, '提醒与定期事项');
    expect(find.textContaining('等待确认'), findsOneWidget);
    await tester.tap(find.byTooltip('更多操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '新标题');
    await save(tester);
    final updated = c.entriesOf(VaultEntryType.reminder).single;
    expect(updated.id, r!.id);
    expect(updated.data, containsPair('title', '新标题'));
    for (final key in ['status', 'recurrence', 'entityType', 'entityId']) {
      expect(updated.data[key], r.data[key], reason: key);
    }
    expect(c.upcomingReminders(), isEmpty);
  });

  test('weekly, one-off and missing-date renewal requests have explicit outcomes', () async {
    final c = VaultController(MemoryVaultStore());
    addTearDown(c.dispose);
    await c.createVault('choice-test-only');
    const base = {'serviceName': 'fixture', 'createRenewalReminder': true};
    await expectLater(c.saveEntry(VaultEntryType.subscription, base), throwsA(isA<VaultException>()));
    expect(c.data.entries, isEmpty);
    final owner = await c.saveEntry(VaultEntryType.subscription, {
      ...base,
      'renewalDate': '2030-02-28',
      'billingCycle': 'weekly',
    });
    final id = c.upcomingReminders().single.id;
    await c.completeReminder(id);
    expect(c.upcomingReminders().single.data['dueDate'], '2030-03-07');
    await c.saveEntry(owner.type, {...base, 'renewalDate': '2030-04-17', 'billingCycle': '按项目结算'}, id: owner.id);
    final oneOff = c.upcomingReminders().single;
    expect(oneOff.id, id);
    expect(oneOff.data['dueDate'], '2030-04-17');
    expect(oneOff.data['recurrence'], 'none');
    await c.completeReminder(id);
    expect(c.upcomingReminders(), isEmpty);
  });
}
