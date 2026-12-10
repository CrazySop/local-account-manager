import 'package:flutter/material.dart';

/// Original password-tool glyphs, optically aligned on a 24-unit grid.
abstract final class WardIcons {
  static const _family = 'WardActions';
  static const credential = IconData(0xe901, fontFamily: _family);
  static const lock = IconData(0xe902, fontFamily: _family);
  static const unlock = IconData(0xe903, fontFamily: _family);
  static const reveal = IconData(0xe904, fontFamily: _family);
  static const conceal = IconData(0xe905, fontFamily: _family);
  static const generate = IconData(0xe906, fontFamily: _family);
  static const regenerate = IconData(0xe907, fontFamily: _family);
  static const copy = IconData(0xe908, fontFamily: _family);
  static const done = IconData(0xe909, fontFamily: _family);
  static const audit = IconData(0xe90a, fontFamily: _family);
  static const rekey = IconData(0xe90b, fontFamily: _family);
  static const otp = IconData(0xe90c, fontFamily: _family);
}

class WardBadge extends StatelessWidget {
  const WardBadge({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/ward-badge.png', width: size, height: size,
    filterQuality: FilterQuality.medium, excludeFromSemantics: true,
  );
}

/// Only the ink is compact. Keyboard focus, tooltip and tap area stay Material.
class WardButton extends StatelessWidget {
  const WardButton({super.key, required this.tooltip, required this.onPressed, required this.icon});

  final String tooltip;
  final VoidCallback? onPressed;
  final Widget icon;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip, onPressed: onPressed, icon: icon,
    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    visualDensity: VisualDensity.standard,
  );
}
