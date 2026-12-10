import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:account_manager/ui/app_theme.dart';
import 'package:account_manager/ui/liquid_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets('search separates, clears and returns focus at phone width (reduced=$reduced)', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        disableAnimations: reduced,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final ctrl = TextEditingController();
      addTearDown(ctrl.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 312,
              child: StatefulBuilder(
                builder: (_, update) =>
                    GlassSearchField(controller: ctrl, hint: '搜索', onChanged: () => update(() {})),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final field = find.byType(TextField);
      final clear = find.byTooltip('清除搜索');
      final idle = tester.getSize(field).width;
      expect(clear, findsNothing);
      await tester.enterText(field, '示例');
      await tester.pump();
      if (!reduced) {
        await tester.pump(const Duration(milliseconds: 40));
        final width = tester.getSize(field).width;
        expect(width, inExclusiveRange(idle - 56, idle));
        await tester.pumpAndSettle();
      }
      expect(tester.getSize(field).width, idle - 56);
      expect(tester.getSize(clear), const Size.square(48));
      await tester.tap(clear);
      await tester.pump();
      expect(ctrl.text, isEmpty);
      expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      await tester.enterText(field, '再次输入');
      await tester.pumpAndSettle();
      expect(ctrl.text, '再次输入');
      expect(clear.hitTestable(), findsOneWidget);
    });
  }

  testWidgets('bundled lens paints varying light without a backdrop; high contrast paints a solid face', (
    tester,
  ) async {
    final boundary = GlobalKey();
    const base = Color(0xFF305F61);
    await tester.runAsync(() => ui.FragmentProgram.fromAsset(VaultLens.asset));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.light),
        home: Center(
          child: RepaintBoundary(
            key: boundary,
            child: const SizedBox(
              width: 160,
              height: 48,
              child: VaultLens(base: base, glint: Colors.white, radius: 24),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<Uint8List?> pixels() => tester.runAsync(() async {
      final box = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage();
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        image.dispose();
      }
    });
    int red(Uint8List data, int x) => data[(24 * 160 + x) * 4];
    final glass = (await pixels())!;
    expect(red(glass, 118), greaterThan(red(glass, 42) + 12));
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      highContrast: true,
    );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpAndSettle();
    final solid = (await pixels())!;
    expect(red(solid, 118), 0x30);
    expect(red(solid, 42), 0x30);
  });
}
