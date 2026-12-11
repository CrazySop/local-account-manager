import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../state/browser_bridge.dart';
import 'copy_feedback_button.dart';

class BrowserPairDialog extends StatefulWidget {
  const BrowserPairDialog({super.key, required this.bridge});
  final BrowserBridge bridge;

  @override
  State<BrowserPairDialog> createState() => _BrowserPairDialogState();
}

class _BrowserPairDialogState extends State<BrowserPairDialog> {
  bool _starting = false;
  bool _failed = false;

  Future<void> _start() async {
    setState(() { _starting = true; _failed = false; });
    try {
      await widget.bridge.start();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.bridge,
    builder: (context, _) {
      final l = context.l10n;
      return AlertDialog(
        title: Text(l.browserLink),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.browserHelp),
          if (widget.bridge.enabled) Row(children: [
            Expanded(child: Text(l.pairCode)),
            CopyFeedbackButton(readValue: () => widget.bridge.pairingCode, sensitive: true, tooltip: l.copyPairCode),
          ]),
          if (_failed) Text(l.retry, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.close)),
          if (widget.bridge.enabled)
            OutlinedButton(onPressed: widget.bridge.stop, child: Text(l.browserStop))
          else
            FilledButton(onPressed: _starting ? null : _start, child: Text(l.browserStart)),
        ],
      );
    },
  );
}
