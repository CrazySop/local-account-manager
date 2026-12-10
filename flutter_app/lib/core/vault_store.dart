import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:path_provider/path_provider.dart';

import 'vault_crypto.dart';
import 'vault_error.dart';

class LocalBackupCandidate {
  LocalBackupCandidate._(this._main, this._backup);
  final Uint8List _main;
  final Uint8List _backup;
  Map<String, Object?> get envelope => VaultCrypto.parseEnvelopeText(utf8.decode(_backup));
}

class VaultStore {
  VaultStore(this.file);

  final File file;
  File get _backup => File('${file.path}.bak');
  Uint8List? _observedMain;
  Uint8List? _recoveredBackup;

  static Future<VaultStore> defaultStore() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory('${documents.path}${Platform.pathSeparator}LocalAccountManager');
    return VaultStore(File('${directory.path}${Platform.pathSeparator}vault.json'));
  }

  bool get exists => file.existsSync() || _backup.existsSync();

  String get path => file.path;

  Future<Map<String, Object?>?> readEnvelope() async {
    final main = await _bytesOrNull(file);
    if (main != null) {
      try {
        final result = VaultCrypto.parseEnvelopeText(utf8.decode(main));
        _observedMain = main;
        _recoveredBackup = null;
        return result;
      } on FormatException {
        // Torn JSON from an older release.
      } on VaultCryptoException {
        // Not a JSON object.
      }
    }
    final backup = await _bytesOrNull(_backup);
    if (backup == null) {
      if (main == null) return null;
      throw const VaultException('保险库文件损坏，未找到可用的本地副本');
    }
    final result = VaultCrypto.parseEnvelopeText(utf8.decode(backup));
    _observedMain = main;
    _recoveredBackup = backup;
    return result;
  }

  static Future<Uint8List?> _bytesOrNull(File source) async {
    try {
      return await source.readAsBytes();
    } on PathNotFoundException {
      return null;
    }
  }

  Future<LocalBackupCandidate?> distinctLocalCopy() async {
    final main = _observedMain;
    if (main == null || _recoveredBackup != null) return null;
    final backup = await _bytesOrNull(_backup);
    if (backup == null || listEquals(main, backup)) return null;
    return LocalBackupCandidate._(main, backup);
  }

  Future<void> restoreVerifiedCopy(LocalBackupCandidate copy, {required void Function() beforeCommit}) =>
      _write(copy._backup, beforeCommit: beforeCommit, restore: copy);

  /// Flush both candidates before checking the session at the commit point.
  Future<void> writeEnvelope(
    Map<String, Object?> envelope, {
    bool rekey = false,
    void Function()? beforeCommit,
  }) => _write(utf8.encode(jsonEncode(envelope)), rekey: rekey, beforeCommit: beforeCommit);

  Future<void> _write(Uint8List bytes, {bool rekey = false, void Function()? beforeCommit,
      LocalBackupCandidate? restore}) async {
    await file.parent.create(recursive: true);
    final guard = await File('${file.path}.lock').open(mode: FileMode.append);
    var committed = false;
    try {
      await guard.lock(FileLock.exclusive);
      final main = await _bytesOrNull(file);
      // A second process must never overwrite a newer snapshot.
      final recovered = restore?._backup ?? _recoveredBackup;
      if (!listEquals(main, restore?._main ?? _observedMain) ||
          ((main == null || recovered != null) && !listEquals(await _bytesOrNull(_backup), recovered))) {
        throw const VaultException('保险库已被其他窗口更改，请锁定后重新解锁');
      }
      final backupBytes = rekey ? bytes : (recovered == null ? main : null);
      final staged = await file.parent.createTemp('.lam-write-');
      try {
        final next = await File('${staged.path}/primary').writeAsBytes(bytes, flush: true);
        final backup = backupBytes == null
            ? null
            : await File('${staged.path}/backup').writeAsBytes(backupBytes, flush: true);
        // When only the old-key backup is readable, first preserve it as a
        // readable primary. An interruption during rekey can then still reopen.
        final repair = rekey && recovered != null
            ? await File('${staged.path}/repair').writeAsBytes(recovered, flush: true)
            : null;
        final original = restore == null ? null :
            await File('${staged.path}/original').writeAsBytes(restore._main, flush: true);
        // No await between the session check and these same-volume renames:
        // a lock event cannot interleave with committing the prepared files.
        beforeCommit?.call();
        if (original != null) {
          final archive = '${staged.path}.pre-recovery.enc';
          if (File(archive).existsSync()) throw const VaultException('保险库已被其他窗口更改，请锁定后重新解锁');
          original.renameSync(archive);
        }
        if (repair != null) {
          repair.renameSync(file.path);
          _observedMain = recovered;
          _recoveredBackup = null;
        }
        backup?.renameSync(_backup.path);
        next.renameSync(file.path);
        committed = true;
        _observedMain = bytes;
        _recoveredBackup = null;
      } finally {
        try {
          await staged.delete(recursive: true);
        } on FileSystemException {
          // A failed cleanup must not report an already committed write as lost.
        }
      }
    } finally {
      try {
        await guard.close();
      } on FileSystemException {
        if (!committed) rethrow;
      }
    }
  }
}
