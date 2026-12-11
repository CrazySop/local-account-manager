import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../l10n/schema_labels.dart';
import '../core/password_audit.dart';
import '../core/recurrence.dart';
import '../core/vault_models.dart';
import '../state/vault_controller.dart';
import 'entry_config.dart';
import 'entry_views.dart';
import 'secret_field.dart';
import 'ward_icons.dart';

/// Unlocked-only views opened from the existing security and backup page.
enum VaultTool {
  passwords('密码安全检查', WardIcons.audit),
  trash('回收站', Icons.delete_outline);

  const VaultTool(this.title, this.icon);
  final String title;
  final IconData icon;
}

/// Reports are computed on demand and discarded with the session's navigator.
class VaultToolPage extends StatelessWidget {
  const VaultToolPage({super.key, required this.controller, required this.tool});

  final VaultController controller;
  final VaultTool tool;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(schemaLabel(context.l10n, tool.title))),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (!controller.isUnlocked) return const SizedBox.shrink();
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: tool == VaultTool.trash ? _trash() : _audit(),
            ),
          );
        },
      ),
    );
  }

  Widget _audit() {
    final entries = {for (final entry in controller.data.activeEntries()) entry.id: entry};
    final audit = auditPasswords(entries.values);
    final issues = audit.findings;
    final weak = issues.where((f) => f.weak).length;
    final reused = issues.where((f) => f.reused).length;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: issues.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          final summary = audit.checked == 0
              ? context.l10n.noPasswords
              : context.l10n.auditCounts(audit.checked, weak, reused);
          return _heading(
            context,
            summary,
            '${context.l10n.auditScope}\n${context.l10n.auditAdvice}',
          );
        }
        final issue = issues[index - 1];
        final entry = entries[issue.entryId]!;
        final config = entryConfigs[entry.type]!;
        final label = config.fields.firstWhere((field) => field.key == issue.slot.key).label;
        final reasons = [if (issue.weak) context.l10n.weak, if (issue.reused) context.l10n.reused].join(' / ');
        return Card(
          child: ListTile(
            leading: Icon(config.icon),
            title: Text(config.titleOf(entry, context.l10n)),
            subtitle: Text('${config.singular(context.l10n)} · ${schemaLabel(context.l10n, label)} · $reasons'),
            trailing: IconButton(
              tooltip: context.l10n.editRecord,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => editEntry(context, controller, config, entry: entry),
            ),
          ),
        );
      },
    );
  }

  Widget _trash() {
    final deleted = controller.data.entries.where((entry) => entry.isDeleted).toList()
      ..sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: deleted.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _heading(
            context,
            deleted.isEmpty ? context.l10n.trashEmpty : context.l10n.deletedCount(deleted.length),
            context.l10n.trashDetail,
          );
        }
        final entry = deleted[index - 1];
        final config = entryConfigs[entry.type]!;
        final raw = entry.deletedAt!;
        final time = parseDate(raw)?.toLocal().toIso8601String().split('T').first ?? raw;
        return Card(
          child: ListTile(
            leading: Icon(config.icon),
            title: Text(config.titleOf(entry, context.l10n)),
            subtitle: Text(context.l10n.deletedOn(config.singular(context.l10n), time.isEmpty ? context.l10n.unknownDate : displayDate(context, time))),
            trailing: TextButton(onPressed: () => _restore(context, entry), child: Text(context.l10n.restore)),
          ),
        );
      },
    );
  }

  Widget _heading(BuildContext context, String title, String detail) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(detail),
      ],
    ),
  );

  Future<void> _restore(BuildContext context, VaultEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await controller.restoreEntry(entry.id, expectedRevision: entry.revision);
      if (controller.isUnlocked && messenger.mounted && context.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(context.l10n.restored)));
      }
    } catch (error) {
      if (controller.isUnlocked && messenger.mounted && context.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(userFacingMessage(error, context))));
      }
    }
  }
}
