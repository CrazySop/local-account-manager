import 'package:flutter/material.dart';

/// Motion for the unlocked workspace. Never transition between vault sessions.
abstract final class AppMotion {
  static const feedback = Duration(milliseconds: 140);
  static const travel = Duration(milliseconds: 220);
  static const settle = Cubic(0.22, 1, 0.36, 1);
  static const reveal = Duration(milliseconds: 340);
  static const unfold = Cubic(0.25, 0.72, 0.24, 1);

  static bool reduced(BuildContext context) => MediaQuery.disableAnimationsOf(context);

  static Duration duration(BuildContext context, Duration normal) => reduced(context) ? Duration.zero : normal;
}

/// Only the incoming section is mounted. Rebuilding it does not replay its entry.
class SectionArrival extends StatelessWidget {
  const SectionArrival({super.key, required this.direction, required this.child});

  final int direction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      duration: AppMotion.reveal,
      curve: AppMotion.unfold,
      tween: Tween(begin: 0, end: 1),
      child: child,
      builder: (_, t, body) => Transform.translate(
        offset: Offset(0, direction * 26 * (1 - t)),
        child: Opacity(opacity: 0.45 + 0.55 * t, child: body),
      ),
    );
  }
}

/// Animate the glyph rather than replacing its button, focus node or hit area.
class StatusGlyph extends StatelessWidget {
  const StatusGlyph(this.icon, {super.key, this.color});

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(icon, key: ValueKey(icon), color: color);
    if (AppMotion.reduced(context)) return glyph;
    return AnimatedSwitcher(
      duration: AppMotion.feedback,
      switchInCurve: AppMotion.settle,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: animation.drive(Tween(begin: 0.82, end: 1.0)), child: child),
      ),
      child: glyph,
    );
  }
}

/// Interpolate only the meter, not the text/value it describes.
class MotionMeter extends StatelessWidget {
  const MotionMeter({super.key, required this.value, required this.builder});

  final double value;
  final Widget Function(double) builder;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return builder(value);
    return TweenAnimationBuilder<double>(
      duration: AppMotion.feedback,
      curve: Curves.easeOut,
      tween: Tween(begin: value, end: value),
      builder: (_, t, _) => builder(t),
    );
  }
}

/// An in-window Material dialog: focus, back/Escape and the modal barrier stay native.
Future<T?> showVaultDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  return navigator.push(
    _VaultDialogRoute<T>(
      context: context,
      builder: builder,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierDismissible: barrierDismissible,
      reduced: AppMotion.reduced(context),
    ),
  );
}

class _VaultDialogRoute<T> extends DialogRoute<T> {
  _VaultDialogRoute({
    required super.context,
    required super.builder,
    required super.themes,
    required super.barrierDismissible,
    required this.reduced,
  }) : super(
         traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
         animationStyle: reduced
             ? AnimationStyle.noAnimation
             : const AnimationStyle(
                 duration: AppMotion.travel,
                 curve: Curves.easeOut,
                 reverseCurve: Curves.easeIn,
               ),
       );

  final bool reduced;

  @override
  Duration get reverseTransitionDuration => reduced ? Duration.zero : AppMotion.feedback;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (reduced || AppMotion.reduced(context)) return child;
    final scale = animation.drive(CurveTween(curve: AppMotion.unfold)).drive(Tween(begin: 0.945, end: 1.0));
    return super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      ScaleTransition(scale: scale, child: child),
    );
  }
}

/// Keep native phone back gestures; desktop tool pages have a short depth transition.
PageRoute<T> vaultPageRoute<T>(BuildContext context, WidgetBuilder builder) {
  final reduced = AppMotion.reduced(context);
  final platform = Theme.of(context).platform;
  if (!reduced &&
      (platform == TargetPlatform.iOS || platform == TargetPlatform.android || platform == TargetPlatform.macOS)) {
    return MaterialPageRoute<T>(builder: builder);
  }
  return PageRouteBuilder<T>(
    transitionDuration: reduced ? Duration.zero : AppMotion.travel,
    reverseTransitionDuration: reduced ? Duration.zero : AppMotion.feedback,
    pageBuilder: (context, _, _) => builder(context),
    transitionsBuilder: (context, animation, _, page) {
      if (reduced || AppMotion.reduced(context)) return page;
      final t = animation.drive(CurveTween(curve: AppMotion.settle));
      return FadeTransition(
        opacity: t,
        child: SlideTransition(
          position: t.drive(Tween(begin: const Offset(0.018, 0), end: Offset.zero)),
          child: page,
        ),
      );
    },
  );
}
