import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import '../core/browser_origin.dart';
import '../core/vault_error.dart';
import '../core/vault_models.dart';
import 'vault_controller.dart';

class BrowserBridge extends ChangeNotifier {
  BrowserBridge(this.vault) { vault.addListener(_onVault); }

  static const extension = 'chrome-extension://glcgdojepbmoappobeecpjigbijfglcm';
  static const route = '/v1/browser';
  static const _maxBody = 64 * 1024;
  final VaultController vault;
  final _cipher = AesGcm.with256bits();
  final _seen = <String>{};
  HttpServer? _server;
  SecretKeyData? _key;
  Timer? _timer;
  DateTime? _deadline;
  int _epoch = 0;
  bool _starting = false;
  bool _busy = false;

  bool get enabled => _key != null && vault.isUnlocked && DateTime.now().isBefore(_deadline!);
  String get pairingCode => enabled
      ? '${_server!.port}.${base64Url.encode(_key!.bytes).replaceAll('=', '')}' : '';

  Future<void> start() async {
    if (!vault.isUnlocked || _starting || enabled) return;
    stop();
    _starting = true;
    final epoch = _epoch;
    try {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      if (epoch != _epoch || !vault.isUnlocked) {
        await server.close(force: true);
        return;
      }
      server.idleTimeout = const Duration(seconds: 5);
      _server = server;
      _key = SecretKeyData.randomWithBuffer(Uint8List(32));
      _deadline = DateTime.now().add(const Duration(minutes: 15));
      _timer = Timer(const Duration(minutes: 15), stop);
      server.listen((request) => unawaited(_serve(request, epoch)), onError: (Object _) {
        if (_epoch == epoch) stop();
      });
      notifyListeners();
    } finally {
      if (_epoch == epoch) _starting = false;
    }
  }

  void _onVault() {
    if (!vault.isUnlocked && (_starting || _key != null)) stop();
  }

  void stop() {
    _epoch++;
    _starting = false;
    _busy = false;
    _timer?.cancel();
    _timer = null;
    _key?.destroy();
    _key = null;
    _deadline = null;
    _seen.clear();
    final server = _server;
    _server = null;
    if (server != null) {
      unawaited(server.close(force: true));
      notifyListeners();
    }
  }

  @override
  void dispose() {
    vault.removeListener(_onVault);
    stop();
    super.dispose();
  }

  void _check(int epoch) {
    if (_epoch != epoch || !enabled) throw const FormatException();
  }

  Future<void> _serve(HttpRequest req, int epoch) async {
    final res = req.response;
    var ownsSlot = false;
    try {
      _check(epoch);
      if (req.requestedUri.authority != '127.0.0.1:${_server!.port}' ||
          req.uri.toString() != route || req.headers.value('origin') != extension) {
        throw const FormatException();
      }
      res.headers.set('Access-Control-Allow-Origin', extension);
      res.headers.set('Cache-Control', 'no-store');
      if (req.method == 'OPTIONS') {
        res.headers.set('Access-Control-Allow-Methods', 'POST');
        res.headers.set('Access-Control-Allow-Headers', 'Content-Type');
        res.headers.set('Access-Control-Allow-Private-Network', 'true');
        res.statusCode = HttpStatus.noContent;
        return;
      }
      if (req.method != 'POST' || req.headers.contentType?.mimeType != 'application/json' ||
          req.contentLength <= 0 || req.contentLength > _maxBody) {
        throw const FormatException();
      }
      if (_busy) { res.statusCode = HttpStatus.tooManyRequests; return; }
      _busy = ownsSlot = true;
      final body = BytesBuilder(copy: false);
      await for (final chunk in req.timeout(const Duration(seconds: 4))) {
        _check(epoch);
        if (body.length + chunk.length > _maxBody) throw const FormatException();
        body.add(chunk);
      }
      final packet = jsonDecode(utf8.decode(body.takeBytes())) as Map;
      final nonceText = packet['n'] as String;
      final nonce = base64.decode(nonceText);
      final boxed = base64.decode(packet['box'] as String);
      if (nonce.length != 12 || base64.encode(nonce) != nonceText || _seen.contains(nonceText) ||
          boxed.length < 16) {
        throw const FormatException();
      }
      _check(epoch);
      final key = _key!;
      final message = await _cipher.decrypt(SecretBox.fromConcatenation([...nonce, ...boxed],
          nonceLength: 12, macLength: 16), secretKey: key, aad: utf8.encode('lam/1/request'));
      _check(epoch);
      if (_seen.length >= 2048) { stop(); return; }
      _seen.add(nonceText);
      final Map command;
      try {
        command = jsonDecode(utf8.decode(message)) as Map;
      } finally {
        message.fillRange(0, message.length, 0);
      }
      final reply = await _dispatch(command, epoch);
      _check(epoch);
      final clear = utf8.encode(jsonEncode(reply));
      final SecretBox result;
      try {
        result = await _cipher.encrypt(clear, secretKey: key, aad: utf8.encode('lam/1/reply/$nonceText'));
      } finally {
        clear.fillRange(0, clear.length, 0);
      }
      _check(epoch);
      res.headers.contentType = ContentType.json;
      res.write(jsonEncode({'n': base64.encode(result.nonce),
        'box': base64.encode([...result.cipherText, ...result.mac.bytes])}));
    } catch (_) {
      res.statusCode = HttpStatus.forbidden;
    } finally {
      if (ownsSlot && _epoch == epoch) _busy = false;
      try { await res.close(); } on IOException { /* Peer closed the popup. */ }
    }
  }

  Future<Map<String, Object?>> _dispatch(Map command, int epoch) async {
    final origin = command['origin'];
    if (origin is! String || browserOrigin(origin) != origin) throw const FormatException();
    final rows = vault.entriesOf(VaultEntryType.credential).where((e) => browserOrigin(e.data['url']) == origin);
    switch (command['op']) {
      case 'list':
        return {'rows': [for (final e in rows.take(100)) {
          'id': e.id, 'rev': e.revision, 'title': _label(e.data['title']), 'user': _label(e.data['username']),
        }]};
      case 'fill':
        final e = rows.where((e) => e.id == command['id'] && e.revision == command['rev']).firstOrNull;
        final user = e?.data['username'], pass = e?.data['password'];
        if (user is! String || user.length > 512 || pass is! String || pass.isEmpty || pass.length > 4096) {
          return {'error': 'changed'};
        }
        return {'user': user, 'pass': pass};
      case 'create':
      case 'update':
        final create = command['op'] == 'create';
        if (!create && (command['id'] is! String || command['rev'] is! int)) throw const FormatException();
        try {
          await vault.saveBrowserLogin(origin, command['user'] as String, command['pass'] as String,
              id: create ? null : command['id'] as String, revision: create ? null : command['rev'] as int,
              checkConnection: () => _check(epoch));
        } on VaultException {
          return {'error': 'changed'};
        }
        return {'saved': true};
      default:
        throw const FormatException();
    }
  }

  static String _label(Object? value) => value is String
      ? value.substring(0, value.length > 512 ? 512 : value.length) : '';
}
