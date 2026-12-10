import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../core/passwords.dart';
import 'app_motion.dart';
import 'password_strength.dart';
import 'ward_icons.dart';

/// 打开密码生成器对话框。用户确认后返回生成的密码，取消返回 null。
Future<String?> showPasswordGenerator(BuildContext context) {
  return showVaultDialog<String>(
    context: context,
    builder: (_) => const _PasswordGeneratorDialog(),
  );
}

class _PasswordGeneratorDialog extends StatefulWidget {
  const _PasswordGeneratorDialog();

  @override
  State<_PasswordGeneratorDialog> createState() => _PasswordGeneratorDialogState();
}

class _PasswordGeneratorDialogState extends State<_PasswordGeneratorDialog> {
  PasswordOptions _options = const PasswordOptions();
  final _preview = TextEditingController();

  @override
  void initState() {
    super.initState();
    _regenerate();
  }

  @override
  void dispose() {
    _preview.dispose();
    super.dispose();
  }

  void _regenerate() {
    _preview.text = generatePassword(_options);
  }

  void _update(PasswordOptions options) {
    setState(() {
      _options = options;
      _regenerate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(context.l10n.generator),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InputDecorator(
              decoration: InputDecoration(
                labelText: context.l10n.generated,
                suffixIcon: WardButton(
                  tooltip: context.l10n.regenerate,
                  icon: const Icon(WardIcons.regenerate),
                  onPressed: () => setState(_regenerate),
                ),
              ),
              child: Text(_preview.text, key: const ValueKey('password-preview'), style: theme.textTheme.titleMedium),
            ),
            PasswordStrengthBar(controller: _preview),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(context.l10n.length(_options.length), style: theme.textTheme.bodyMedium),
                Expanded(
                  child: Slider(
                    value: _options.length.toDouble(),
                    min: 8,
                    max: 64,
                    divisions: 56,
                    label: '${_options.length}',
                    onChanged: (value) => _update(_options.copyWith(length: value.round())),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.digits),
              value: _options.digits,
              onChanged: (value) => _update(_options.copyWith(digits: value)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.symbols),
              value: _options.symbols,
              onChanged: (value) => _update(_options.copyWith(symbols: value)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.excludeSimilar),
              subtitle: Text(context.l10n.similarHint),
              value: _options.excludeAmbiguous,
              onChanged: (value) => _update(_options.copyWith(excludeAmbiguous: value)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.cancel)),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_preview.text),
          child: Text(context.l10n.usePassword),
        ),
      ],
    );
  }
}
