import '../core/vault_models.dart';
import '../l10n/app_localizations.dart';
import '../state/vault_controller.dart';
import 'entry_config.dart';

/// Session-local sorted entries. Only configured, non-secret text is indexed.
class EntrySearchIndex {
  VaultData? _snapshot;
  String? _language;
  final _sorted = <VaultEntryType, List<VaultEntry>>{};
  final _terms = <String, List<String>>{};

  List<VaultEntry> matching(VaultController controller, EntryConfig config, String normalized, [AppLocalizations? l]) {
    final data = controller.data;
    if (!identical(_snapshot, data) || _language != l?.localeName) {
      _sorted.clear();
      _terms.clear();
      _snapshot = data;
      _language = l?.localeName;
    }
    final rows = _sorted.putIfAbsent(config.type, () => controller.entriesOf(config.type));
    if (normalized.isEmpty) return rows;
    return rows.where((row) {
      final terms = _terms.putIfAbsent(
        row.id,
        () => [
          for (final field in config.fields)
            if (!field.isSecret && row.data[field.key] != null) ...[
              row.data[field.key].toString().toLowerCase(),
              if (l != null) field.displayLabel(l, row.data[field.key].toString()).toLowerCase(),
            ],
          if (l != null) config.titleOf(row, l).toLowerCase(),
        ],
      );
      return terms.any((text) => text.contains(normalized));
    }).toList();
  }
}
