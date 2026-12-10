import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../l10n/language.dart';
import 'app_motion.dart';
import 'editing_activity.dart';

/// Paints an independent light field. No sampler, screenshots or application data.
class VaultLens extends StatefulWidget {
  const VaultLens({super.key, required this.base, required this.glint, this.radius = 18, this.pressure = 0});

  final Color base, glint;
  final double radius, pressure;
  static const asset = 'shaders/vault_lens.frag';

  @override
  State<VaultLens> createState() => _VaultLensState();
}

class _VaultLensState extends State<VaultLens> {
  ui.FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      // Flutter caches the compiled program; do not retain a failed or pending load.
      final program = await ui.FragmentProgram.fromAsset(VaultLens.asset);
      if (mounted) setState(() => _shader = program.fragmentShader());
    } on Exception {
      // Keep the legible, fully interactive solid surface on unsupported renderers.
    }
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
    return CustomPaint(
      painter: _LensPaint(
        highContrast ? null : _shader,
        widget.base,
        highContrast ? (widget.base.computeLuminance() > .18 ? Colors.black : Colors.white) : widget.glint,
        widget.radius,
        widget.pressure,
      ),
    );
  }
}

class _LensPaint extends CustomPainter {
  const _LensPaint(this.shader, this.base, this.glint, this.radius, this.pressure);
  final ui.FragmentShader? shader;
  final Color base, glint;
  final double radius, pressure;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final effect = shader;
    if (effect == null) {
      final shape = RRect.fromRectAndRadius(rect.deflate(.65), Radius.circular(radius));
      canvas.drawRRect(shape, Paint()..color = base);
      canvas.drawRRect(
        shape,
        Paint()
          ..color = glint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      return;
    }
    effect
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, radius)
      ..setFloat(3, pressure)
      ..setFloat(4, base.r)
      ..setFloat(5, base.g)
      ..setFloat(6, base.b)
      ..setFloat(7, glint.r)
      ..setFloat(8, glint.g)
      ..setFloat(9, glint.b);
    canvas.drawRect(rect, Paint()..shader = effect);
  }

  @override
  bool shouldRepaint(_LensPaint old) =>
      old.shader != shader ||
      old.base != base ||
      old.glint != glint ||
      old.radius != radius ||
      old.pressure != pressure;
}

/// Decoration only: FilledButton still owns focus, tap semantics and the action.
ButtonStyle glassCommitStyle(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  final base = Color.lerp(
    scheme.primary,
    scheme.brightness == Brightness.light ? Colors.black : Colors.white,
    .23,
  )!;
  return FilledButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(84, 48)).copyWith(
    backgroundBuilder: (context, states, child) {
      if (states.contains(WidgetState.disabled)) return child!;
      final active = states.contains(WidgetState.pressed)
          ? 1.0
          : states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)
          ? .48
          : 0.0;
      Widget surface(double t) => VaultLens(base: base, glint: Colors.white, pressure: t, radius: 80);
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AppMotion.reduced(context)
                  ? surface(active)
                  : TweenAnimationBuilder<double>(
                      tween: Tween(begin: active, end: active),
                      duration: AppMotion.feedback,
                      curve: AppMotion.settle,
                      builder: (_, t, _) => surface(t),
                    ),
            ),
          ),
          child!,
        ],
      );
    },
    side: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? BorderSide(color: scheme.onSurface, width: 2)
          : BorderSide.none,
    ),
  );
}

/// The clear droplet separates from the field; its hit target does not shrink.
class GlassSearchField extends StatefulWidget {
  const GlassSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.autofocus = false,
  });
  final TextEditingController controller;
  final String hint;
  final VoidCallback onChanged;
  final bool autofocus;

  @override
  State<GlassSearchField> createState() => _GlassSearchFieldState();
}

class _GlassSearchFieldState extends State<GlassSearchField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasText = widget.controller.text.isNotEmpty;
    final base = Color.lerp(scheme.surface, scheme.primary, .09)!;
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: scheme.primary.withValues(alpha: .48)),
    );
    Widget layout(double t, Widget? field) => Row(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: VaultLens(base: base, glint: scheme.surface, radius: 24),
                ),
              ),
              field!,
            ],
          ),
        ),
        // Reserve the full button inside a clipped slot, including during reversal.
        if (t > 0)
          ClipRect(
            child: Align(
              alignment: Alignment.centerRight,
              widthFactor: t,
              child: ExcludeSemantics(
                excluding: !hasText,
                child: ExcludeFocus(
                  excluding: !hasText,
                  child: IgnorePointer(
                    ignoring: !hasText,
                    child: SizedBox(
                      width: 56,
                      height: 48,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox.square(
                          dimension: 48,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              IgnorePointer(
                                child: VaultLens(
                                  base: Color.lerp(base, scheme.primary, .18)!,
                                  glint: scheme.surface,
                                  radius: 24,
                                  pressure: 1 - t,
                                ),
                              ),
                              IconButton(
                                tooltip: context.l10n.clearSearch,
                                icon: Opacity(opacity: t, child: const Icon(Icons.close_rounded, size: 19)),
                                onPressed: () {
                                  widget.controller.clear();
                                  widget.onChanged();
                                  _focus.requestFocus();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    final field = TextField(
      controller: widget.controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      decoration: InputDecoration(
        constraints: const BoxConstraints(minHeight: 48),
        prefixIcon: const Icon(Icons.search),
        hintText: widget.hint,
        filled: false,
        enabledBorder: outline,
        focusedBorder: outline.copyWith(borderSide: BorderSide(color: scheme.primary, width: 2)),
      ),
      onChanged: (_) {
        EditingActivity.report(context);
        widget.onChanged();
      },
    );
    final target = hasText ? 1.0 : 0.0;
    if (AppMotion.reduced(context)) return layout(target, field);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: target, end: target),
      duration: AppMotion.travel,
      curve: AppMotion.settle,
      child: field,
      builder: (_, t, child) => layout(t, child),
    );
  }
}
