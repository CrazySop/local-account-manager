import 'dart:async';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SecretClipboard {
  static const _android = MethodChannel('account_manager/secret_clipboard');
  static const _lifetime = Duration(seconds: 90);
  static Timer? _timer;
  static Hash? _fingerprint;
  static String? _androidToken;
  static DateTime? _expires;
  static bool _retry = false;
  static int _generation = 0;
  static Future<void>? _tail;

  static Future<void> _ordered(Future<void> Function() task) async {
    final previous = _tail;
    final done = Completer<void>();
    _tail = done.future;
    try {
      if (previous != null) await previous;
      await task();
    } finally {
      if (identical(_tail, done.future)) _tail = null;
      done.complete();
    }
  }

  static Future<void> copy(String value, {required bool sensitive}) => _ordered(() async {
    String? token;
    Hash? fingerprint;
    if (sensitive && defaultTargetPlatform == TargetPlatform.android) {
      // Never fall back to a write without the system's sensitive flag.
      token = await _android.invokeMethod<String>('copySensitive', value);
      if (token == null) throw StateError('Missing clipboard receipt');
    } else {
      fingerprint = sensitive ? await Sha256().hash(utf8.encode(value)) : null;
      await Clipboard.setData(ClipboardData(text: value));
    }
    final generation = ++_generation;
    _timer?.cancel();
    _fingerprint = fingerprint;
    _androidToken = token;
    _retry = false;
    _expires = sensitive ? DateTime.now().add(_lifetime) : null;
    if (sensitive) _timer = Timer(_lifetime, () => _clear(generation));
  });

  static Future<void> clear() => _clear(null);

  static Future<void> onResume() {
    final expires = _expires;
    if (_retry || (expires != null && !DateTime.now().isBefore(expires))) {
      return _clear(_generation);
    }
    return Future.value();
  }

  static Future<void> _clear(int? generation) => _ordered(() async {
    if (generation != null && _generation != generation) return;
    _timer?.cancel();
    if (_expires == null) return;
    _retry = true;
    try {
      if (_androidToken case final String token) {
        if (await _android.invokeMethod<bool>('clearOwned', token) != true) return;
      } else {
        final value = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
        if (value == null) return;
        if (await Sha256().hash(utf8.encode(value)) == _fingerprint) {
          await Clipboard.setData(const ClipboardData(text: ''));
        }
      }
      _androidToken = null;
      _fingerprint = null;
      _expires = null;
      _retry = false;
    } on PlatformException {
      // A denied read is not evidence that the clip was replaced.
    }
  });
}
