import 'dart:async';

import 'package:account_manager/core/vault_crypto.dart';
import 'package:account_manager/l10n/language.dart';
import 'package:account_manager/main.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features_test.dart' show MemoryVaultStore;

class _DelayedRekey extends VaultController {
  _DelayedRekey() : super(MemoryVaultStore());
  final attempts = <Completer<void>>[];
  @override
  Future<void> changePassword(String currentPassword, String newPassword) {
    final result = Completer<void>();
    attempts.add(result);
    return result.future;
  }
}

void main() {
  testWidgets('F1 pending rekey blocks back/duplicate submit, preserves all fields on failure and retries', (t) async {
    final c = _DelayedRekey();
    addTearDown(c.dispose);
    await t.runAsync(() => c.createVault('fixture-only'));
    await t.pumpWidget(AccountManagerApp(controller: c));
    await t.pumpAndSettle();
    final l = t.element(find.byType(Scaffold).first).l10n;
    await t.tap(find.byTooltip(l.security).first);
    await t.pumpAndSettle();
    await t.ensureVisible(find.text(l.changeMaster));
    await t.tap(find.text(l.changeMaster));
    await t.pumpAndSettle();
    final inputs = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField));
    const values = ['old-fixture', 'new-fixture', 'new-fixture'];
    for (var i = 0; i < 3; i++) {
      await t.enterText(inputs.at(i), values[i]);
    }
    final change = find.widgetWithText(FilledButton, l.change);
    final rect = t.getRect(change);
    await t.tap(change);
    await t.pump();
    final working = find.widgetWithText(FilledButton, l.working);
    expect(t.widget<FilledButton>(working).onPressed, isNull);
    await t.tap(working);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(c.attempts, hasLength(1));
    c.attempts.single.completeError(VaultAuthenticationException());
    await t.pumpAndSettle();
    expect(find.text(l.badPassword), findsOneWidget);
    expect(t.getRect(change), rect);
    expect(t.widgetList<TextField>(inputs).map((w) => w.controller!.text), values);
    await t.enterText(inputs.first, 'corrected-fixture');
    await t.tap(change);
    await t.pump();
    expect(c.attempts, hasLength(2));
    c.attempts.last.complete();
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(l.passwordChanged), findsOneWidget);
  });
}
