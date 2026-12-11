import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../state/browser_bridge.dart';
import 'browser_pair_dialog.dart';
import 'form_message.dart';
import '../state/vault_controller.dart';
import 'app_motion.dart';
import 'password_strength.dart';
import 'secret_field.dart';
import 'settings_workspace.dart';
import 'vault_tools.dart' show VaultToolPage;

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller, this.browser});

  final VaultController controller;
  final BrowserBridge? browser;

  @override
  Widget build(BuildContext context) {
    return SettingsWorkspace(
      path: controller.store.path,
      onLock: controller.lock,
      onBrowser: browser == null ? null : () => showVaultDialog<void>(
        context: context, builder: (_) => BrowserPairDialog(bridge: browser!),
      ),
      onPassword: () => _changePassword(context),
      onTool: (tool) => Navigator.of(context).push(vaultPageRoute<void>(
        context, (_) => VaultToolPage(controller: controller, tool: tool),
      )),
      onExport: () => _exportBackup(context),
      onImport: () => _importBackup(context),
      onLicenses: () => showLicensePage(context: context, applicationName: context.l10n.appName),
    );
  }

  Future<void> _exportBackup(BuildContext context) async {
    try {
      final text = await controller.exportText();
      final now = DateTime.now();
      final stamp = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-'
          '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
      if (!context.mounted || !controller.isUnlocked) return;
      final uri = await controller.withFilePicker(() => FilePicker.saveFile(
        fileName: 'local-account-manager-backup-$stamp.json',
        bytes: utf8.encode(text),
        mimeType: 'application/json',
        dialogTitle: context.l10n.exportBackup,
      ));
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(uri == null ? context.l10n.exportCancelled : context.l10n.exported)),
      );
    } catch (error) {
      if (context.mounted) {
        _showError(context, error);
      }
    }
  }

  Future<void> _importBackup(BuildContext context) async {
    try {
      final file = await controller.withFilePicker(() => FilePicker.pickFile(
        dialogTitle: context.l10n.chooseBackup,
        type: FileType.custom,
        allowedExtensions: const ['json'],
      ));
      if (file == null || !context.mounted) {
        return;
      }
      final text = utf8.decode(await file.readAsBytes());
      if (!context.mounted) {
        return;
      }
      final request = await showVaultDialog<_ImportRequest>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const _ImportDialog(),
      );
      if (request == null || !context.mounted) {
        return;
      }
      await controller.importBackup(text, request.password, request.mode);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.imported)));
      }
    } catch (error) {
      if (context.mounted) {
        _showError(context, error);
      }
    }
  }

  Future<void> _changePassword(BuildContext context) async {
    final changed = await showVaultDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ChangePasswordDialog(controller),
    );
    if (changed == true && context.mounted && controller.isUnlocked) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.passwordChanged)));
    }
  }

  void _showError(BuildContext context, Object error) {
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(userFacingMessage(error, context))),
    );
  }
}

class _ImportRequest {
  const _ImportRequest(this.password, this.mode);

  final String password;
  final ImportMode mode;
}

class _ImportDialog extends StatefulWidget {
  const _ImportDialog();

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  final _password = TextEditingController();
  ImportMode _mode = ImportMode.merge;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.importTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PasswordTextField(
            controller: _password,
            autofocus: true,
            label: context.l10n.backupPass,
          ),
          const SizedBox(height: 12),
          RadioGroup<ImportMode>(
            groupValue: _mode,
            onChanged: (value) => setState(() => _mode = value ?? ImportMode.merge),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<ImportMode>(
                  value: ImportMode.merge,
                  title: Text(context.l10n.merge),
                  subtitle: Text(context.l10n.mergeHint),
                ),
                RadioListTile<ImportMode>(
                  value: ImportMode.replace,
                  title: Text(context.l10n.replace),
                  subtitle: Text(context.l10n.replaceHint),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.cancel)),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_ImportRequest(_password.text, _mode)),
          child: Text(context.l10n.importAction),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog(this.controller);
  final VaultController controller;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(canPop: !_busy, child: AlertDialog(
      title: Text(context.l10n.changeMaster),
      scrollable: true,
      content: SizedBox(width: 356, child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PasswordTextField(controller: _current, enabled: !_busy, label: context.l10n.currentMaster),
          const SizedBox(height: 12),
          PasswordTextField(controller: _next, enabled: !_busy, label: context.l10n.newMaster, hint: context.l10n.passHint),
          PasswordStrengthBar(controller: _next),
          const SizedBox(height: 12),
          PasswordTextField(controller: _confirm, enabled: !_busy, label: context.l10n.confirmNew),
          const SizedBox(height: 6),
          FormMessage(message: _error, examples: [context.l10n.newShort, context.l10n.newMismatch,
            context.l10n.badPassword, context.l10n.asciiPassword, context.l10n.otherWindow,
            context.l10n.ioError, context.l10n.retry]),
        ],
      )),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: Text(context.l10n.cancel)),
        FilledButton(onPressed: _busy ? null : _submit, child: IndexedStack(
          index: _busy ? 1 : 0, alignment: Alignment.center,
          children: [Text(context.l10n.change), Text(context.l10n.working)],
        )),
      ],
    ));
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_next.text.length < 8) {
      setState(() => _error = context.l10n.newShort);
      return;
    }
    if (_next.text != _confirm.text) {
      setState(() => _error = context.l10n.newMismatch);
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      await widget.controller.changePassword(_current.text, _next.text);
      if (mounted && widget.controller.isUnlocked) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted || !widget.controller.isUnlocked) return;
      setState(() { _busy = false; _error = userFacingMessage(error, context); });
    }
  }
}
