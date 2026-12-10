import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/language.dart';
import 'app_motion.dart';
import 'secret_clipboard.dart';
import 'ward_icons.dart';

/// Confirms a completed clipboard write in place. Feedback holds no copied text.
class CopyFeedbackButton extends StatefulWidget {
  const CopyFeedbackButton({super.key, required this.readValue, required this.sensitive, this.tooltip});

  final String Function() readValue;
  final bool sensitive;
  final String? tooltip;

  @override
  State<CopyFeedbackButton> createState() => _CopyFeedbackButtonState();
}

class _CopyFeedbackButtonState extends State<CopyFeedbackButton> {
  Timer? _reset;
  bool _copied = false;

  Future<void> _copy() async {
    try {
      await SecretClipboard.copy(widget.readValue(), sensitive: widget.sensitive);
      if (!mounted) return;
      _reset?.cancel();
      setState(() => _copied = true);
      _reset = Timer(const Duration(milliseconds: 1600), () => setState(() => _copied = false));
    } catch (_) {
      if (!mounted) return;
      _reset?.cancel();
      setState(() => _copied = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.copyFailed)));
    }
  }

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.sensitive ? context.l10n.copiedSecret : context.l10n.copied;
    return Semantics(
      liveRegion: _copied,
      child: WardButton(
        tooltip: _copied ? label : widget.tooltip ?? context.l10n.copy,
        onPressed: _copy,
        icon: StatusGlyph(
          _copied ? WardIcons.done : WardIcons.copy,
          color: _copied ? Theme.of(context).colorScheme.primary : null,
        ),
      ),
    );
  }
}
