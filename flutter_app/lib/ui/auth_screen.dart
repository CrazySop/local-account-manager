import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../state/vault_controller.dart';
import 'app_motion.dart';
import 'form_message.dart';
import 'liquid_glass.dart';
import 'password_strength.dart';
import 'secret_field.dart';
import 'ward_icons.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});

  final VaultController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  Object? _error;
  bool _mismatch = false;
  bool _offerCopy = false;

  bool get _isSetup => widget.controller.lifecycle == VaultLifecycle.setup;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit({bool localCopy = false}) async {
    if (_busy || (localCopy && !_offerCopy)) return;
    final password = _password.text;
    if (_isSetup && password != _confirm.text) {
      setState(() { _mismatch = true; _error = null; });
      return;
    }
    setState(() {
      _busy = true;
      _offerCopy = false;
      _mismatch = false;
      _error = null;
    });
    try {
      if (_isSetup) {
        await widget.controller.createVault(password);
      } else if (localCopy) {
        await widget.controller.restoreLocalCopy(password);
      } else {
        await widget.controller.unlock(password);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error;
          _offerCopy = widget.controller.canRestoreLocalCopy;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _restoreBackup() async {
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: context.l10n.chooseBackup,
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (file == null || !mounted) {
        return;
      }
      final bytes = await file.readAsBytes();
      final backupText = utf8.decode(bytes);
      if (!mounted) return;
      final password = await _askBackupPassword();
      if (password == null || !mounted) {
        return;
      }
      setState(() {
        _busy = true;
        _mismatch = false;
        _error = null;
      });
      await widget.controller.restoreInitialBackup(backupText, password);
    } catch (error) {
      if (mounted) {
        setState(() => _error = error);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<String?> _askBackupPassword() {
    return showVaultDialog<String>(
      context: context,
      builder: (_) => const _RestorePasswordDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rekeyNotice = switch (widget.controller.passwordChange) {
      PasswordChangeStatus.none => null,
      PasswordChangeStatus.working => context.l10n.working,
      PasswordChangeStatus.changed => context.l10n.useNewMaster,
      PasswordChangeStatus.unchanged => context.l10n.useOriginalMaster,
    };
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(alignment: Alignment.center, children: [
                      const WardBadge(size: 48),
                      const Align(alignment: AlignmentDirectional.centerEnd, child: LanguageButton()),
                    ]),
                    const SizedBox(height: 10),
                    Text(
                      _isSetup ? context.l10n.setup : context.l10n.unlockTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 22),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.localOnly,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.65)),
                    ),
                    const SizedBox(height: 24),
                    if (rekeyNotice != null) Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Semantics(liveRegion: true, child: Text(rekeyNotice)),
                    ),
                    PasswordTextField(
                      controller: _password,
                      autofocus: true,
                      enabled: !_busy,
                      label: context.l10n.master,
                      hint: _isSetup ? context.l10n.passHint : context.l10n.pasteOriginal,
                      onSubmitted: (_) => _submit(),
                      onEdited: () {
                        // A different password should first be tried on the primary.
                        if (_offerCopy) setState(() { _offerCopy = false; _error = null; });
                      },
                    ),
                    if (_isSetup) ...[
                      PasswordStrengthBar(controller: _password),
                      const SizedBox(height: 12),
                      PasswordTextField(
                        controller: _confirm,
                        enabled: !_busy,
                        label: context.l10n.confirmMaster,
                        onSubmitted: (_) => _submit(),
                      ),
                    ],
                    const SizedBox(height: 4),
                    FormMessage(message: _mismatch ? context.l10n.mismatch :
                      _error == null ? null : userFacingMessage(_error!, context), examples: [
                      context.l10n.badPassword, context.l10n.mismatch, context.l10n.asciiPassword,
                    ]),
                    const SizedBox(height: 6),
                    FilledButton.icon(
                      style: glassCommitStyle(context),
                      onPressed: _busy ? null : _submit,
                      icon: StatusGlyph(_busy ? Icons.hourglass_top_rounded : _isSetup ? WardIcons.lock : WardIcons.unlock),
                      label: Text(_busy ? context.l10n.working : _isSetup ? context.l10n.createEnter : context.l10n.unlock),
                    ),
                    if (_isSetup) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _restoreBackup,
                        icon: const Icon(Icons.restore),
                        label: Text(context.l10n.restoreBackup),
                      ),
                    ],
                    if (_offerCopy && widget.controller.canRestoreLocalCopy) ...[
                      const SizedBox(height: 12),
                      Text(context.l10n.recoverLocalWarning, style: theme.textTheme.bodySmall),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => _submit(localCopy: true),
                        icon: const Icon(Icons.restore),
                        label: Text(context.l10n.recoverLocalCopy),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.lostWarning,
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RestorePasswordDialog extends StatefulWidget {
  const _RestorePasswordDialog();

  @override
  State<_RestorePasswordDialog> createState() => _RestorePasswordDialogState();
}

class _RestorePasswordDialogState extends State<_RestorePasswordDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.backupPassDialog),
    content: PasswordTextField(
      controller: _password,
      autofocus: true,
      label: context.l10n.backupPass,
      onSubmitted: (_) => Navigator.of(context).pop(_password.text),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.cancel)),
      FilledButton(onPressed: () => Navigator.of(context).pop(_password.text), child: Text(context.l10n.restore)),
    ],
  );
}
