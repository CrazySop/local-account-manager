import 'package:flutter/material.dart';

import '../core/vault_models.dart';
import '../l10n/language.dart';
import '../state/vault_controller.dart';
import 'app_motion.dart';
import 'entry_config.dart';
import 'entry_views.dart';

/// Desktop overview: open a recently edited or starred record without changing category.
class ActivityPanel extends StatelessWidget {
  const ActivityPanel({super.key, required this.controller});
  final VaultController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = controller.data.activeEntries().toList()
      ..sort((a,b) => b.updatedAt.compareTo(a.updatedAt));
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final perRow = MediaQuery.sizeOf(context).width / scale >= 880 ? 2 : 1;
    final rowHeight = 48.0 * scale.clamp(1, 3);
    final limit = perRow * 2;
    Widget items(Iterable<VaultEntry> set) {
      final visible = set.take(limit).toList();
      if (visible.isEmpty) return Center(child: Text(context.l10n.noStarred, style: theme.textTheme.bodySmall));
      return GridView.builder(
        primary: false, padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: visible.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: perRow, mainAxisExtent: rowHeight),
        itemBuilder: (context, i) {
          final e = visible[i];
          final config = entryConfigs[e.type]!;
          final title = config.titleOf(e, context.l10n);
          return Tooltip(message: title, child: InkWell(
            borderRadius: BorderRadius.circular(7),
            onTap: () => showEntryDetail(context, config, e),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(children: [
                Icon(config.icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
                    Text(config.singular(context.l10n), style: theme.textTheme.labelSmall)])),
                Text(displayDate(context, e.updatedAt), style: theme.textTheme.labelSmall),
                const SizedBox(width: 6), const Icon(Icons.chevron_right, size: 16),
              ]),
            ),
          ));
        },
      );
    }
    return DefaultTabController(length: 2, animationDuration: AppMotion.duration(context, AppMotion.travel),
      child: Card(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Align(alignment: AlignmentDirectional.centerStart, child: TabBar(
            isScrollable: true, tabAlignment: TabAlignment.start,
            labelStyle: theme.textTheme.titleSmall, indicatorSize: TabBarIndicatorSize.label,
            tabs: [Tab(height: 40, text: context.l10n.recentEntries), Tab(height: 40, text: context.l10n.starredEntries)],
          ))),
        const Divider(height: 1),
        SizedBox(height: rowHeight * 2, child: TabBarView(children: [
          items(entries), items(entries.where((e) => e.data['favorite'] == true)),
        ])),
      ])),
    );
  }
}
