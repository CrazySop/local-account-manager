import 'package:flutter/material.dart';

/// Reserve the measured, wrapped error space without exposing placeholder text
/// to assistive technology or stretching the dialog when validation runs.
class FormMessage extends StatelessWidget {
  const FormMessage({super.key, required this.message, required this.examples});
  final String? message;
  final List<String> examples;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.error);
    return Stack(alignment: AlignmentDirectional.centerStart, children: [
      for (final text in examples)
        ExcludeSemantics(child: Opacity(opacity: 0, child: RichText(
          textScaler: MediaQuery.textScalerOf(context), text: TextSpan(text: text, style: style)))),
      if (message case final text?) Semantics(liveRegion: true, child: Text(text, style: style)),
    ]);
  }
}
