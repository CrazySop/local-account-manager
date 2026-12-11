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
  File get _guardFile => File('${file.path}.lock');
  Directory get _rekey => Directory('${file.path}.rekey');
  Uint8List? _observedMain;
  Uint8List? _recoveredBackup;

  static Future<VaultStore> defaultStore() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory('${documents.path}${Platform.pathSeparator}LocalAccountManager');
    return VaultStore(File('${directory.path}${Platform.pathSeparator}vault.json'));
  }

  bool get exists => file.existsSync() || _backup.existsSync() || _rekey.existsSync();

  String get path => file.path;

  Future<Map<String, Object?>?> readEnvelope() => _readConsistently(_readSnapshot);

  Future<T> _readConsistently<T>(Future<T> Function() read) async {
    // An ordinary unlock should still work from a read-only directory.
    if (!_rekey.existsSync()) {
      if (!_guardFile.existsSync()) {
        final result = await read();
        if (!_guardFile.existsSync()) return result;
      }
      final reader = await _guardFile.open();
      try {
        await reader.lock(FileLock.blockingShared);
        if (!_rekey.existsSync()) return await read();
      } finally {
        await reader.close();
      }
    }
    final guard = await _lock();
    try {
      _finishRekey();
      return await read();
    } finally {
      await guard.close();
    }
  }

  Future<Map<String, Object?>?> _readSnapshot() async {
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

  Future<LocalBackupCandidate?> distinctLocalCopy() => _readConsistently(() async {
    final main = _observedMain;
    if (main == null || _recoveredBackup != null) return null;
    final backup = await _bytesOrNull(_backup);
    if (backup == null || listEquals(main, backup)) return null;
    return LocalBackupCandidate._(main, backup);
  });

  Future<void> restoreVerifiedCopy(LocalBackupCandidate copy, {required void Function() beforeCommit}) =>
      _write(copy._backup, beforeCommit: beforeCommit, restore: copy);

  /// Flush both candidates before checking the session at the commit point.
  Future<void> writeEnvelope(
    Map<String, Object?> envelope, {
    bool rekey = false,
    void Function()? beforeCommit,
  }) => _write(utf8.encode(jsonEncode(envelope)), rekey: rekey, beforeCommit: beforeCommit);

  Future<RandomAccessFile> _lock() async {
    final guard = await _guardFile.open(mode: FileMode.append);
    try {
      return await guard.lock(FileLock.exclusive);
    } catch (_) {
      await guard.close();
      rethrow;
    }
  }

  // The staged primary disappears only at commit, after the new backup is in
  // place. Until then, "previous" is the exact backup to put back (if any).
  void _commitRekey(Directory staged) {
    if (_rekey.existsSync()) throw const VaultException('无法读写文件，请检查存储空间、文件权限或其他已打开的窗口');
    final journal = staged.renameSync(_rekey.path);
    try {
      if (_backup.existsSync()) _backup.renameSync('${journal.path}/previous');
      File('${journal.path}/backup').renameSync(_backup.path);
      File('${journal.path}/primary').renameSync(file.path);
    } finally {
      _finishRekey();
    }
  }

  void _finishRekey() {
    final journal = _rekey;
    if (!journal.existsSync()) return;
    final primary = File('${journal.path}/primary');
    final backup = File('${journal.path}/backup');
    final previous = File('${journal.path}/previous');
    if (primary.existsSync()) {
      // Reverse each rename into its original slot so rollback can itself be interrupted.
      if (!backup.existsSync() && _backup.existsSync()) {
        if (!listEquals(_backup.readAsBytesSync(), primary.readAsBytesSync())) {
          throw const VaultException('保险库已被其他窗口更改，请锁定后重新解锁');
        }
        _backup.renameSync(backup.path);
      }
      if (previous.existsSync()) {
        if (_backup.existsSync()) throw const VaultException('保险库已被其他窗口更改，请锁定后重新解锁');
        previous.renameSync(_backup.path);
      }
      primary.deleteSync();
    }
    try {
      if (previous.existsSync()) previous.deleteSync();
      if (backup.existsSync()) backup.deleteSync();
      journal.deleteSync();
    } on FileSystemException {
      // Both live files already agree. Retry housekeeping on the next open/write.
    }
  }

  Future<void> _write(Uint8List bytes, {bool rekey = false, void Function()? beforeCommit,
      LocalBackupCandidate? restore}) async {
    await file.parent.create(recursive: true);
    final guard = await _lock();
    var committed = false;
    try {
      _finishRekey();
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
        if (rekey) {
          _commitRekey(staged);
        } else {
          backup?.renameSync(_backup.path);
          next.renameSync(file.path);
        }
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
