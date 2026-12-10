import 'dart:convert';
import 'dart:math';

import 'vault_error.dart';

String newId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
}

String utcNow() => DateTime.now().toUtc().toIso8601String();

enum VaultEntryType {
  bankCard,
  credential,
  subscription,
  vpsServer,
  reminder;

  static VaultEntryType parse(String value) {
    return VaultEntryType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => throw FormatException('未知记录类型: $value'),
    );
  }
}

class VaultEntry {
  VaultEntry({
    required this.id,
    required this.type,
    required Map<String, Object?> data,
    required this.createdAt,
    required this.updatedAt,
    this.revision = 1,
    this.deletedAt,
  }) : data = Map<String, Object?>.unmodifiable(data);

  final String id;
  final VaultEntryType type;
  final Map<String, Object?> data;
  final String createdAt;
  final String updatedAt;
  final int revision;
  final String? deletedAt;

  bool get isDeleted => deletedAt != null;

  VaultEntry copyWith({
    Map<String, Object?>? data,
    String? updatedAt,
    int? revision,
    String? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return VaultEntry(
      id: id,
      type: type,
      data: data ?? this.data,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'type': type.name,
        'data': data,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'revision': revision,
        if (deletedAt != null) 'deletedAt': deletedAt,
      };

  factory VaultEntry.fromJson(Map<String, Object?> json) {
    return VaultEntry(
      id: json['id'] as String,
      type: VaultEntryType.parse(json['type'] as String),
      data: Map<String, Object?>.from(json['data'] as Map),
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
      revision: (json['revision'] as num?)?.toInt() ?? 1,
      deletedAt: json['deletedAt'] as String?,
    );
  }
}

class VaultData {
  VaultData({
    required this.vaultId,
    required this.createdAt,
    required this.updatedAt,
    required this.revision,
    required this.entries,
    this.schemaVersion = 1,
  });

  final String vaultId;
  final String createdAt;
  String updatedAt;
  int revision;
  final int schemaVersion;
  final List<VaultEntry> entries;

  factory VaultData.blank() {
    final now = utcNow();
    return VaultData(
      vaultId: newId(),
      createdAt: now,
      updatedAt: now,
      revision: 0,
      entries: <VaultEntry>[],
    );
  }

  List<VaultEntry> activeEntries([VaultEntryType? type]) {
    return entries
        .where((entry) => !entry.isDeleted && (type == null || entry.type == type))
        .toList(growable: false);
  }

  VaultEntry upsert(VaultEntryType type, Map<String, Object?> values, {String? id}) {
    final now = utcNow();
    final index = id == null ? -1 : entries.indexWhere((entry) => entry.id == id);
    late final VaultEntry saved;
    if (index >= 0) {
      final existing = entries[index];
      if (existing.isDeleted) {
        throw const VaultException('记录已移入回收站，请先恢复');
      }
      if (existing.type != type) {
        throw StateError('不能改变记录类型');
      }
      saved = existing.copyWith(
        data: values,
        updatedAt: now,
        revision: existing.revision + 1,
      );
      entries[index] = saved;
    } else {
      saved = VaultEntry(
        id: id ?? newId(),
        type: type,
        data: values,
        createdAt: now,
        updatedAt: now,
      );
      entries.add(saved);
    }
    touch();
    return saved;
  }

  void markDeleted(String id) {
    final index = entries.indexWhere((entry) => entry.id == id);
    if (index < 0) {
      throw StateError('记录不存在');
    }
    final existing = entries[index];
    entries[index] = existing.copyWith(
      updatedAt: utcNow(),
      revision: existing.revision + 1,
      deletedAt: utcNow(),
    );
    touch();
  }

  /// Restore one tombstone in-place so older backups cannot undo the recovery.
  void restore(String id, Map<String, Object?> values) {
    final index = entries.indexWhere((entry) => entry.id == id && entry.isDeleted);
    if (index < 0) throw const VaultException('记录已不在回收站');
    final entry = entries[index];
    entries[index] = entry.copyWith(
      data: values,
      clearDeletedAt: true,
      updatedAt: utcNow(),
      revision: entry.revision + 1,
    );
    touch();
  }

  void touch() {
    revision += 1;
    updatedAt = utcNow();
  }

  void merge(VaultData incoming) {
    for (final remote in incoming.entries) {
      final index = entries.indexWhere((entry) => entry.id == remote.id);
      if (index < 0) {
        entries.add(remote);
        continue;
      }
      final local = entries[index];
      final remoteWins = remote.revision > local.revision ||
          (remote.revision == local.revision && remote.updatedAt.compareTo(local.updatedAt) > 0);
      if (remoteWins) {
        entries[index] = remote;
      }
    }
    revision = revision > incoming.revision ? revision + 1 : incoming.revision + 1;
    updatedAt = utcNow();
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'schemaVersion': schemaVersion,
        'vaultId': vaultId,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'revision': revision,
        'entries': entries.map((entry) => entry.toJson()).toList(growable: false),
      };

  factory VaultData.fromJson(Map<String, Object?> json) {
    final version = (json['schemaVersion'] as num?)?.toInt();
    if (version != 1) {
      throw FormatException('不支持的数据结构版本: $version');
    }
    final rawEntries = json['entries'];
    if (rawEntries is! List) {
      throw const FormatException('保险库缺少 entries');
    }
    return VaultData(
      vaultId: json['vaultId'] as String,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
      revision: (json['revision'] as num?)?.toInt() ?? 0,
      entries: rawEntries
          .map((entry) => VaultEntry.fromJson(Map<String, Object?>.from(entry as Map)))
          .toList(),
    );
  }

  static VaultData decode(String plainText) {
    final decoded = jsonDecode(plainText);
    if (decoded is! Map) {
      throw const FormatException('保险库内容不是 JSON 对象');
    }
    return VaultData.fromJson(Map<String, Object?>.from(decoded));
  }

  String encode() => jsonEncode(toJson());
}
