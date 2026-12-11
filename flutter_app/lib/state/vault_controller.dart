import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import '../core/browser_origin.dart';
import '../core/recurrence.dart';
import '../core/vault_crypto.dart';
import '../core/vault_error.dart';
import '../core/vault_models.dart';
import '../core/vault_store.dart';

enum VaultLifecycle { loading, setup, locked, unlocked }

enum ImportMode { merge, replace }

enum PasswordChangeStatus { none, working, unchanged, changed }

class VaultController extends ChangeNotifier {
  VaultController(this.store);

  final VaultStore store;

  VaultLifecycle lifecycle = VaultLifecycle.loading;
  VaultData? _data;
  SecretKey? _key;
  KdfParams? _kdfParams;
  Map<String, Object?>? _envelope;
  Future<void> _tail = Future.value();
  int _session = 0;
  int _pickerCount = 0;
  bool _disposed = false;
  PasswordChangeStatus _passwordChange = PasswordChangeStatus.none;
  PasswordChangeStatus get passwordChange => _passwordChange;
  LocalBackupCandidate? _localCopy;
  bool get canRestoreLocalCopy => !isUnlocked && _localCopy != null;
  bool get pickingFile => _pickerCount > 0;

  // Android launches the system file picker in another activity. The
  // inactivity deadline still applies while that activity is on screen.
  Future<T> withFilePicker<T>(Future<T> Function() open) async {
    _pickerCount++;
    try {
      return await open();
    } finally {
      _pickerCount--;
    }
  }

  VaultData get data {
    final value = _data;
    if (!isUnlocked || value == null) {
      throw const VaultException('保险库尚未解锁');
    }
    return value;
  }

  bool get isUnlocked => lifecycle == VaultLifecycle.unlocked && _data != null && _key != null;

  Future<void> initialize() async {
    lifecycle = store.exists ? VaultLifecycle.locked : VaultLifecycle.setup;
    notifyListeners();
  }

  Future<void> createVault(String password) => _serial((session) async {
    _requireEmpty();
    _validatePassword(password);
    final params = KdfParams.generate();
    final key = await VaultCrypto.deriveKey(password, params);
    try {
      final vault = VaultData.blank();
      final envelope = await VaultCrypto.encryptData(data: vault, key: key, kdfParams: params);
      await _writeInSession(envelope, session);
      _checkSession(session);
      _replaceSession(vault, key, params, envelope);
    } catch (_) {
      key.destroy();
      rethrow;
    }
  });

  Future<void> unlock(String password) => _serial((session) async {
    if (isUnlocked) return;
    _localCopy = null;
    final envelope = await store.readEnvelope();
    _checkSession(session);
    if (envelope == null) {
      lifecycle = VaultLifecycle.setup;
      notifyListeners();
      return;
    }
    final OpenedVault opened;
    try {
      opened = await VaultCrypto.decryptEnvelope(envelope, password);
    } on VaultAuthenticationException {
      _checkSession(session);
      LocalBackupCandidate? candidate;
      try {
        candidate = await store.distinctLocalCopy();
      } on FileSystemException {
        // An unreadable backup must not hide the primary authentication error.
      }
      _checkSession(session);
      _localCopy = candidate;
      notifyListeners();
      rethrow;
    }
    try {
      _checkSession(session);
      _replaceSession(opened.data, opened.key, opened.kdfParams, envelope);
    } catch (_) {
      opened.key.destroy();
      rethrow;
    }
  });

  Future<void> restoreLocalCopy(String password) => _serial((session) async {
    final copy = _localCopy;
    if (isUnlocked || copy == null) throw const VaultException('保险库文件损坏，未找到可用的本地副本');
    final envelope = copy.envelope;
    final opened = await VaultCrypto.decryptEnvelope(envelope, password);
    try {
      _checkSession(session);
      await store.restoreVerifiedCopy(copy, beforeCommit: () => _checkSession(session));
      _checkSession(session);
      _replaceSession(opened.data, opened.key, opened.kdfParams, envelope);
    } catch (_) {
      opened.key.destroy();
      rethrow;
    }
  });

  Future<void> restoreInitialBackup(String backupText, String backupPassword) => _serial((session) async {
    _requireEmpty();
    final envelope = VaultCrypto.parseEnvelopeText(backupText);
    final opened = await VaultCrypto.decryptEnvelope(envelope, backupPassword);
    try {
      await _writeInSession(envelope, session);
      _checkSession(session);
      _replaceSession(opened.data, opened.key, opened.kdfParams, envelope);
    } catch (_) {
      opened.key.destroy();
      rethrow;
    }
  });

  void _requireEmpty() {
    if (isUnlocked || store.exists) {
      throw const VaultException('已存在保险库，请先解锁');
    }
  }

  Future<void> lock() async {
    _clearSession();
    lifecycle = store.exists ? VaultLifecycle.locked : VaultLifecycle.setup;
    notifyListeners();
  }

  Future<VaultEntry> saveEntry(VaultEntryType type, Map<String, Object?> values, {String? id, int? expectedRevision}) async {
    _requireUnlocked();
    final mutable = Map<String, Object?>.from(values);
    final shouldCreateRenewalReminder = mutable.remove('createRenewalReminder') == true;
    return _mutateAndSave((draft) {
      final previous = id == null ? null : _entryForChange(draft, id, expectedRevision);
      final saved = draft.upsert(type, mutable, id: id);
      if (shouldCreateRenewalReminder &&
          (type == VaultEntryType.subscription || type == VaultEntryType.vpsServer)) {
        _upsertRenewalReminder(draft, saved, previous);
      }
      return saved;
    });
  }

  static VaultEntry _entryForChange(VaultData draft, String id, int? revision, {bool deleted = false}) {
    final entry = draft.entries.where((e) => e.id == id).firstOrNull;
    if (entry == null || entry.isDeleted != deleted || (revision != null && entry.revision != revision)) {
      throw const VaultException('记录状态已改变，请重新打开');
    }
    return entry;
  }

  /// Browser edits run against the latest queued revision, not the popup's snapshot.
  Future<void> saveBrowserLogin(String origin, String username, String password, {
    String? id, int? revision, required void Function() checkConnection,
  }) => _serial((session) async {
    _requireUnlocked();
    checkConnection();
    if (browserOrigin(origin) != origin || username.trim().isEmpty || username.length > 512 ||
        password.isEmpty || password.length > 4096 || (id == null) != (revision == null)) {
      throw const VaultException('记录状态已改变，请重新打开');
    }
    final draft = _draft();
    final entry = id == null ? null : _entryForChange(draft, id, revision);
    if (entry == null) {
      if (draft.activeEntries(VaultEntryType.credential).any((e) =>
          browserOrigin(e.data['url']) == origin && e.data['username'] == username)) {
        throw const VaultException('记录状态已改变，请重新打开');
      }
      draft.upsert(VaultEntryType.credential, {
        'title': origin.substring(8), 'url': origin, 'username': username, 'password': password,
      });
    } else {
      if (entry.type != VaultEntryType.credential || browserOrigin(entry.data['url']) != origin ||
          entry.data['username'] != username) {
        throw const VaultException('记录状态已改变，请重新打开');
      }
      draft.upsert(entry.type, {...entry.data, 'password': password}, id: entry.id);
    }
    await _commit(draft, session, checkConnection: checkConnection);
  });

  /// Toggle only the star on the latest queued revision, never a captured form.
  Future<void> toggleFavorite(String id) => _mutateAndSave((draft) {
    final entry = _entryForChange(draft, id, null);
    final values = {...entry.data};
    if (values['favorite'] == true) {
      values.remove('favorite');
    } else {
      values['favorite'] = true;
    }
    draft.upsert(entry.type, values, id: id);
  });

  Future<void> deleteEntry(String id, {int? expectedRevision}) async {
    _requireUnlocked();
    return _mutateAndSave((draft) {
      final target = _entryForChange(draft, id, expectedRevision);
      if (target.type != VaultEntryType.reminder) {
        for (final reminder in draft.activeEntries(VaultEntryType.reminder)) {
          if (reminder.data['entityId'] == id) {
            draft.upsert(VaultEntryType.reminder, _withoutOwner(reminder), id: reminder.id);
          }
        }
      }
      draft.markDeleted(id);
    });
  }

  static Map<String, Object?> _withoutOwner(VaultEntry reminder) => {...reminder.data, 'autoRenewal': false}
    ..remove('entityType')
    ..remove('entityId');

  /// Restore exactly one record; don't recreate missing owners or duplicate automatic renewals.
  Future<void> restoreEntry(String id, {required int expectedRevision}) => _mutateAndSave((draft) {
    final entry = _entryForChange(draft, id, expectedRevision, deleted: true);
    var values = entry.data;
    if (entry.type == VaultEntryType.reminder && values['entityId'] != null) {
      final hasOwner = draft.entries.any((e) => !e.isDeleted && e.id == values['entityId'] &&
          e.type.name == values['entityType'] && e.type != VaultEntryType.reminder);
      final hasOtherRenewal = _isAutoRenewal(entry) && draft.activeEntries(VaultEntryType.reminder).any(
          (e) => _isAutoRenewal(e) && e.data['entityId'] == values['entityId'] &&
              e.data['entityType'] == values['entityType']);
      if (!hasOwner || hasOtherRenewal) values = _withoutOwner(entry);
    }
    draft.restore(id, values);
  });

  Future<void> completeReminder(String id, {int? expectedRevision}) async {
    _requireUnlocked();
    return _mutateAndSave((draft) {
      final reminder = draft.entries.firstWhere(
        (entry) => entry.id == id && entry.type == VaultEntryType.reminder && !entry.isDeleted,
      );
      if (expectedRevision != null && reminder.revision != expectedRevision) {
        throw const VaultException('提醒已更新，请查看当前到期日');
      }
      final values = Map<String, Object?>.from(reminder.data);
      final recurrence = (values['recurrence'] as String?) ?? 'none';
      final interval = (values['recurrenceInterval'] as num?)?.toInt() ?? 1;
      final dueDate = parseDate(values['dueDate'] as String?);
      if (dueDate == null) throw const VaultException('日期格式无效');
      if (recurrence == 'none') {
        values['status'] = 'done';
      } else {
        final rawAnchor = values['recurrenceAnchorDate'] as String?;
        final anchor = rawAnchor == null || rawAnchor.isEmpty ? dueDate : parseDate(rawAnchor);
        if (anchor == null) throw const VaultException('日期格式无效');
        final next = nextOccurrence(
          dueDate: dueDate,
          recurrence: recurrence,
          interval: interval,
          anchorDate: anchor,
        );
        if (next == null) {
          values['status'] = 'done';
        } else {
          values['dueDate'] = _dateString(next);
          values['status'] = 'open';
          if (_isAutoRenewal(reminder)) {
            final owner = draft.entries
                .where(
                  (e) =>
                      !e.isDeleted &&
                      e.id == values['entityId'] &&
                      e.type.name == values['entityType'] &&
                      (e.type == VaultEntryType.subscription || e.type == VaultEntryType.vpsServer),
                )
                .firstOrNull;
            if (owner != null) {
              draft.upsert(owner.type, {...owner.data, 'renewalDate': values['dueDate']}, id: owner.id);
            }
          }
        }
      }
      values['lastCompletedAt'] = utcNow();
      draft.upsert(VaultEntryType.reminder, values, id: id);
    });
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    _requireUnlocked();
    _validatePassword(newPassword);
    if (_passwordChange == PasswordChangeStatus.working) {
      throw const VaultException('操作未完成，请重试；如问题持续，请保留现有保险库和备份');
    }
    _passwordChange = PasswordChangeStatus.working;
    try {
      await _serial((session) async {
        final verified = await VaultCrypto.decryptEnvelope(_envelope!, currentPassword);
        verified.key.destroy();
        _checkSession(session);
        final params = KdfParams.generate();
        final newKey = await VaultCrypto.deriveKey(newPassword, params);
        try {
          _checkSession(session);
          final envelope = await VaultCrypto.encryptData(data: data, key: newKey, kdfParams: params);
          await _writeInSession(envelope, session, rekey: true);
          // The pair of files was committed. A subsequent lock must win in
          // memory, but cannot retroactively cancel the on-disk rekey.
          if (session == _session) {
            _key?.destroy();
            _key = newKey;
            _kdfParams = params;
            _envelope = envelope;
          }
        } finally {
          if (!identical(_key, newKey)) newKey.destroy();
        }
      });
      _passwordChange = PasswordChangeStatus.changed;
    } catch (_) {
      _passwordChange = isUnlocked ? PasswordChangeStatus.none : PasswordChangeStatus.unchanged;
      rethrow;
    } finally {
      if (!_disposed) notifyListeners();
    }
  }

  Future<String> exportText() => _serial((_) async {
    _requireUnlocked();
    return jsonEncode(_envelope);
  });

  Future<void> importBackup(String backupText, String backupPassword, ImportMode mode) =>
      _serial((session) async {
        _requireUnlocked();
        final envelope = VaultCrypto.parseEnvelopeText(backupText);
        final opened = await VaultCrypto.decryptEnvelope(envelope, backupPassword);
        try {
          _checkSession(session);
          final draft = mode == ImportMode.replace ? opened.data : (_draft()..merge(opened.data));
          await _commit(draft, session);
        } finally {
          opened.key.destroy();
        }
      });

  List<VaultEntry> entriesOf(VaultEntryType type) {
    if (!isUnlocked) {
      return const <VaultEntry>[];
    }
    final entries = data.activeEntries(type);
    entries.sort((a, b) => _sortTitle(a).compareTo(_sortTitle(b)));
    return entries;
  }

  List<VaultEntry> upcomingReminders() {
    if (!isUnlocked) {
      return const <VaultEntry>[];
    }
    final entries = data
        .activeEntries(VaultEntryType.reminder)
        .where((entry) => (entry.data['status'] as String? ?? 'open') == 'open')
        .toList();
    entries.sort(
      (a, b) => formatDate(a.data['dueDate'] as String?).compareTo(formatDate(b.data['dueDate'] as String?)),
    );
    return entries;
  }

  Future<T> _serial<T>(Future<T> Function(int session) operation) {
    final session = _session;
    final pending = _tail.then((_) {
      _checkSession(session);
      return operation(session);
    });
    _tail = pending.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return pending;
  }

  void _checkSession(int session) {
    if (_session != session) {
      throw const VaultException('保险库已锁定，请重新解锁');
    }
  }

  VaultData _draft() => VaultData.decode(data.encode());

  Future<void> _writeInSession(Map<String, Object?> envelope, int session, {bool rekey = false}) {
    _checkSession(session);
    return store.writeEnvelope(envelope, rekey: rekey, beforeCommit: () => _checkSession(session));
  }

  Future<T> _mutateAndSave<T>(T Function(VaultData draft) mutation) => _serial((session) async {
    final draft = _draft();
    final result = mutation(draft);
    await _commit(draft, session);
    return result;
  });

  Future<void> _commit(VaultData draft, int session, {void Function()? checkConnection}) async {
    final envelope = await VaultCrypto.encryptData(data: draft, key: _key!, kdfParams: _kdfParams!);
    void check() {
      _checkSession(session);
      checkConnection?.call();
    }
    check();
    await store.writeEnvelope(envelope, beforeCommit: check);
    _checkSession(session);
    _data = draft;
    _envelope = envelope;
    notifyListeners();
  }

  void _replaceSession(VaultData vault, SecretKey key, KdfParams params, Map<String, Object?> envelope) {
    _passwordChange = PasswordChangeStatus.none;
    _localCopy = null;
    _key?.destroy();
    _data = vault;
    _key = key;
    _kdfParams = params;
    lifecycle = VaultLifecycle.unlocked;
    _envelope = envelope;
    notifyListeners();
  }

  void _requireUnlocked() {
    if (!isUnlocked) {
      throw const VaultException('保险库尚未解锁');
    }
  }

  static void _validatePassword(String password) {
    if (password.length < 8) {
      throw const VaultException('主密码至少需要 8 个字符');
    }
    if (password.contains(RegExp(r'[^\x20-\x7e]'))) {
      throw const VaultException('新主密码只支持可打印的英文、数字、空格和符号');
    }
  }

  static bool _isAutoRenewal(VaultEntry entry) =>
      entry.data['autoRenewal'] == true ||
      (entry.data['autoRenewal'] == null && entry.data['description'] == '自动创建的续费提醒');

  static VaultEntry? _renewalFor(VaultData vault, VaultEntry owner) => vault.activeEntries(VaultEntryType.reminder)
      .where((entry) => _isAutoRenewal(entry) && entry.data['entityType'] == owner.type.name &&
          entry.data['entityId'] == owner.id).firstOrNull;

  bool hasOpenRenewalReminder(VaultEntry owner) {
    final reminder = _renewalFor(data, owner);
    return reminder != null && (reminder.data['status'] ?? 'open') == 'open';
  }

  void _upsertRenewalReminder(VaultData draft, VaultEntry owner, VaultEntry? previous) {
    final renewalText = owner.data['renewalDate'] as String?;
    final renewalDate = parseDate(renewalText);
    if (renewalDate == null) {
      throw const VaultException('请先选择续费日期，再同步续费提醒');
    }
    final cycle = (owner.data['billingCycle'] as String?) ?? 'none';
    // Unknown billing text is descriptive, not an executable recurrence rule.
    final (rule, interval) = switch (cycle) {
      'weekly' => ('weekly', 1),
      'monthly' => ('monthly', 1),
      'quarterly' => ('monthly', 3),
      'semiannually' => ('monthly', 6),
      'yearly' => ('monthly', 12),
      _ => ('none', 1),
    };
    final ownerName = (owner.data['serviceName'] as String?)?.isNotEmpty == true
        ? owner.data['serviceName'] as String
        : (owner.data['name'] as String?) ?? '服务';
    final existing = _renewalFor(draft, owner);
    final preserveDate = existing != null && previous?.data['renewalDate'] == renewalText;
    final values = <String, Object?>{
      ...?existing?.data,
      'autoRenewal': true,
      'title': '$ownerName 续费',
      'description': '自动创建的续费提醒',
      'dueDate': preserveDate ? existing.data['dueDate'] : _dateString(renewalDate),
      'recurrence': rule,
      'recurrenceInterval': interval,
      'recurrenceAnchorDate': preserveDate ? existing.data['recurrenceAnchorDate'] : _dateString(renewalDate),
      'entityType': owner.type.name,
      'entityId': owner.id,
      'status': 'open',
    };
    draft.upsert(VaultEntryType.reminder, values, id: existing?.id);
  }

  static String _dateString(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  static String _sortTitle(VaultEntry entry) {
    for (final key in const ['title', 'serviceName', 'name', 'label']) {
      final value = entry.data[key];
      if (value is String && value.isNotEmpty) {
        return value.toLowerCase();
      }
    }
    return entry.id;
  }

  void _clearSession() {
    _session++;
    _localCopy = null;
    _key?.destroy();
    _key = null;
    _kdfParams = null;
    _data = null;
    _envelope = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _clearSession();
    super.dispose();
  }
}
