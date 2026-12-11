import 'dart:convert';
import 'dart:io';

import 'package:account_manager/core/browser_origin.dart';
import 'package:account_manager/core/vault_error.dart';
import 'package:account_manager/core/vault_models.dart';
import 'package:account_manager/state/browser_bridge.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features_test.dart' show MemoryVaultStore;

const _site = 'https://accounts.example.test';

class _Client {
  _Client(String code) : port = int.parse(code.split('.').first),
      key = SecretKeyData(base64Url.decode('${code.split('.').last}='), overwriteWhenDestroyed: true);
  final int port;
  final SecretKeyData key;
  final cipher = AesGcm.with256bits();
  final http = HttpClient();

  Future<Map<String, String>> pack(Map command) async {
    final e = await cipher.encrypt(utf8.encode(jsonEncode(command)), secretKey: key, aad: utf8.encode('lam/1/request'));
    return {'n': base64.encode(e.nonce), 'box': base64.encode([...e.cipherText, ...e.mac.bytes])};
  }

  Future<(int, String)> post(Map packet, {String origin = BrowserBridge.extension, int? targetPort}) async {
    final req = await http.postUrl(Uri.parse('http://127.0.0.1:${targetPort ?? port}${BrowserBridge.route}'));
    req.headers.set('origin', origin);
    req.headers.contentType = ContentType.json;
    final bytes = utf8.encode(jsonEncode(packet));
    req.contentLength = bytes.length;
    req.add(bytes);
    final res = await req.close();
    return (res.statusCode, await utf8.decoder.bind(res).join());
  }

  Future<Map> send(Map command) async {
    final p = await pack({'origin': _site, ...command});
    final (status, body) = await post(p);
    expect(status, 200);
    final raw = jsonDecode(body) as Map;
    final reply = await cipher.decrypt(SecretBox.fromConcatenation([
      ...base64.decode(raw['n'] as String), ...base64.decode(raw['box'] as String),
    ], nonceLength: 12, macLength: 16), secretKey: key, aad: utf8.encode('lam/1/reply/${p['n']}'));
    return jsonDecode(utf8.decode(reply)) as Map;
  }

  void close() { http.close(force: true); key.destroy(); }
}

void main() {
  test('browser matching uses the full HTTPS origin, never URL userinfo, backslashes or suffix guesses', () {
    expect(browserOrigin('HTTPS://ACCOUNTS.EXAMPLE.TEST:443/login?q=one'), _site);
    expect(browserOrigin('$_site:8443/login'), '$_site:8443');
    for (final value in ['http://accounts.example.test', 'https://user@accounts.example.test',
      'https://accounts.example.test\\@other.test', 'https://acc%6funts.example.test', 'example.test']) {
      expect(browserOrigin(value), isNull);
    }
  });

  late VaultController vault;
  late BrowserBridge bridge;
  late _Client client;
  setUp(() async {
    vault = VaultController(MemoryVaultStore());
    bridge = BrowserBridge(vault);
    addTearDown(vault.dispose);
    addTearDown(bridge.dispose);
    await vault.createVault('synthetic-browser-vault');
    expect(bridge.enabled, false);
    await bridge.start();
    client = _Client(bridge.pairingCode);
    addTearDown(client.close);
  });

  test('list is metadata only; fill is limited to the exact origin, active record and revision', () async {
    final entry = await vault.saveEntry(VaultEntryType.credential, {
      'url':'$_site/login', 'title':'site', 'username':'sample', 'password':'synthetic-first', 'notes':'private-note',
    });
    for (final url in ['https://accounts.example.test.other.test', '$_site:8443', 'https://other.example.test']) {
      await vault.saveEntry(VaultEntryType.credential, {'url':url, 'username':'other', 'password':'other-secret'});
    }
    final list = await client.send({'op':'list'});
    final row = (list['rows'] as List).single as Map;
    expect(row.keys.toSet(), {'id','rev','title','user'});
    expect(row['id'], entry.id);
    final fill = {'op':'fill', 'id':entry.id, 'rev':entry.revision};
    expect(await client.send(fill), {'user':'sample','pass':'synthetic-first'});
    expect(await client.send({...fill,'origin':'$_site:8443'}), {'error':'changed'});
    await vault.deleteEntry(entry.id);
    expect(await client.send(fill), {'error':'changed'});
  });

  test('create refuses duplicates; update requires the chosen username and current revision and retains other fields', () async {
    final create = {'op':'create','user':'sample','pass':'synthetic-first'};
    expect(await client.send(create), {'saved':true});
    expect(await client.send(create), {'error':'changed'});
    final entry = vault.entriesOf(VaultEntryType.credential).single;
    final withNotes = await vault.saveEntry(entry.type, {...entry.data,'notes':'keep','favorite':true}, id:entry.id);
    final update = {'op':'update','id':entry.id,'rev':entry.revision,'user':'sample','pass':'synthetic-next'};
    expect(await client.send(update), {'error':'changed'});
    expect(await client.send({...update,'rev':withNotes.revision,'user':'different'}), {'error':'changed'});
    expect(await client.send({...update,'rev':withNotes.revision}), {'saved':true});
    final saved = vault.entriesOf(entry.type).single;
    expect(saved.data, {...withNotes.data,'password':'synthetic-next'});
  });

  test('rejects a web origin, replayed message and previous session key; lock terminates pairing', () async {
    final p = await client.pack({'op':'list','origin':_site});
    expect((await client.post(p,origin:_site)).$1, 403);
    expect((await client.post(p)).$1, 200);
    expect((await client.post(p)).$1, 403);
    await vault.lock();
    expect(bridge.pairingCode, isEmpty);
    await expectLater(client.post(p), throwsA(isA<IOException>()));
    await vault.unlock('synthetic-browser-vault');
    expect(bridge.enabled, false);
    await bridge.start();
    final port = int.parse(bridge.pairingCode.split('.').first);
    expect((await client.post(await client.pack({'op':'list','origin':_site}),targetPort:port)).$1, 403);
  });

  test('queued browser write rechecks authorization at the encrypted storage commit', () async {
    var checks = 0;
    await expectLater(vault.saveBrowserLogin(_site,'fixture','synthetic-first',checkConnection: () {
      if (++checks == 3) throw const VaultException('disconnected');
    }), throwsA(isA<VaultException>()));
    await vault.lock();
    await vault.unlock('synthetic-browser-vault');
    expect(vault.entriesOf(VaultEntryType.credential), isEmpty);
  });
}
