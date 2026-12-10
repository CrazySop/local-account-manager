import 'package:account_manager/l10n/language.dart';
import 'package:account_manager/ui/secret_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('password visibility changes immediately; its named hit target does not move or edit the value', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 740);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    final value = TextEditingController(text: 'fixture-Only');
    addTearDown(value.dispose);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: Builder(builder: (context) =>
      MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true, textScaler: TextScaler.linear(1.5)),
        child: PasswordTextField(controller: value, label: context.l10n.master)),
    ))));
    final l = t.element(find.byType(TextField)).l10n;
    final show = find.byTooltip(l.showPassword);
    final bounds = t.getRect(show);
    expect(bounds.width, greaterThanOrEqualTo(44));
    expect(bounds.height, greaterThanOrEqualTo(44));
    expect(t.widget<EditableText>(find.byType(EditableText)).obscureText, isTrue);
    await t.tap(show);
    await t.pump();
    final hide = find.byTooltip(l.hidePassword);
    expect(t.getRect(hide), bounds);
    expect(t.widget<EditableText>(find.byType(EditableText)).obscureText, isFalse);
    await t.tap(hide);
    await t.pump();
    expect(t.widget<EditableText>(find.byType(EditableText)).obscureText, isTrue);
    expect(value.text, 'fixture-Only');
  });
}
