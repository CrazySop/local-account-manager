import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/language.dart';
import '../l10n/schema_labels.dart';
import '../core/vault_error.dart';
import 'app_motion.dart';
import 'editing_activity.dart';
import 'ward_icons.dart';

const passwordKeyboardType = TextInputType.visiblePassword;

String userFacingMessage(Object error, [BuildContext? context]) {
  final raw = _safeMessage(error);
  return context == null ? raw : schemaLabel(context.l10n, raw);
}

String _safeMessage(Object error) {
  if (error is VaultException) return error.message;
  if (error is FileSystemException) return '无法读写文件，请检查存储空间、文件权限或其他已打开的窗口';
  if (error is FormatException || error is TypeError) return '保险库或备份文件格式无效';
  return '操作未完成，请重试；如问题持续，请保留现有保险库和备份';
}

/// Windows 桌面端 IME 控制。Flutter 桌面是单窗口应用，
/// 密码框聚焦时通过平台通道摘掉窗口的 IME 上下文，失焦后恢复。
///
/// 多个密码框可能同时存在于界面（如修改密码对话框），
/// 用全局持有集合协调：只要还有一个密码框聚焦就保持禁用，
/// 避免 A 失焦恢复与 B 聚焦禁用的乱序把状态搞反。
class ImeControl {
  static const _channel = MethodChannel('account_manager/ime_control');
  static final Set<Object> _focusHolders = <Object>{};
  static bool _enabled = true;

  static void passwordFieldFocusChanged(Object token, bool focused) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) return;
    if (focused) {
      _focusHolders.add(token);
    } else {
      _focusHolders.remove(token);
    }
    scheduleMicrotask(() {
      final enabled = _focusHolders.isEmpty;
      if (_enabled != enabled) {
        _enabled = enabled;
        unawaited(_send(enabled));
      }
    });
  }

  static Future<void> _send(bool enabled) async {
    try {
      await _channel.invokeMethod('setImeEnabled', enabled);
    } on MissingPluginException {
      // Widget tests do not load the Windows runner.
    } on PlatformException {
      // Do not rewrite passwords if the system declines the IME request.
    }
  }
}

class PasswordImeScope extends StatefulWidget {
  const PasswordImeScope({super.key, required this.child});
  final Widget child;

  @override
  State<PasswordImeScope> createState() => _PasswordImeScopeState();
}

class _PasswordImeScopeState extends State<PasswordImeScope> {
  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    onFocusChange: (focused) => ImeControl.passwordFieldFocusChanged(this, focused),
    child: widget.child,
  );

  @override
  void dispose() {
    ImeControl.passwordFieldFocusChanged(this, false);
    super.dispose();
  }
}

class PasswordTextField extends StatefulWidget {
  const PasswordTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.autofocus = false,
    this.enabled,
    this.onSubmitted,
    this.onEdited,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool autofocus;
  final bool? enabled;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEdited;

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return PasswordImeScope(
      child: TextField(
        controller: widget.controller,
        obscureText: _obscure,
        autofocus: widget.autofocus,
        enabled: widget.enabled,
        keyboardType: passwordKeyboardType,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          suffixIcon: WardButton(
            tooltip: _obscure ? context.l10n.showPassword : context.l10n.hidePassword,
            icon: StatusGlyph(_obscure ? WardIcons.reveal : WardIcons.conceal),
            onPressed: widget.enabled == false ? null : () => setState(() => _obscure = !_obscure),
          ),
        ),
        onSubmitted: widget.onSubmitted,
        onChanged: (_) {
          EditingActivity.report(context);
          widget.onEdited?.call();
        },
      ),
    );
  }
}
