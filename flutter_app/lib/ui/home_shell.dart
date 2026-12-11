import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../l10n/schema_labels.dart';
import '../core/recurrence.dart';
import '../core/vault_models.dart';
import '../state/browser_bridge.dart';
import '../state/vault_controller.dart';
import 'app_motion.dart';
import 'activity_panel.dart';
import 'entry_config.dart';
import 'entry_search.dart';
import 'entry_views.dart';
import 'global_search.dart';
import 'liquid_glass.dart';
import 'settings_page.dart';
import 'secret_field.dart';
import 'ward_icons.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final VaultController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  int _direction = 1;
  final _search = TextEditingController();
  BrowserBridge? _browser;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform == TargetPlatform.windows) _browser = BrowserBridge(widget.controller);
  }

  @override
  void didUpdateWidget(HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_browser != null && oldWidget.controller != widget.controller) {
      _browser!.dispose();
      _browser = BrowserBridge(widget.controller);
    }
  }

  static final _sections = <_Section>[
    _Section('总览', Icons.dashboard_outlined, null),
    const _Section('搜索', Icons.search, null),
    _Section(credentialConfig.title, credentialConfig.icon, credentialConfig),
    _Section(bankCardConfig.title, bankCardConfig.icon, bankCardConfig),
    _Section(subscriptionConfig.title, subscriptionConfig.icon, subscriptionConfig),
    _Section(vpsConfig.title, vpsConfig.icon, vpsConfig),
    _Section(reminderConfig.title, reminderConfig.icon, reminderConfig),
    const _Section('安全与备份', Icons.settings_outlined, null),
  ];

  /// 按记录类型查找导航位置，避免新增栏目后硬编码下标漂移。
  static int sectionIndexOfType(VaultEntryType type) {
    return _sections.indexWhere((section) => section.config?.type == type);
  }

  void _select(int next) {
    if (next == _index) return;
    setState(() {
      _direction = next.compareTo(_index);
      _index = next;
    });
  }

  @override
  void dispose() {
    _browser?.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = _sections[_index];
    double travel = 0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final content = SectionArrival(
          key: ValueKey(_index),
          direction: _direction,
          child: _buildBody(section),
        );

        if (wide) {
          return Scaffold(
            floatingActionButton: section.config == null
                ? null
                : FloatingActionButton.extended(
                    tooltip: context.l10n.createKind(section.config!.singular(context.l10n)),
                    onPressed: () => editEntry(context, widget.controller, section.config!),
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.createKind(section.config!.singular(context.l10n))),
                  ),
            body: Row(
              children: [
                _Sidebar(
                  sections: _sections,
                  index: _index,
                  onSelect: _select,
                  onLock: widget.controller.lock,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 3, 8, 0),
                        child: Row(children: [
                          Text('${(_index + 1).toString().padLeft(2, '0')}  /  08',
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
                          const SizedBox(width: 12),
                          Expanded(child: Text(schemaLabel(context.l10n, section.title), style: Theme.of(context).textTheme.titleLarge)),
                          const LanguageButton(),
                        ]),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: content,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(schemaLabel(context.l10n, section.title)),
            actions: [
              const LanguageButton(),
              IconButton(
                tooltip: context.l10n.lock,
                onPressed: widget.controller.lock,
                icon: const Icon(WardIcons.lock),
              ),
              const SizedBox(width: 8),
            ],
          ),
          drawer: Drawer(child: _drawerContent(context)),
          floatingActionButton: section.config == null
              ? null
              : FloatingActionButton.extended(
                  tooltip: context.l10n.createKind(section.config!.singular(context.l10n)),
                  onPressed: () => editEntry(context, widget.controller, section.config!),
                  icon: const Icon(Icons.add),
                  label: Text(context.l10n.createKind(section.config!.singular(context.l10n))),
                ),
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (_) => travel = 0,
            onHorizontalDragUpdate: (event) => travel += event.primaryDelta ?? 0,
            onHorizontalDragEnd: (event) {
              final velocity = event.primaryVelocity ?? 0;
              if (travel.abs() < 48 && velocity.abs() < 450) return;
              final direction = (travel.abs() >= 48 ? travel : velocity).sign.toInt();
              _select((_index - direction).clamp(0, _sections.length - 1));
            },
            child: content,
          ),
          bottomNavigationBar: Material(
            color: Theme.of(context).colorScheme.surface,
            child: SafeArea(top: false, child: SingleChildScrollView(
              scrollDirection: Axis.horizontal, child: Row(children: [
                for (var i = 0; i < _sections.length; i++)
                  SizedBox(width: (constraints.maxWidth / _sections.length).clamp(44.0, double.infinity),
                    height: 44, child: Semantics(selected: i == _index, child: IconButton(
                      tooltip: schemaLabel(context.l10n, _sections[i].title),
                      isSelected: i == _index, onPressed: () => _select(i),
                      style: IconButton.styleFrom(
                        foregroundColor: i == _index ? Theme.of(context).colorScheme.onPrimary : null,
                        backgroundColor: i == _index ? Theme.of(context).colorScheme.primary : null),
                      icon: Icon(_sections[i].icon, size: 19),
                    ))),
              ]),
            )),
          ),
        );
      },
    );
  }

  Widget _drawerContent(BuildContext context) {
    return SafeArea(
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(context.l10n.appName, style: Theme.of(context).textTheme.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _SectionMenu(
              sections: _sections,
              index: _index,
              onSelect: (index) {
                _select(index);
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(_Section section) {
    if (section.config != null) {
      return _RecordSection(controller: widget.controller, config: section.config!, search: _search);
    }
    if (_index == 0) {
      return DashboardPage(
        controller: widget.controller,
        onOpenSection: _select,
      );
    }
    if (_index == 1) {
      return GlobalSearchPage(controller: widget.controller);
    }
    return SettingsPage(controller: widget.controller, browser: _browser);
  }
}

class _RecordSection extends StatefulWidget {
  const _RecordSection({required this.controller, required this.config, required this.search});

  final VaultController controller;
  final EntryConfig config;
  final TextEditingController search;

  @override
  State<_RecordSection> createState() => _RecordSectionState();
}

class _RecordSectionState extends State<_RecordSection> {
  final _lookup = EntrySearchIndex();

  @override
  Widget build(BuildContext context) {
    final search = widget.search;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: GlassSearchField(
            controller: search,
            hint: context.l10n.findKind(schemaLabel(context.l10n, widget.config.title)),
            onChanged: () => setState(() {}),
          ),
        ),
        Expanded(child: EntryListPage(
          controller: widget.controller, config: widget.config, query: search.text, searchIndex: _lookup,
        )),
      ],
    );
  }
}

class _Section {
  const _Section(this.title, this.icon, this.config);

  final String title;
  final IconData icon;
  final EntryConfig? config;
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.sections,
    required this.index,
    required this.onSelect,
    required this.onLock,
  });

  final List<_Section> sections;
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onLock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final border = scheme.outline;
    return Container(
      width: 192,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(right: BorderSide(color: border)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 12, 10, 12),
              child: Row(
                children: [
                  const WardBadge(size: 36),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.l10n.appName, style: theme.textTheme.titleSmall),
                        const SizedBox(height: 1),
                        Text(context.l10n.vaultTag, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _SectionMenu(sections: sections, index: index, onSelect: onSelect),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
              child: _SidebarItem(
                icon: WardIcons.lock,
                title: context.l10n.lock,
                selected: false,
                onTap: onLock,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionMenu extends StatelessWidget {
  const _SectionMenu({required this.sections, required this.index, required this.onSelect});
  final List<_Section> sections;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rowHeight = (MediaQuery.textScalerOf(context).scale(14) * 3 + 4).clamp(46.0, double.infinity);
    final indicator = Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: VaultLens(
        key: const ValueKey('section-lens'),
        base: Color.lerp(scheme.surface, scheme.primary, .14)!,
        glint: scheme.surface,
        radius: 21,
      ),
    );
    return Stack(
      children: [
        Positioned(
          left: 0, right: 0, top: 0, height: rowHeight,
          child: IgnorePointer(child: AppMotion.reduced(context)
              ? FractionalTranslation(translation: Offset(0, index.toDouble()), child: indicator)
              : AnimatedSlide(
                  offset: Offset(0, index.toDouble()),
                  duration: AppMotion.travel,
                  curve: AppMotion.settle,
                  child: indicator,
                )),
        ),
        Column(children: [
          for (var i = 0; i < sections.length; i++)
            SizedBox(
              height: rowHeight,
              child: _SidebarItem(icon: sections[i].icon, title: schemaLabel(context.l10n, sections[i].title),
                  selected: i == index, onTap: () => onSelect(i)),
            ),
        ]),
      ],
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.icon, required this.title, required this.selected, required this.onTap});

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.primary : theme.listTileTheme.iconColor;
    return Tooltip(message: title, excludeFromSemantics: true, child: Semantics(
      button: true,
      selected: selected,
      child: Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44), child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: Row(
            children: [
              Icon(icon, size: 19, color: foreground),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: selected ? scheme.primary : theme.colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        )),
      ),
    )));
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.controller, required this.onOpenSection});

  final VaultController controller;
  final ValueChanged<int> onOpenSection;

  @override
  Widget build(BuildContext context) {
    final reminders = controller.upcomingReminders();
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final overdue = reminders.where((entry) => (_daysUntil(entry, todayOnly) ?? 0) < 0).length;
    final dueToday = reminders.where((entry) => _daysUntil(entry, todayOnly) == 0).length;
    final next7 = reminders.where((entry) {
      final days = _daysUntil(entry, todayOnly);
      return days != null && days >= 0 && days <= 7;
    }).length;
    final renewals30 = _renewalsWithin30().length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final columns = constraints.maxWidth / scale >= 640 ? 4 : constraints.maxWidth / scale >= 215 ? 2 : 1;
            final columnWidth = (constraints.maxWidth - 18) / columns;
            return DecoratedBox(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: const LinearGradient(
                colors: [Color(0xFF122E32), Color(0xFF205851)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
              child: Padding(padding: const EdgeInsets.fromLTRB(8, 6, 8, 6), child: Wrap(
              children: [
                for (final metric in [
                  (context.l10n.overdue, overdue, const Color(0xFFFFA98F)),
                  (context.l10n.dueToday, dueToday, const Color(0xFFF4D18B)),
                  (context.l10n.weekAhead, next7, const Color(0xFF9BCAD8)),
                  (context.l10n.renewMonth, renewals30, const Color(0xFFA8D9B8)),
                ]) SizedBox(width: columnWidth, child: _metric(context, metric.$1, metric.$2, metric.$3)),
              ],
            )));
          },
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 600;
            final summary = _summaryCard(context);
            final upcoming = _upcomingCard(context, reminders, todayOnly);
            if (!wide) {
              return Column(children: [summary, const SizedBox(height: 12), upcoming]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: summary),
                const SizedBox(width: 12),
                Expanded(child: upcoming),
              ],
            );
          },
        ),
        if (MediaQuery.sizeOf(context).width >= 760 && controller.data.activeEntries().isNotEmpty) ...[
          const SizedBox(height: 10),
          ActivityPanel(controller: controller),
        ],
      ],
    );
  }

  Widget _metric(BuildContext context, String label, int count, Color mark) {
    final theme = Theme.of(context);
    return Semantics(button: true, child: Material(type: MaterialType.transparency, child: InkWell(
      onTap: () => onOpenSection(_HomeShellState.sectionIndexOfType(VaultEntryType.reminder)),
      borderRadius: BorderRadius.circular(8),
      child: Padding(padding: const EdgeInsets.fromLTRB(10, 6, 8, 6), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Container(width: 12, height: 3, color: mark), const SizedBox(width: 7),
            Expanded(child: Text(label, style: theme.textTheme.labelMedium?.copyWith(color: const Color(0xFFDCECE7))))]),
          Text('$count', style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white, height: 1.2,
            fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
        ],
      )),
    )));
  }

  Widget _summaryCard(BuildContext context) {
    Widget row(IconData icon, String label, int count, int index) {
      return ListTile(
        dense: true, minTileHeight: 44,
        leading: Icon(icon),
        title: Text(label),
        trailing: Text('$count'),
        onTap: () => onOpenSection(index),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Text(context.l10n.recordCounts, style: Theme.of(context).textTheme.titleLarge),
            ),
            row(credentialConfig.icon, schemaLabel(context.l10n, credentialConfig.title), controller.entriesOf(VaultEntryType.credential).length, _HomeShellState.sectionIndexOfType(VaultEntryType.credential)),
            row(Icons.credit_card, schemaLabel(context.l10n, bankCardConfig.title), controller.entriesOf(VaultEntryType.bankCard).length, _HomeShellState.sectionIndexOfType(VaultEntryType.bankCard)),
            row(Icons.smart_toy_outlined, schemaLabel(context.l10n, subscriptionConfig.title), controller.entriesOf(VaultEntryType.subscription).length, _HomeShellState.sectionIndexOfType(VaultEntryType.subscription)),
            row(Icons.dns_outlined, schemaLabel(context.l10n, vpsConfig.title), controller.entriesOf(VaultEntryType.vpsServer).length, _HomeShellState.sectionIndexOfType(VaultEntryType.vpsServer)),
            row(Icons.notifications_outlined, schemaLabel(context.l10n, reminderConfig.title), controller.entriesOf(VaultEntryType.reminder).length, _HomeShellState.sectionIndexOfType(VaultEntryType.reminder)),
          ],
        ),
      ),
    );
  }

  Widget _upcomingCard(BuildContext context, List<VaultEntry> reminders, DateTime today) {
    final visible = reminders.take(3).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Row(children: [
                Expanded(child: Text(context.l10n.upcoming, style: Theme.of(context).textTheme.titleMedium)),
                IconButton(tooltip: context.l10n.reminders, icon: const Icon(Icons.arrow_forward, size: 18),
                  onPressed: () => onOpenSection(_HomeShellState.sectionIndexOfType(VaultEntryType.reminder))),
              ]),
            ),
            if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(context.l10n.noOpen),
              )
            else
              for (final entry in visible)
                ListTile(
                  dense: true, minTileHeight: 48,
                  leading: Icon((_daysUntil(entry, today) ?? 0) < 0 ? Icons.warning_amber : Icons.schedule_outlined),
                  title: Text(reminderConfig.titleOf(entry, context.l10n)),
                  subtitle: Text(_dueText(context, entry, today)),
                  trailing: IconButton(
                    tooltip: context.l10n.complete,
                    icon: const Icon(Icons.check_circle_outline),
                    onPressed: () async {
                      try {
                        await controller.completeReminder(entry.id, expectedRevision: entry.revision);
                      } catch (error) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingMessage(error, context))));
                        }
                      }
                    },
                  ),
                ),
          ],
        ),
      ),
    );
  }

  List<VaultEntry> _renewalsWithin30() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    bool within30(VaultEntry entry) {
      final status = entry.data['status'];
      if (entry.type == VaultEntryType.subscription && (status == 'paused' || status == 'cancelled')) return false;
      if (entry.type == VaultEntryType.vpsServer && (status == 'stopped' || status == 'retired')) return false;
      final date = parseDate(entry.data['renewalDate'] as String?);
      if (date == null) {
        return false;
      }
      final days = calendarDaysBetween(today, date);
      return days >= 0 && days <= 30;
    }

    return [
      ...controller.entriesOf(VaultEntryType.subscription).where(within30),
      ...controller.entriesOf(VaultEntryType.vpsServer).where(within30),
    ];
  }

  int? _daysUntil(VaultEntry entry, DateTime today) {
    final date = parseDate(entry.data['dueDate'] as String?);
    return date == null ? null : calendarDaysBetween(today, date);
  }

  String _dueText(BuildContext context, VaultEntry entry, DateTime today) {
    final days = _daysUntil(entry, today);
    final date = displayDate(context, entry.data['dueDate'] as String?);
    if (days == null) return date.isEmpty ? context.l10n.invalidDate : '$date · ${context.l10n.invalidDate}';
    if (days < 0) {
      return context.l10n.daysLate(date, -days);
    }
    if (days == 0) {
      return context.l10n.todayDate(date);
    }
    return context.l10n.daysUntil(date, days);
  }
}
