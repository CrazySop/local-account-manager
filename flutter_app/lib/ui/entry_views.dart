import 'package:flutter/material.dart';

import '../l10n/amount_input.dart';
import '../l10n/app_localizations.dart';
import '../l10n/language.dart';
import '../l10n/schema_labels.dart';
import '../core/password_audit.dart';
import '../core/recurrence.dart';
import '../core/totp.dart';
import '../core/vault_models.dart';
import '../state/vault_controller.dart';
import 'app_motion.dart';
import 'copy_feedback_button.dart';
import 'editable_choice_field.dart';
import 'editing_activity.dart';
import 'entry_config.dart';
import 'editor_sections.dart';
import 'entry_search.dart';
import 'liquid_glass.dart';
import 'password_generator.dart';
import 'password_strength.dart';
import 'secret_field.dart';
import 'totp_code_card.dart';
import 'ward_icons.dart';

class EntryListPage extends StatelessWidget {
  const EntryListPage({
    super.key,
    required this.controller,
    required this.config,
    required this.query,
    required this.searchIndex,
  });

  final VaultController controller;
  final EntryConfig config;
  final String query;
  final EntrySearchIndex searchIndex;

  @override
  Widget build(BuildContext context) {
    final normalized = query.trim().toLowerCase();
    final matched = searchIndex.matching(controller, config, normalized, context.l10n);
    final entries = [
      ...matched.where((entry) => entry.data['favorite'] == true),
      ...matched.where((entry) => entry.data['favorite'] != true),
    ];

    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(config.icon, size: 56, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 16),
              Text(
                normalized.isEmpty ? context.l10n.emptyKind(schemaLabel(context.l10n, config.title)) : context.l10n.noKind(schemaLabel(context.l10n, config.title)),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(context.l10n.addHint),
            ],
          ),
        ),
      );
    }

    final positions = {for (var i = 0; i < entries.length; i++) entries[i].id: i};
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: entries.length,
      findItemIndexCallback: (key) => positions[(key as ValueKey<String>).value],
      separatorBuilder: (_, _) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final favorite = entry.data['favorite'] == true;
        return Card(
          key: ValueKey(entry.id),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(config.icon, size: 20, color: Theme.of(context).colorScheme.primary),
            ),
            title: Row(
              children: [
                Expanded(child: Text(config.titleOf(entry, context.l10n), maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (favorite)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(Icons.star, size: 16, color: Color(0xFFE8A52E)),
                  ),
              ],
            ),
            subtitle: Text(_subtitle(context, entry), maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: favorite ? context.l10n.unfavorite : context.l10n.favorite,
                  visualDensity: VisualDensity.compact,
                  icon: StatusGlyph(
                    favorite ? Icons.star : Icons.star_border,
                    color: favorite ? const Color(0xFFE8A52E) : null,
                  ),
                  onPressed: () => _toggleFavorite(context, entry),
                ),
                if (config.type == VaultEntryType.reminder &&
                    (entry.data['status'] as String? ?? 'open') == 'open')
                  IconButton(
                    tooltip: context.l10n.complete,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.check_circle_outline),
                    onPressed: () => _completeReminder(context, entry),
                  ),
                PopupMenuButton<String>(
                  tooltip: context.l10n.more,
                  onSelected: (action) => _handleAction(context, action, entry),
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'detail', child: Text(context.l10n.details)),
                    PopupMenuItem(value: 'edit', child: Text(context.l10n.edit)),
                    PopupMenuItem(value: 'favorite', child: Text(favorite ? context.l10n.unfavorite : context.l10n.favorite)),
                    PopupMenuItem(value: 'delete', child: Text(context.l10n.delete)),
                  ],
                ),
              ],
            ),
            onTap: () => showEntryDetail(context, config, entry),
          ),
        );
      },
    );
  }

  String _subtitle(BuildContext context, VaultEntry entry) {
    if (config.type == VaultEntryType.reminder) {
      final recurrence = (entry.data['recurrence'] as String?) ?? 'none';
      final interval = (entry.data['recurrenceInterval'] as num?)?.toInt() ?? 1;
      final status = config.fields.firstWhere((f) => f.key == 'status').displayLabel(context.l10n, entry.data['status'] as String? ?? 'open');
      return '${displayDate(context, entry.data['dueDate'] as String?)} · ${repeatLabel(context.l10n, recurrence, interval)} · $status';
    }
    return config.subtitleOf(entry, context);
  }

  Future<void> _completeReminder(BuildContext context, VaultEntry entry) async {
    try {
      await controller.completeReminder(entry.id, expectedRevision: entry.revision);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.reminderUpdated)));
      }
    } catch (error) {
      if (context.mounted) {
        _showError(context, error);
      }
    }
  }

  Future<void> _toggleFavorite(BuildContext context, VaultEntry entry) async {
    try {
      await controller.toggleFavorite(entry.id);
    } catch (error) {
      if (context.mounted) {
        _showError(context, error);
      }
    }
  }

  Future<void> _handleAction(BuildContext context, String action, VaultEntry entry) async {
    switch (action) {
      case 'detail':
        await showEntryDetail(context, config, entry);
      case 'edit':
        await editEntry(context, controller, config, entry: entry);
      case 'favorite':
        await _toggleFavorite(context, entry);
      case 'delete':
        await confirmDeleteEntry(context, controller, config, entry);
    }
  }
}

Future<void> editEntry(
  BuildContext context,
  VaultController controller,
  EntryConfig config, {
  VaultEntry? entry,
}) async {
  final syncedReminder = await showVaultDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => EntryEditorDialog(controller: controller, config: config, entry: entry),
  );
  if (syncedReminder != null && context.mounted && controller.isUnlocked) {
    final kind = config.singular(context.l10n);
    final saved = entry == null ? context.l10n.created(kind) : context.l10n.saved(kind);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(syncedReminder ? context.l10n.synced(saved) : saved)),
    );
  }
}

Future<void> confirmDeleteEntry(
  BuildContext context,
  VaultController controller,
  EntryConfig config,
  VaultEntry entry,
) async {
  final confirmed = await showVaultDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.l10n.deleteKind(config.singular(context.l10n))),
      content: Text(context.l10n.moveTrash(config.titleOf(entry, context.l10n))),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(context.l10n.cancel)),
        FilledButton.tonal(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(context.l10n.delete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) {
    return;
  }
  try {
    await controller.deleteEntry(entry.id, expectedRevision: entry.revision);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.trashMoved)));
    }
  } catch (error) {
    if (context.mounted) {
      _showError(context, error);
    }
  }
}

class EntryEditorDialog extends StatefulWidget {
  const EntryEditorDialog({super.key, required this.controller, required this.config, this.entry});

  final VaultController controller;
  final EntryConfig config;
  final VaultEntry? entry;

  @override
  State<EntryEditorDialog> createState() => _EntryEditorDialogState();
}

class _EntryEditorDialogState extends State<EntryEditorDialog> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final List<EditorSection> _pages;
  late final TabController _tabs;
  int _lastTab = 0;

  void _pageChanged() {
    if (_lastTab == _tabs.index) return;
    _lastTab = _tabs.index;
    FocusScope.of(context).unfocus();
    if (_visibleSecrets.isNotEmpty) setState(_visibleSecrets.clear);
  }
  final _controllers = <String, TextEditingController>{};
  final _choices = <String, String>{};
  final _pickedSuggestions = <String, String>{};
  final _booleans = <String, bool>{};
  final _visibleSecrets = <String, bool>{};
  String? _entityRef;
  bool _entityChanged = false;
  bool _hasOpenRenewal = false;
  String? _saveError;
  bool _saving = false;
  bool _currencyChosen = false;
  bool _amountNeedsEdit = false;

  bool _initialized = false;
  AppLocalizations? _lastLanguage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final strings = context.l10n;
    if (_initialized) {
      final old = _lastLanguage!;
      if (old.localeName != strings.localeName) {
        for (final field in widget.config.fields) {
          final input = _controllers[field.key];
          if (input != null && field.key == 'cost' && input.text.isNotEmpty && !_amountNeedsEdit) {
            final value = parseAmount(input.text, old.localeName);
            if (value == null) {
              // A locale switch must not make an ambiguous draft silently valid.
              _amountNeedsEdit = true;
            } else {
              input.text = displayAmount(value, strings.localeName);
            }
          }
          if (input != null && (field.allowCustom || field.suggestions.isNotEmpty)) {
            final picked = _pickedSuggestions[field.key];
            final original = widget.entry?.data[field.key];
            if (picked != null && field.displayOption(old, picked) == input.text) {
              input.text = field.displayOption(strings, picked);
            } else if (original is String && field.displayLabel(old, original) == input.text) {
              input.text = field.displayLabel(strings, original);
            } else if (field.allowCustom) {
              final raw = field.storageValue(old, input.text);
              input.text = field.displayLabel(strings, raw);
            }
          }
        }
        _lastLanguage = strings;
        _saveError = null;
      }
      return;
    }
    _lastLanguage = strings;
    _initialized = true;
    _pages = EditorSection.values.where((section) =>
        widget.config.fields.any((field) => sectionFor(widget.config.type, field) == section)).toList();
    _tabs = TabController(length: _pages.length, vsync: this,
      animationDuration: AppMotion.duration(context, AppMotion.travel))..addListener(_pageChanged);
    for (final field in widget.config.fields) {
      final value = widget.entry?.data[field.key];
      switch (field.kind) {
        case FieldKind.choice:
          if (field.allowCustom) {
            final initial = value?.toString() ?? (widget.entry == null ? field.choices.first.value : '');
            _controllers[field.key] = TextEditingController(text: field.displayLabel(context.l10n, initial));
          } else {
            _choices[field.key] = value?.toString() ?? field.choices.first.value;
          }
        case FieldKind.boolean:
          _booleans[field.key] = value == true;
        default:
          _controllers[field.key] = TextEditingController(text: field.key == 'cost' && value is num
              ? displayAmount(value, strings.localeName) : field.displayLabel(strings, value?.toString() ?? ''));
      }
    }
    _currencyChosen = widget.entry?.data['currency'] != null;
    final entry = widget.entry;
    if (entry != null && _booleans.containsKey('createRenewalReminder')) {
      _hasOpenRenewal = widget.controller.hasOpenRenewalReminder(entry);
    }
    if (widget.config.type == VaultEntryType.reminder) {
      if ((_controllers['status']?.text ?? '').isEmpty) {
        _controllers['status']?.text = widget.config.fields.firstWhere((field) => field.key == 'status').displayLabel(context.l10n, 'open');
      }
      if ((_controllers['recurrenceInterval']?.text ?? '').isEmpty) {
        _controllers['recurrenceInterval']?.text = '1';
      }
      final entityType = widget.entry?.data['entityType'] as String?;
      final entityId = widget.entry?.data['entityId'] as String?;
      if (entityType != null && entityId != null) {
        _entityRef = '$entityType:$entityId';
      }
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 600;
    final largeActions = compact && MediaQuery.textScalerOf(context).scale(14) > 17;
    final dialog = Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: compact ? 10 : 24, vertical: 10),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 544,
        height: (compact ? 488 : 438) + (MediaQuery.textScalerOf(context).scale(14) - 14).clamp(0, 36) * 5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 5, 6, 3),
              child: Row(
                children: [
                  if (largeActions)
                    AnimatedBuilder(animation: _tabs, builder: (_, _) => PopupMenuButton<int>(
                      key: const ValueKey('editor-section-menu'),
                      initialValue: _tabs.index,
                      onSelected: _tabs.animateTo,
                      itemBuilder: (_) => [
                        for (var i = 0; i < _pages.length; i++)
                          CheckedPopupMenuItem(value: i, checked: _tabs.index == i, child: Text(_pages[i].label(context.l10n))),
                      ],
                      child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text('${_tabs.index + 1}/${_pages.length}', style: theme.textTheme.labelLarge),
                          const Icon(Icons.expand_more, size: 18),
                        ])),
                    ))
                  else Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(widget.config.icon, size: 18, color: Theme.of(context).colorScheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.entry == null ? context.l10n.createKind(widget.config.singular(context.l10n)) : context.l10n.editKind(widget.config.singular(context.l10n)),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: LayoutBuilder(builder: (context, bounds) {
                final style = theme.textTheme.titleSmall!;
                final scaler = MediaQuery.textScalerOf(context);
                final labels = [for (final page in _pages) page.label(context.l10n)];
                // Keep equal segments while their full labels fit. Longer translations
                // use a horizontally scrollable tab strip rather than clipped words.
                final scrollTabs = labels.any((label) {
                  final text = TextPainter(text: TextSpan(text: label, style: style),
                    textDirection: Directionality.of(context), textScaler: scaler, maxLines: 1)..layout();
                  final fits = text.width + 12 <= bounds.maxWidth / labels.length;
                  text.dispose();
                  return !fits;
                });
                return DecoratedBox(
                  decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(9)),
                  child: TabBar(
                  key: const ValueKey('editor-sections'),
                  isScrollable: scrollTabs, tabAlignment: scrollTabs ? TabAlignment.start : TabAlignment.fill,
                  labelStyle: style, unselectedLabelStyle: style,
                  controller: _tabs, indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(7)),
                  indicatorPadding: const EdgeInsets.all(3), labelColor: theme.colorScheme.onPrimary,
                  unselectedLabelColor: theme.colorScheme.onSurface,
                  labelPadding: EdgeInsets.symmetric(horizontal: scrollTabs ? 12 : 3),
                  tabs: [for (var i=0; i<_pages.length; i++) Tab(
                    height: (scaler.scale(style.fontSize!) * (style.height ?? 1.4) + 10).clamp(44.0, double.infinity),
                    key: ValueKey('tab-${_pages[i].name}'), child: Text(labels[i], maxLines: 1, softWrap: false))],
                  ),
                );
              }),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: TabBarView(controller: _tabs, children: [
                  for (final page in _pages)
                    LayoutBuilder(builder: (_, constraints) => ListView(
                      key: PageStorageKey(page), primary: false,
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
                      children: [
                        ..._buildFieldRows(constraints.maxWidth >= 440 &&
                            MediaQuery.textScalerOf(context).scale(14) < 20,
                          widget.config.fields.where((f) => sectionFor(widget.config.type, f) == page).toList()),
                        if (widget.config.type == VaultEntryType.reminder && page == EditorSection.basics) _buildEntityPicker(),
                      ],
                    )),
                ]),
              ),
            ),
            const Divider(height: 1),
            if (_saveError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                child: Semantics(liveRegion: true,
                  child: Text(_saveError!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error))),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 5, 12, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (!largeActions) Expanded(child: AnimatedBuilder(animation: _tabs, builder: (_, _) => Text(
                    '${(_tabs.index + 1).toString().padLeft(2, '0')}  /  ${_pages.length.toString().padLeft(2, '0')}',
                    style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)))),
                  if (largeActions)
                    IconButton(tooltip: context.l10n.cancel, icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop())
                  else TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.cancel)),
                  const SizedBox(width: 12),
                  Flexible(flex: largeActions ? 1 : 0, child: FilledButton(
                    style: glassCommitStyle(context),
                    onPressed: _saving ? null : _save,
                    child: largeActions ? Text(_saving ? context.l10n.saving : context.l10n.save) :
                        Row(mainAxisSize: MainAxisSize.min, children: [
                      StatusGlyph(_saving ? Icons.hourglass_top_rounded : Icons.check_rounded),
                      const SizedBox(width: 7),
                      Text(_saving ? context.l10n.saving : context.l10n.save),
                    ]),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return PopScope(canPop: !_saving, child: ExcludeFocus(
      excluding: _saving, child: AbsorbPointer(absorbing: _saving, child: dialog),
    ));
  }

  List<Widget> _buildFieldRows(bool pairFields, List<FieldSpec> fields) {
    final rows = <Widget>[];
    var i = 0;
    while (i < fields.length) {
      final field = fields[i];
      final next = i + 1 < fields.length ? fields[i + 1] : null;
      final canPair = pairFields &&
          field.isCompact &&
          field.kind != FieldKind.boolean &&
          next != null &&
          next.isCompact &&
          next.kind != FieldKind.boolean;
      if (canPair) {
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildField(field)),
              const SizedBox(width: 12),
              Expanded(child: _buildField(next)),
            ],
          ),
        );
        i += 2;
      } else {
        rows.add(_buildField(field));
        i += 1;
      }
      rows.add(const SizedBox(height: 8));
    }
    return rows;
  }

  Widget _buildField(FieldSpec field) {
    if (field.key == 'plan' && widget.config.type == VaultEntryType.subscription) {
      return ValueListenableBuilder<TextEditingValue>(
        valueListenable: _controllers['serviceName']!,
        builder: (_, service, _) => _editableField(field, plansForService(service.text)),
      );
    }
    if (field.presets case final presets?) {
      return _editableField(field, [for (final p in presets) p.name], onPicked: (name) {
        final currency = presets.firstWhere((p) => p.name == name).currency;
        if (!_currencyChosen && currency != null) _controllers['currency']?.text = currency;
      });
    }
    if (field.suggestions.isNotEmpty || field.allowCustom) {
      return _editableField(field, field.allowCustom ? [for (final o in field.choices) o.label] : field.suggestions);
    }
    switch (field.kind) {
      case FieldKind.boolean:
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(schemaLabel(context.l10n, field.label)),
          subtitle: field.key == 'createRenewalReminder' ? Text(
            '${_hasOpenRenewal ? context.l10n.keepReminder : context.l10n.pickRenewalFirst}\n${context.l10n.inAppOnly}',
          ) : null,
          value: _booleans[field.key] ?? false,
          onChanged: (value) => setState(() => _booleans[field.key] = value),
        );
      case FieldKind.choice:
        final selected = _choices[field.key];
        final unknown = selected != null && !field.choices.any((option) => option.value == selected);
        return DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: selected,
          decoration: InputDecoration(
            labelText: field.required ? '${schemaLabel(context.l10n, field.label)} *' : schemaLabel(context.l10n, field.label),
            helperText: unknown ? context.l10n.unknownRule : null,
            helperMaxLines: 3,
          ),
          items: [
            if (unknown) DropdownMenuItem(value: selected, child: Text(context.l10n.originalValue(selected), overflow: TextOverflow.ellipsis)),
            for (final option in field.choices)
              DropdownMenuItem(value: option.value, child: Text(schemaLabel(context.l10n, option.label))),
          ],
          onChanged: (value) => setState(() => _choices[field.key] = value ?? field.choices.first.value),
        );
      case FieldKind.date:
        final controller = _controllers[field.key]!;
        return TextFormField(
          key: ValueKey('${field.key}:${context.l10n.localeName}:${controller.text}'),
          initialValue: displayDate(context, controller.text),
          readOnly: true,
          decoration: InputDecoration(
            labelText: field.required ? '${schemaLabel(context.l10n, field.label)} *' : schemaLabel(context.l10n, field.label),
            hintText: MaterialLocalizations.of(context).dateHelpText,
            helperText: controller.text.isNotEmpty && parseDate(controller.text) == null
                ? context.l10n.invalidDate : field.key == 'dueDate' ? context.l10n.dateHint : null,
            helperMaxLines: 2,
            suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
              if (!field.required && controller.text.isNotEmpty) IconButton(
                tooltip: context.l10n.clearDate, icon: const Icon(Icons.clear),
                onPressed: () => setState(controller.clear),
              ),
              IconButton(tooltip: context.l10n.chooseDate, icon: const Icon(Icons.calendar_month),
                onPressed: () => _pickDate(controller)),
            ]),
          ),
          validator: (_) => _validate(field, controller.text),
          onTap: () => _pickDate(controller),
        );
      case FieldKind.secret:
      case FieldKind.text:
      case FieldKind.multiline:
      case FieldKind.number:
        final controller = _controllers[field.key]!;
        final isMultiline = field.kind == FieldKind.multiline || field.key == 'privateKey';
        final isPassword = PasswordSlot.values.any((s) => s.type == widget.config.type && s.key == field.key);
        final obscure = field.isSecret && !(_visibleSecrets[field.key] ?? false);
        final multiline = isMultiline && !obscure;
        final input = TextFormField(
          controller: controller,
          onChanged: (_) {
            if (field.key == 'cost') _amountNeedsEdit = false;
            EditingActivity.report(context);
          },
          obscureText: obscure,
          readOnly: isMultiline && obscure,
          minLines: multiline ? 2 : 1,
          maxLines: multiline ? 7 : 1,
          autocorrect: !field.isSecret,
          enableSuggestions: !field.isSecret,
          enableIMEPersonalizedLearning: !field.isSecret,
          keyboardType: field.kind == FieldKind.number
              ? const TextInputType.numberWithOptions(decimal: true)
              : multiline
                  ? TextInputType.multiline
                  : field.isSecret ? passwordKeyboardType : TextInputType.text,
          decoration: InputDecoration(
            labelText: field.required ? '${schemaLabel(context.l10n, field.label)} *' : schemaLabel(context.l10n, field.label),
            hintText: field.hint == null ? null : schemaLabel(context.l10n, field.hint!),
            suffixIcon: field.isSecret
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isPassword)
                        WardButton(
                          tooltip: context.l10n.generator,
                          icon: const Icon(WardIcons.generate),
                          onPressed: () async {
                            final generated = await showPasswordGenerator(context);
                            if (mounted && generated != null) {
                              setState(() => controller.text = generated);
                            }
                          },
                        ),
                      WardButton(
                        tooltip: obscure ? context.l10n.show : context.l10n.hide,
                        icon: StatusGlyph(obscure ? WardIcons.reveal : WardIcons.conceal),
                        onPressed: () => setState(() => _visibleSecrets[field.key] = obscure),
                      ),
                    ],
                  )
                : null,
          ),
          validator: (value) => _validate(field, value),
        );
        final scoped = field.isSecret ? PasswordImeScope(child: input) : input;
        if (isPassword) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [scoped, PasswordStrengthBar(controller: controller)],
          );
        }
        return scoped;
    }
  }

  Widget _editableField(FieldSpec field, List<String> options, {ValueChanged<String>? onPicked}) {
    return EditableChoiceField(
      key: ValueKey(field.key),
      label: field.required ? '${schemaLabel(context.l10n, field.label)} *' : schemaLabel(context.l10n, field.label),
      controller: _controllers[field.key]!,
      options: [for (final option in options) field.displayOption(context.l10n, option)],
      onPicked: (label) {
        final stored = options.firstWhere((o) => field.displayOption(context.l10n, o) == label, orElse: () => label);
        _pickedSuggestions[field.key] = stored;
        onPicked?.call(stored);
      },
      onEdited: () {
        _pickedSuggestions.remove(field.key);
        if (field.key == 'currency') _currencyChosen = true;
      },
      helper: field.key == 'billingCycle' ? context.l10n.billingHint
          : field.key == 'status' && widget.config.type == VaultEntryType.reminder ? context.l10n.statusHint : null,
      validator: (value) => _validate(field, value),
    );
  }

  Widget _buildEntityPicker() {
    final items = <DropdownMenuItem<String?>>[
      DropdownMenuItem(value: null, child: Text(context.l10n.noLink)),
    ];
    for (final type in const [
      VaultEntryType.bankCard,
      VaultEntryType.credential,
      VaultEntryType.subscription,
      VaultEntryType.vpsServer,
    ]) {
      final config = entryConfigs[type]!;
      for (final entry in widget.controller.entriesOf(type)) {
        items.add(
          DropdownMenuItem(
            value: '${type.name}:${entry.id}',
            child: Text('${config.singular(context.l10n)} · ${config.titleOf(entry, context.l10n)}', overflow: TextOverflow.ellipsis),
          ),
        );
      }
    }
    if (_entityRef != null && !items.any((item) => item.value == _entityRef)) {
      items.add(DropdownMenuItem(value: _entityRef, child: Text(context.l10n.keepLink)));
    }
    return DropdownButtonFormField<String?>(
      initialValue: _entityRef,
      isExpanded: true,
      decoration: InputDecoration(labelText: context.l10n.linked, helperText: context.l10n.linkHint),
      items: items,
      onChanged: (value) => setState(() {
        _entityRef = value;
        _entityChanged = true;
      }),
    );
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final initial = parseDate(controller.text) ?? DateTime.now().add(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(DateTime(2000)) ? initial : DateTime(2000),
      lastDate: initial.isAfter(DateTime(2100, 12, 31)) ? initial : DateTime(2100, 12, 31),
      builder: (context, picker) {
        final mq = MediaQuery.of(context);
        // A desktop window is landscape, but its calendar is a narrow dialog.
        // Let short windows retain Material's space-saving landscape treatment.
        if (mq.size.aspectRatio <= 1 || mq.size.height - mq.viewInsets.bottom < 590) return picker!;
        return MediaQuery(data: mq.copyWith(size: Size(380, mq.size.height)), child: picker!);
      },
    );
    if (mounted && picked != null) {
      final month = picked.month.toString().padLeft(2, '0');
      final day = picked.day.toString().padLeft(2, '0');
      setState(() => controller.text = '${picked.year}-$month-$day');
    }
  }

  String? _validate(FieldSpec field, String? value) {
    final text = value?.trim() ?? '';
    if (field.required && text.isEmpty) {
      return context.l10n.requiredField;
    }
    if (field.key == 'renewalDate' && text.isEmpty && _booleans['createRenewalReminder'] == true) {
      return context.l10n.needDate;
    }
    if (field.key == 'totpSecret' && text.isNotEmpty && value != widget.entry?.data[field.key]) {
      final params = parseTotp(text);
      if (params == null) return context.l10n.invalidTotp;
      params.destroy();
    }
    if (text.isNotEmpty && field.kind == FieldKind.number) {
      if (field.key == 'cost') {
        if (_amountNeedsEdit || parseAmount(text, context.l10n.localeName) == null) return context.l10n.amountFormat;
      } else if (num.tryParse(text)?.isFinite != true) {
        return context.l10n.needNumber;
      }
    }
    if (text.isNotEmpty && field.key == 'recurrenceInterval' && (int.tryParse(text) ?? 0) < 1) {
      return context.l10n.positiveInterval;
    }
    if (text.isNotEmpty && field.kind == FieldKind.date && parseDate(text) == null) {
      if (!field.required && text == widget.entry?.data[field.key] &&
          !(field.key == 'renewalDate' && _booleans['createRenewalReminder'] == true)) {
        return null;
      }
      return context.l10n.invalidDate;
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    // PageView mounts only nearby fields. Validate the complete draft before writing.
    for (final field in widget.config.fields) {
      final error = _validate(field, _controllers[field.key]?.text ?? _choices[field.key]);
      if (error != null) {
        _tabs.index = _pages.indexOf(sectionFor(widget.config.type, field));
        setState(() => _saveError = '${schemaLabel(context.l10n, field.label)}: $error');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _formKey.currentState?.validate();
        });
        return;
      }
    }
    final result = <String, Object?>{...?widget.entry?.data};
    for (final field in widget.config.fields) {
      result.remove(field.key);
      switch (field.kind) {
        case FieldKind.choice:
          if (field.allowCustom) {
            final label = _controllers[field.key]!.text.trim();
            if (label.isNotEmpty) {
              final original = widget.entry?.data[field.key];
              result[field.key] = original is String && field.displayLabel(context.l10n, original) == label ? original : field.storageValue(context.l10n, label);
            }
          } else {
            result[field.key] = _choices[field.key];
          }
        case FieldKind.boolean:
          result[field.key] = _booleans[field.key] ?? false;
        case FieldKind.number:
          final text = _controllers[field.key]!.text.trim();
          if (text.isNotEmpty) {
            result[field.key] = field.key == 'cost' ? parseAmount(text, context.l10n.localeName)! : num.parse(text);
          }
        default:
          final raw = _controllers[field.key]!.text;
          final text = field.isSecret ? raw : raw.trim();
          if (text.isNotEmpty) {
            final original = widget.entry?.data[field.key];
            result[field.key] = _pickedSuggestions[field.key] ??
                (original is String && field.displayLabel(context.l10n, original) == text ? original : text);
          }
      }
    }
    if (widget.config.type == VaultEntryType.reminder) {
      result['recurrence'] = result['recurrence'] ?? 'none';
      result['recurrenceInterval'] = result['recurrenceInterval'] ?? 1;
      result['status'] = result['status'] ?? 'open';
      if (result['dueDate'] is String) {
        final originalDueDate = widget.entry?.data['dueDate'];
        final existingAnchor = widget.entry?.data['recurrenceAnchorDate'];
        result['recurrenceAnchorDate'] =
            existingAnchor is String && parseDate(existingAnchor) != null && originalDueDate == result['dueDate']
                ? existingAnchor : result['dueDate'];
      }
      if (_entityChanged) {
        result.remove('entityType');
        result.remove('entityId');
        if (_entityRef != null) {
          final separator = _entityRef!.indexOf(':');
          result['entityType'] = _entityRef!.substring(0, separator);
          result['entityId'] = _entityRef!.substring(separator + 1);
        }
        if (widget.entry != null && (result['entityType'] != widget.entry!.data['entityType'] ||
            result['entityId'] != widget.entry!.data['entityId'])) {
          result['autoRenewal'] = false;
        }
      }
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await widget.controller.saveEntry(widget.config.type, result,
          id: widget.entry?.id, expectedRevision: widget.entry?.revision);
      if (mounted && widget.controller.isUnlocked) Navigator.of(context).pop(result['createRenewalReminder'] == true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = userFacingMessage(error, context);
      });
    }
  }
}

Future<void> showEntryDetail(BuildContext context, EntryConfig config, VaultEntry entry) {
  final visible = <String, bool>{};
  return showVaultDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) {
        final narrow = MediaQuery.sizeOf(context).width < 520;
        final rows = <Widget>[];
        for (final item in entry.data.entries) {
          if (_skipDetailKey(item.key) || item.value == null || item.value.toString().isEmpty) {
            continue;
          }
          final field = config.fields.where((candidate) => candidate.key == item.key).firstOrNull;
          if (field == null && item.key != 'lastCompletedAt') continue;
          final secret = field?.isSecret == true;
          final isVisible = visible[item.key] == true;
          final value = _displayValue(context, item.key, item.value, field, secret && !isVisible);
          final label = Text(field == null ? _fallbackLabel(context, item.key) : schemaLabel(context.l10n, field.label), style: Theme.of(context).textTheme.labelLarge);
          final content = secret ? Text(value) : SelectableText(detailText(context.l10n, entry, item.key, value));
          rows.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!narrow) SizedBox(width: 112, child: label),
                  Expanded(child: narrow
                      ? Column(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [label, const SizedBox(height: 4), content])
                      : content),
                  if (secret)
                    WardButton(
                      tooltip: isVisible ? context.l10n.hide : context.l10n.show,
                      icon: StatusGlyph(isVisible ? WardIcons.conceal : WardIcons.reveal),
                      onPressed: () => setState(() => visible[item.key] = !isVisible),
                    ),
                  CopyFeedbackButton(readValue: () => item.value.toString(), sensitive: secret),
                ],
              ),
            ),
          );
        }
        final totpSecret = entry.data['totpSecret'];
        final showTotp = entry.type == VaultEntryType.credential && totpSecret is String && totpSecret.trim().isNotEmpty;
        return AlertDialog(
          title: Text(config.titleOf(entry, context.l10n)),
          content: SizedBox(
            width: narrow ? 400 : 490,
            child: ConstrainedBox(constraints: const BoxConstraints(maxHeight: 520),
            child: rows.isEmpty && !showTotp
                ? Text(context.l10n.noDetail)
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        if (showTotp) TotpCodeCard(secretText: totpSecret),
                        ...rows,
                      ],
                    ),
                  )),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(context.l10n.close)),
          ],
        );
      },
    ),
  );
}

bool _skipDetailKey(String key) {
  return const {'createRenewalReminder', 'entityType', 'entityId', 'recurrenceAnchorDate', 'favorite'}.contains(key);
}

String _fallbackLabel(BuildContext context, String key) {
  return switch (key) {
    'lastCompletedAt' => context.l10n.lastCompleted,
    'createdAt' => context.l10n.createdAt,
    'updatedAt' => context.l10n.updatedAt,
    _ => key,
  };
}

String _displayValue(BuildContext context, String key, Object? value, FieldSpec? field, bool masked) {
  if (masked) {
    return '••••••••';
  }
  if (field?.kind == FieldKind.choice) {
    for (final option in field!.choices) {
      if (option.value == value) {
        return schemaLabel(context.l10n, option.label);
      }
    }
  }
  if (key.endsWith('At') || key.endsWith('Date') || key == 'dueDate') {
    return displayDate(context, value.toString());
  }
  return field?.displayLabel(context.l10n, value.toString()) ?? value.toString();
}

void _showError(BuildContext context, Object error) {
  if (!context.mounted) {
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(userFacingMessage(error, context))),
  );
}
