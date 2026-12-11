import 'dart:convert';
import 'dart:io';

import 'package:account_manager/core/vault_error.dart';
import 'package:account_manager/core/vault_models.dart';
import 'package:account_manager/l10n/amount_input.dart';
import 'package:account_manager/l10n/app_localizations.dart';
import 'package:account_manager/l10n/language.dart';
import 'package:account_manager/main.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:account_manager/ui/entry_config.dart';
import 'package:account_manager/ui/entry_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features_test.dart' show MemoryVaultStore;

void main() {
  Future<VaultController> open(WidgetTester t, LanguagePreference language, {Size size = const Size(1040, 680)}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    final c = VaultController(MemoryVaultStore());
    addTearDown(c.dispose);
    await t.runAsync(() => c.createVault('only-test-vault'));
    await t.pumpWidget(AccountManagerApp(controller: c, language: language));
    await t.pumpAndSettle();
    return c;
  }

  test('all supported catalogs have identical keys; system locale resolution respects Chinese scripts', () {
    final catalogs = Directory('lib/l10n').listSync().whereType<File>().where((f) => f.path.endsWith('.arb'));
    final expected = languageNames.keys.toSet();
    for (final file in catalogs) {
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      expect(expected.remove((data['@@locale'] as String).replaceAll('_', '-')), isTrue);
      final reference = jsonDecode(File('lib/l10n/app_zh.arb').readAsStringSync()) as Map<String, dynamic>;
      expect(data.keys.where((k) => !k.startsWith('@')).toSet(), reference.keys.where((k) => !k.startsWith('@')).toSet());
    }
    expect(expected, isEmpty);
    expect(resolveLanguage([const Locale('zh', 'TW')], AppLocalizations.supportedLocales).scriptCode, 'Hant');
    expect(resolveLanguage([const Locale('it'), const Locale('de', 'AT')], AppLocalizations.supportedLocales).languageCode, 'de');
  });

  test('preference writes only the last selected UI tag, not vault data', () async {
    final temp = Directory.systemTemp.createTempSync('ui-pref-test-');
    final file = File('${temp.path}/preference.txt');
    addTearDown(() { if (file.existsSync()) file.deleteSync(); temp.deleteSync(); });
    final p = LanguagePreference(file: file);
    await Future.wait([p.select('ja'), p.select('zh-Hant'), p.select('en')]);
    expect(file.readAsStringSync(), 'en');
  });

  testWidgets('language menu changes an unlocked workspace in place; credential text remains verbatim', (t) async {
    final p = LanguagePreference();
    final c = await open(t, p);
    await t.runAsync(() => c.saveEntry(VaultEntryType.credential, {'title':'未命名', 'username':'备注'}));
    await t.tap(find.text('账号密码').first);
    await t.pumpAndSettle();
    final envelope = c.store is MemoryVaultStore ? (c.store as MemoryVaultStore).envelope : null;
    await t.tap(find.byTooltip('界面语言'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(CheckedPopupMenuItem<String>, 'English'));
    await t.pumpAndSettle();
    expect(find.text('New login'), findsOneWidget);
    expect(find.text('未命名'), findsOneWidget);
    expect(identical((c.store as MemoryVaultStore).envelope, envelope), isTrue);
    expect(c.isUnlocked, isTrue);
  });

  for (final tag in ['zh', 'en', 'de']) {
    testWidgets('$tag: change password reserves wrapped validation space including the strength meter', (t) async {
      final p = LanguagePreference(initial: tag);
      await open(t, p, size: const Size(390, 844));
      final l = t.element(find.byType(Scaffold).first).l10n;
      await t.tap(find.byTooltip(l.security));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text(l.changeMaster));
      await t.tap(find.text(l.changeMaster));
      await t.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      final button = find.widgetWithText(FilledButton, l.change);
      final box = t.getRect(find.descendant(of: dialog, matching: find.byType(Material)).first);
      final action = t.getRect(button);
      await t.tap(button);
      await t.pumpAndSettle();
      expect(find.text(l.newShort), findsOneWidget);
      expect(t.getRect(button), action);
      await t.enterText(find.byType(TextField).at(1), 'only-test-next');
      await t.tap(button);
      await t.pumpAndSettle();
      expect(find.text(l.newMismatch), findsOneWidget);
      expect(t.getRect(find.descendant(of: dialog, matching: find.byType(Material)).first), box);
      expect(t.getRect(button), action);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('all locales localize both calendar and text entry; vault dates stay ISO', (t) async {
    final p = LanguagePreference();
    final c = await open(t, p);
    await t.runAsync(() => c.saveEntry(VaultEntryType.reminder, {
      'title': 'Demo', 'dueDate': '2030-12-10', 'status': 'open', 'recurrence':'none',
    }));
    for (final tag in languageNames.keys) {
      await p.select(tag);
      await t.pumpAndSettle();
      final ctx = t.element(find.byType(Scaffold).first);
      final l = ctx.l10n;
      final m = MaterialLocalizations.of(ctx);
      expect(l.localeName.replaceAll('_','-'), tag);
      if (tag != 'en') expect(m.datePickerHelpText, isNot('Select date'));
      editEntry(ctx, c, reminderConfig, entry: c.entriesOf(VaultEntryType.reminder).single);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('tab-schedule')));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip(l.chooseDate));
      await t.pumpAndSettle();
      expect(find.text(m.datePickerHelpText), findsOneWidget);
      await t.tap(find.byTooltip(m.inputDateModeButtonLabel));
      await t.pumpAndSettle();
      expect(find.byType(InputDatePickerFormField), findsOneWidget);
      await t.tap(find.text(m.okButtonLabel));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, l.save));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 35)));
      await t.pumpAndSettle();
      expect(c.entriesOf(VaultEntryType.reminder).single.data['dueDate'], '2030-12-10');
      expect(t.takeException(), isNull);
      // Saving increments the revision. The next iteration must open current data.
      if (tag != languageNames.keys.last) {
        expect(find.byType(EntryEditorDialog), findsNothing);
      }
    }
  });

  testWidgets('swipe workspaces; an invalid hidden tab is revealed and no partial entry is saved', (t) async {
    final p = LanguagePreference(initial:'en');
    final c = await open(t, p, size: const Size(360, 740));
    await t.fling(find.byType(Scaffold).first, const Offset(-230, 0), 600);
    await t.pumpAndSettle();
    expect(find.text('Search').first, findsOneWidget);
    await t.tap(find.byTooltip('AI subscriptions').first);
    await t.pumpAndSettle();
    await t.tap(find.text('New subscription'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'Fixture service');
    final button = find.widgetWithText(FilledButton, 'Save');
    final footer = t.getRect(button);
    final page = t.getRect(find.byType(TabBarView));
    await t.flingFrom(Offset(page.right - 7, page.center.dy), const Offset(-260,0), 650);
    await t.pumpAndSettle();
    expect(t.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);
    expect(t.getRect(button), footer);
    await t.tap(find.byKey(const ValueKey('tab-schedule')));
    await t.pumpAndSettle();
    await t.tap(find.byType(SwitchListTile));
    await t.tap(find.byKey(const ValueKey('tab-basics')));
    await t.pumpAndSettle();
    await t.tap(button);
    await t.pumpAndSettle();
    expect(t.widget<TabBar>(find.byType(TabBar)).controller!.index, 2);
    expect(find.textContaining('Choose a renewal date'), findsWidgets);
    expect(c.entriesOf(VaultEntryType.subscription), isEmpty);
    expect(t.getRect(button), footer);
    await t.tap(find.byKey(const ValueKey('tab-basics')));
    await t.pumpAndSettle();
    expect(find.text('Fixture service'), findsOneWidget);
  });

  testWidgets('desktop favorites panel opens the original entry and locks without retaining its dialog', (t) async {
    final c = await open(t, LanguagePreference(initial:'en'));
    await t.runAsync(() async {
      await c.saveEntry(VaultEntryType.credential, {'title':'Paper account', 'favorite':true, 'password':'only-a-fixture'});
      await c.saveEntry(VaultEntryType.bankCard, {'label':'Unpinned fixture'});
    });
    await t.pumpAndSettle();
    await t.tap(find.text('Starred'));
    await t.pumpAndSettle();
    expect(find.text('Unpinned fixture'), findsNothing);
    await t.tap(find.text('Paper account'));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('only-a-fixture'), findsNothing);
    await c.lock();
    await t.pump();
    expect(find.text('Paper account', skipOffstage: false), findsNothing);
  });

  testWidgets('narrow German editor keeps footer usable with enlarged text and an open keyboard', (t) async {
    final c = await open(t, LanguagePreference(initial:'de'), size: const Size(360,740));
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    t.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(t.view.resetViewInsets);
    final ctx = t.element(find.byType(Scaffold).first);
    editEntry(ctx, c, vpsConfig);
    await t.pumpAndSettle();
    final save = find.widgetWithText(FilledButton, ctx.l10n.save);
    expect(save.hitTestable(), findsOneWidget);
    expect(t.widget<TabBar>(find.byType(TabBar)).isScrollable, isTrue);
    final security = find.byKey(const ValueKey('tab-security'));
    await t.ensureVisible(security);
    await t.tap(security);
    await t.pumpAndSettle();
    expect(t.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);
    expect(find.text('2/4').hitTestable(), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('editor-section-menu')));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(CheckedPopupMenuItem<int>, ctx.l10n.schedule));
    await t.pumpAndSettle();
    expect(find.text('4/4').hitTestable(), findsOneWidget);
    expect(t.widget<TabBar>(find.byType(TabBar)).controller!.index, 3);
    expect(save.hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  test('amounts reject grouping, mixed separators and non-finite values', () {
    for (final invalid in ['1.234,56', '1,2,3', '1 234', 'NaN', 'Infinity', '1e999']) {
      expect(parseAmount(invalid, 'de'), isNull);
    }
    expect(parseAmount('9,99', 'en'), isNull);
    expect(parseAmount('9.99', 'de'), 9.99);
    expect(parseAmount('12.000', 'en'), 12);
    expect(parseAmount('-12.345', 'de'), isNull);
    expect(parseAmount('-12,345', 'de'), -12.345);
    expect(parseAmount('12000', 'es'), 12000);
    expect(parseAmount(displayAmount(0.000000123, 'fr'), 'fr'), 0.000000123);
  });

  Future<void> finishSave(WidgetTester t, Finder save) async {
    await t.tap(save);
    // The memory store still uses real asynchronous cryptography.
    for (var i = 0; i < 20 && find.byType(EntryEditorDialog).evaluate().isNotEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pumpAndSettle();
    }
    expect(find.byType(EntryEditorDialog), findsNothing);
  }

  for (final tag in ['de', 'fr', 'es']) {
    testWidgets('F3 $tag: invalid amount explains format; 9,99 survives save and unlock as a number', (t) async {
      final language = LanguagePreference(initial: tag);
      final c = await open(t, language);
      final entry = (await t.runAsync(() => c.saveEntry(VaultEntryType.subscription, {'serviceName':'fixture'})))!;
      final ctx = t.element(find.byType(Scaffold).first);
      final l = ctx.l10n;
      editEntry(ctx, c, subscriptionConfig, entry: entry);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('tab-billing')));
      await t.pumpAndSettle();
      final amount = find.byWidgetPredicate((w) => w is TextField && w.decoration?.labelText == l.cost);
      final save = find.widgetWithText(FilledButton, l.save);
      for (final ambiguous in ['1.234,56', '12.000']) {
        await t.enterText(amount, ambiguous);
        await t.tap(save);
        await t.pumpAndSettle();
        expect(find.textContaining(l.amountFormat), findsWidgets);
        expect(c.data.activeEntries().single.data.containsKey('cost'), false);
      }
      if (tag == 'de') {
        await language.select('en');
        await t.pumpAndSettle();
        await t.tap(find.widgetWithText(FilledButton, ctx.l10n.save));
        await t.pumpAndSettle();
        expect(find.textContaining(ctx.l10n.amountFormat), findsWidgets);
        expect(c.data.activeEntries().single.data.containsKey('cost'), false);
        await language.select(tag);
        await t.pumpAndSettle();
      }
      await t.enterText(amount, '9,99');
      await finishSave(t, save);
      await c.lock();
      await t.runAsync(() => c.unlock('only-test-vault'));
      expect(c.entriesOf(VaultEntryType.subscription).single.data['cost'], 9.99);
    });
  }

  testWidgets('an imported impossible due date stays visible and cannot complete or advance a reminder', (t) async {
    final c = await open(t, LanguagePreference(initial: 'en'));
    final source = VaultController(MemoryVaultStore());
    addTearDown(source.dispose);
    const raw = '2024-02-31';
    await t.runAsync(() async {
      await source.createVault('synthetic-import');
      await source.saveEntry(VaultEntryType.reminder, {
        'title': 'synthetic reminder', 'dueDate': raw, 'recurrence': 'monthly', 'status': 'open',
      });
      await c.importBackup(await source.exportText(), 'synthetic-import', ImportMode.merge);
    });
    final entry = c.entriesOf(VaultEntryType.reminder).single;
    final ctx = t.element(find.byType(Scaffold).first);
    expect(displayDate(ctx, entry.data['dueDate'] as String), raw);
    await t.runAsync(() async {
      await expectLater(c.completeReminder(entry.id), throwsA(isA<VaultException>()));
      await c.lock();
      await c.unlock('only-test-vault');
    });
    final reopened = c.entriesOf(VaultEntryType.reminder).single;
    expect(reopened.data, entry.data);
    expect(reopened.revision, entry.revision);
    editEntry(ctx, c, reminderConfig, entry: reopened);
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, ctx.l10n.save));
    await t.pumpAndSettle();
    expect(find.textContaining(ctx.l10n.invalidDate), findsWidgets);
    expect(find.text(raw), findsWidgets);
  });

  testWidgets('F5 dashboard excludes known inactive statuses; clearing an optional date removes only that date', (t) async {
    final c = await open(t, LanguagePreference(initial: 'en'));
    final day = DateTime.now().toIso8601String().split('T').first;
    await t.runAsync(() async {
      for (final status in ['active','paused','cancelled','custom']) {
        await c.saveEntry(VaultEntryType.subscription, {'serviceName':status, 'renewalDate':day, 'status':status});
      }
      for (final status in ['active','stopped','retired']) {
        await c.saveEntry(VaultEntryType.vpsServer, {'name':status, 'renewalDate':day, 'status':status});
      }
    });
    await t.pumpAndSettle();
    final ctx = t.element(find.byType(Scaffold).first);
    final l = ctx.l10n;
    final metric = find.ancestor(of: find.text(l.renewMonth), matching: find.byType(InkWell)).first;
    expect(find.descendant(of: metric, matching: find.text('3')), findsOneWidget);
    final entry = c.entriesOf(VaultEntryType.subscription).firstWhere((e) => e.data['status'] == 'active');
    editEntry(ctx, c, subscriptionConfig, entry: entry);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('tab-schedule')));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip(l.clearDate));
    await t.pumpAndSettle();
    await finishSave(t, find.widgetWithText(FilledButton, l.save));
    expect(find.descendant(of: metric, matching: find.text('2')), findsOneWidget);
    expect(c.entriesOf(VaultEntryType.subscription).firstWhere((e) => e.id == entry.id).data.containsKey('renewalDate'), false);
  });

  testWidgets('F8 a live locale change translates a generic plan but not a service-specific Team', (t) async {
    final p = LanguagePreference(initial:'en');
    final c = await open(t, p);
    final entries = (await t.runAsync(() async => [
      for (final plan in ['Team', '团队版']) await c.saveEntry(VaultEntryType.subscription,
          {'serviceName': plan == 'Team' ? 'Claude' : 'Fixture', 'plan':plan}),
    ]))!;
    for (final original in entries) {
      final plan = original.data['plan'] as String;
      await p.select('en');
      await t.pumpAndSettle();
      final ctx = t.element(find.byType(Scaffold).first);
      editEntry(ctx, c, subscriptionConfig, entry: original);
      await t.pumpAndSettle();
      expect(find.text('Team'), findsWidgets);
      await p.select('zh');
      await t.pumpAndSettle();
      expect(find.text(plan), findsWidgets);
      await finishSave(t, find.widgetWithText(FilledButton, ctx.l10n.save));
      expect(c.entriesOf(VaultEntryType.subscription).firstWhere((e) => e.id == original.id).data['plan'], plan);
    }
  });

  testWidgets('F10 a soft keyboard edit extends idle time but an abandoned draft still locks', (t) async {
    final c = await open(t, LanguagePreference(initial:'en'));
    editEntry(t.element(find.byType(Scaffold).first), c, credentialConfig);
    await t.pumpAndSettle();
    final first = find.byType(TextFormField).first;
    await t.showKeyboard(first);
    await t.pump(const Duration(minutes: 14));
    t.testTextInput.updateEditingValue(const TextEditingValue(text: 'synthetic draft'));
    await t.pump();
    await t.pump(const Duration(minutes: 2));
    expect(c.isUnlocked, true);
    expect(find.text('synthetic draft'), findsOneWidget);
    await t.pump(const Duration(minutes: 14));
    await t.pump();
    expect(c.isUnlocked, false);
    expect(find.byType(EntryEditorDialog, skipOffstage: false), findsNothing);
    expect(find.text('synthetic draft', skipOffstage: false), findsNothing);
  });
}
