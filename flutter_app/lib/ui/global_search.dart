import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../l10n/schema_labels.dart';
import '../core/vault_models.dart';
import '../state/vault_controller.dart';
import 'entry_config.dart';
import 'entry_search.dart';
import 'entry_views.dart';
import 'liquid_glass.dart';

/// 跨类型的全局搜索：一处输入，在所有记录的非秘密字段中匹配，
/// 结果按类型分组。秘密字段（密码、密钥等）不参与匹配。
class GlobalSearchPage extends StatefulWidget {
  const GlobalSearchPage({super.key, required this.controller});

  final VaultController controller;

  @override
  State<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _GlobalSearchPageState extends State<GlobalSearchPage> {
  final _search = TextEditingController();
  final _lookup = EntrySearchIndex();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalized = _search.text.trim().toLowerCase();
    final groups = <EntryConfig, List<VaultEntry>>{};
    if (normalized.isNotEmpty) {
      for (final config in entryConfigs.values) {
        final hits = _lookup.matching(widget.controller, config, normalized, context.l10n);
        if (hits.isNotEmpty) {
          groups[config] = hits;
        }
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: GlassSearchField(
            controller: _search,
            autofocus: true,
            hint: context.l10n.anySearch,
            onChanged: () => setState(() {}),
          ),
        ),
        Expanded(
          child: normalized.isEmpty
              ? Center(child: Text(context.l10n.searchHint))
              : groups.isEmpty
              ? Center(child: Text(context.l10n.noResults))
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: CustomScrollView(
                    slivers: [
                      for (final group in groups.entries) ...[
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
                            child: Text(
                              context.l10n.groupCount(schemaLabel(context.l10n, group.key.title), group.value.length),
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ),
                        ),
                        SliverList.builder(
                          itemCount: group.value.length,
                          itemBuilder: (context, i) {
                            final entry = group.value[i];
                            return Card(
                              key: ValueKey(entry.id),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                leading: Icon(
                                  group.key.icon,
                                  size: 20,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        group.key.titleOf(entry, context.l10n),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (entry.data['favorite'] == true)
                                      const Padding(
                                        padding: EdgeInsets.only(left: 6),
                                        child: Icon(Icons.star, size: 16, color: Color(0xFFE8A52E)),
                                      ),
                                  ],
                                ),
                                subtitle: Text(
                                  group.key.subtitleOf(entry, context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onTap: () => showEntryDetail(context, group.key, entry),
                              ),
                            );
                          },
                        ),
                      ],
                      const SliverToBoxAdapter(child: SizedBox(height: 96)),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
