
import 'package:flutter/material.dart';

import '../core/recurrence.dart';
import '../core/vault_models.dart';
import '../l10n/app_localizations.dart';
import '../l10n/language.dart';
import '../l10n/schema_labels.dart';
import 'ward_icons.dart';

enum FieldKind { text, multiline, secret, number, date, choice, boolean }

class ChoiceOption {
  const ChoiceOption(this.value, this.label);

  final String value;
  final String label;
}

/// 常见服务/服务商预设。选中后填入名称，并按需建议币种；用户始终可以直接手动输入。
class ServicePreset {
  const ServicePreset(this.name, {this.currency, this.plans = const []});

  final String name;
  final String? currency;
  final List<String> plans;
}

const aiServicePresets = <ServicePreset>[
  ServicePreset('ChatGPT', currency: 'USD', plans: ['Free', 'Go', 'Plus', 'Pro', 'Business', 'Enterprise']),
  ServicePreset('Claude', currency: 'USD', plans: ['Free', 'Pro', 'Max', 'Team', 'Enterprise']),
  ServicePreset('Gemini (Google AI)', currency: 'USD', plans: ['Google AI Plus', 'Google AI Pro', 'Google AI Ultra']),
  ServicePreset('Microsoft Copilot', currency: 'USD'),
  ServicePreset('GitHub Copilot', currency: 'USD', plans: ['Free', 'Pro', 'Pro+', 'Business', 'Enterprise']),
  ServicePreset('Cursor', currency: 'USD', plans: ['Hobby', 'Pro', 'Pro+', 'Ultra', 'Teams', 'Enterprise']),
  ServicePreset('Windsurf', currency: 'USD'),
  ServicePreset('Devin', currency: 'USD'),
  ServicePreset('Perplexity', currency: 'USD'),
  ServicePreset('Midjourney', currency: 'USD', plans: ['Basic', 'Standard', 'Pro', 'Mega']),
  ServicePreset('Poe', currency: 'USD'),
  ServicePreset('Suno', currency: 'USD'),
  ServicePreset('Runway', currency: 'USD'),
  ServicePreset('Notion AI', currency: 'USD'),
  ServicePreset('DeepSeek', currency: 'CNY'),
  ServicePreset('Kimi', currency: 'CNY'),
  ServicePreset('豆包', currency: 'CNY'),
  ServicePreset('通义千问', currency: 'CNY'),
  ServicePreset('文心一言', currency: 'CNY'),
  ServicePreset('腾讯元宝', currency: 'CNY'),
  ServicePreset('智谱清言', currency: 'CNY'),
  ServicePreset('讯飞星火', currency: 'CNY'),
];

const genericPlans = ['免费版', '个人版', '专业版', '团队版', '企业版', '按量计费'];
const paymentMethods = ['信用卡', '借记卡', '支付宝', '微信支付', 'PayPal', 'Apple Pay', 'Google Pay', '银行转账', '账户余额', '礼品卡'];

List<String> plansForService(String service) {
  final name = service.trim().toLowerCase();
  for (final preset in aiServicePresets) {
    final full = preset.name.toLowerCase();
    if (preset.plans.isNotEmpty && (name == full || name == full.split(' (').first)) return preset.plans;
  }
  return genericPlans;
}

const vpsProviderPresets = <ServicePreset>[
  ServicePreset('Vultr', currency: 'USD'),
  ServicePreset('DigitalOcean', currency: 'USD'),
  ServicePreset('Hetzner', currency: 'EUR'),
  ServicePreset('Linode (Akamai)', currency: 'USD'),
  ServicePreset('AWS', currency: 'USD'),
  ServicePreset('Oracle Cloud', currency: 'USD'),
  ServicePreset('Google Cloud', currency: 'USD'),
  ServicePreset('Azure', currency: 'USD'),
  ServicePreset('搬瓦工 (BandwagonHost)', currency: 'USD'),
  ServicePreset('RackNerd', currency: 'USD'),
  ServicePreset('阿里云', currency: 'CNY'),
  ServicePreset('腾讯云', currency: 'CNY'),
  ServicePreset('华为云', currency: 'CNY'),
  ServicePreset('UCloud', currency: 'CNY'),
];

class FieldSpec {
  const FieldSpec({
    required this.key,
    required this.label,
    this.kind = FieldKind.text,
    this.required = false,
    this.choices = const <ChoiceOption>[],
    this.hint,
    this.compactWidth,
    this.presets,
    this.suggestions = const [],
    this.allowCustom = false,
  });

  final String key;
  final String label;
  final FieldKind kind;
  final bool required;
  final List<ChoiceOption> choices;
  final String? hint;

  /// 宽屏对话框中是否可以与相邻短字段共用一行。
  /// 未显式指定时，下拉/数字/日期视为短字段。
  final bool? compactWidth;

  /// 常见服务预设。非空时该文本字段渲染为"可检索选择 + 手动输入"组合框。
  final List<ServicePreset>? presets;
  final List<String> suggestions;
  final bool allowCustom;

  String labelFor(String value) => choices.where((o) => o.value == value).firstOrNull?.label ?? value;
  String valueFor(String label) => choices.where((o) => o.label == label).firstOrNull?.value ?? label;

  bool _knownSuggestion(String value) => suggestions.contains(value);

  String displayOption(AppLocalizations l, String label) =>
      choices.any((o) => o.label == label) || _knownSuggestion(label) ? schemaLabel(l, label) : label;

  String displayLabel(AppLocalizations l, String value) {
    final choice = choices.where((o) => o.value == value).firstOrNull;
    return choice == null ? (_knownSuggestion(value) ? schemaLabel(l, value) : value) : schemaLabel(l, choice.label);
  }

  String storageValue(AppLocalizations l, String label) {
    for (final o in choices) {
      if (schemaLabel(l, o.label) == label) return o.value;
    }
    return suggestions.where((s) => schemaLabel(l, s) == label).firstOrNull ?? label;
  }

  bool get isSecret => kind == FieldKind.secret;

  bool get isCompact =>
      compactWidth ?? (kind == FieldKind.choice || kind == FieldKind.number || kind == FieldKind.date);
}

class EntryConfig {
  const EntryConfig({
    required this.type,
    required this.title,
    required this.singularTitle,
    required this.icon,
    required this.fields,
    required this.titleKeys,
    required this.subtitleKeys,
  });

  final VaultEntryType type;
  final String title;
  final String singularTitle;
  final IconData icon;
  final List<FieldSpec> fields;
  final List<String> titleKeys;
  final List<String> subtitleKeys;

  String singular(AppLocalizations l) => type == VaultEntryType.bankCard ? l.card : schemaLabel(l, singularTitle);

  String titleOf(VaultEntry entry, [AppLocalizations? l]) {
    for (final key in titleKeys) {
      final value = entry.data[key];
      if (value is String && value.trim().isNotEmpty) {
        if (l != null && _generatedReminder(entry) && value.endsWith(' 续费')) {
          return l.renewTitle(value.substring(0, value.length - 3));
        }
        return value;
      }
    }
    return l?.unnamed ?? '未命名';
  }

  String subtitleOf(VaultEntry entry, [BuildContext? context]) {
    final parts = <String>[];
    for (final key in subtitleKeys) {
      final value = entry.data[key];
      if (value != null && value.toString().isNotEmpty) {
        final field = fields.where((f) => f.key == key).firstOrNull;
        final raw = value.toString();
        parts.add(context == null ? field?.labelFor(raw) ?? raw : field?.kind == FieldKind.date
            ? displayDate(context, raw) : field?.displayLabel(context.l10n, raw) ?? raw);
      }
    }
    return parts.join(' · ');
  }
}

bool _generatedReminder(VaultEntry entry) => entry.type == VaultEntryType.reminder &&
    (entry.data['autoRenewal'] == true ||
        (entry.data['autoRenewal'] == null && entry.data['description'] == '自动创建的续费提醒'));

String detailText(AppLocalizations l, VaultEntry entry, String key, String value) {
  if (_generatedReminder(entry)) {
    if (key == 'title') return reminderConfig.titleOf(entry, l);
    if (key == 'description' && value == '自动创建的续费提醒') return l.autoRenew;
  }
  return value;
}

String displayDate(BuildContext context, String? raw) {
  final parsed = parseDate(raw);
  return parsed == null ? raw ?? '' : MaterialLocalizations.of(context).formatShortDate(parsed);
}

String repeatLabel(AppLocalizations l, String rule, int interval) {
  final n = interval < 1 ? 1 : interval;
  return switch (rule) {
    'none' => l.noRepeat,
    'daily' => n == 1 ? l.daily : l.everyDays(n),
    'weekly' => n == 1 ? l.weekly : l.everyWeeks(n),
    'monthly' => n == 1 ? l.monthly : l.everyMonths(n),
    'yearly' => n == 1 ? l.yearly : l.everyYears(n),
    'custom' => l.everyDays(n),
    _ => rule,
  };
}

const billingCycleChoices = <ChoiceOption>[
  ChoiceOption('none', '不循环'),
  ChoiceOption('weekly', '每周'),
  ChoiceOption('monthly', '每月'),
  ChoiceOption('quarterly', '每季度'),
  ChoiceOption('semiannually', '每半年'),
  ChoiceOption('yearly', '每年'),
];

const currencyChoices = <ChoiceOption>[
  ChoiceOption('CNY', 'CNY'),
  ChoiceOption('USD', 'USD'),
  ChoiceOption('JPY', 'JPY'),
  ChoiceOption('EUR', 'EUR'),
  ChoiceOption('HKD', 'HKD'),
  ChoiceOption('GBP', 'GBP'),
  ChoiceOption('CAD', 'CAD'),
  ChoiceOption('TWD', 'TWD'),
];

final bankCardConfig = EntryConfig(
  type: VaultEntryType.bankCard,
  title: '银行卡',
  singularTitle: '银行卡',
  icon: Icons.credit_card,
  titleKeys: const ['label', 'bankName'],
  subtitleKeys: const ['bankName', 'cardType', 'last4'],
  fields: const [
    FieldSpec(key: 'label', label: '名称', required: true, hint: '例如：工资卡'),
    FieldSpec(key: 'bankName', label: '银行'),
    FieldSpec(
      key: 'cardType',
      label: '类型',
      kind: FieldKind.choice,
      allowCustom: true,
      choices: [
        ChoiceOption('debit', '借记卡'),
        ChoiceOption('credit', '信用卡'),
        ChoiceOption('prepaid', '预付卡'),
        ChoiceOption('other', '其他'),
      ],
    ),
    FieldSpec(key: 'last4', label: '后四位', compactWidth: true),
    FieldSpec(key: 'cardNumber', label: '完整卡号', kind: FieldKind.secret),
    FieldSpec(key: 'cvv', label: 'CVV/CVC', kind: FieldKind.secret),
    FieldSpec(key: 'expiryDate', label: '有效期', hint: 'MM/YY'),
    FieldSpec(key: 'billingAddress', label: '账单地址', kind: FieldKind.multiline),
    FieldSpec(key: 'notes', label: '备注', kind: FieldKind.multiline),
  ],
);

final credentialConfig = EntryConfig(
  type: VaultEntryType.credential,
  title: '账号密码',
  singularTitle: '账号',
  icon: WardIcons.credential,
  titleKeys: const ['title'],
  subtitleKeys: const ['username', 'category'],
  fields: const [
    FieldSpec(key: 'title', label: '名称', required: true),
    FieldSpec(key: 'username', label: '用户名'),
    FieldSpec(key: 'url', label: '网址'),
    FieldSpec(key: 'category', label: '分类', hint: '例如：工作、AI、邮箱'),
    FieldSpec(key: 'password', label: '密码', kind: FieldKind.secret),
    FieldSpec(key: 'totpSecret', label: '二次验证密钥', kind: FieldKind.secret),
    FieldSpec(key: 'notes', label: '备注', kind: FieldKind.multiline),
  ],
);

final subscriptionConfig = EntryConfig(
  type: VaultEntryType.subscription,
  title: 'AI 订阅',
  singularTitle: '订阅',
  icon: Icons.smart_toy_outlined,
  titleKeys: const ['serviceName'],
  subtitleKeys: const ['plan', 'renewalDate', 'cost'],
  fields: const [
    FieldSpec(key: 'serviceName', label: '服务名称', required: true, presets: aiServicePresets),
    FieldSpec(key: 'plan', label: '套餐', suggestions: genericPlans),
    FieldSpec(key: 'cost', label: '费用', kind: FieldKind.number),
    FieldSpec(key: 'currency', label: '币种', kind: FieldKind.choice, choices: currencyChoices, allowCustom: true),
    FieldSpec(key: 'billingCycle', label: '计费周期', kind: FieldKind.choice, choices: billingCycleChoices, allowCustom: true),
    FieldSpec(key: 'renewalDate', label: '续费日期', kind: FieldKind.date),
    FieldSpec(key: 'paymentMethod', label: '支付方式', suggestions: paymentMethods),
    FieldSpec(key: 'accountHint', label: '账号提示'),
    FieldSpec(
      key: 'status',
      label: '状态',
      kind: FieldKind.choice,
      allowCustom: true,
      choices: [
        ChoiceOption('active', '使用中'),
        ChoiceOption('paused', '暂停'),
        ChoiceOption('cancelled', '已取消'),
      ],
    ),
    FieldSpec(key: 'createRenewalReminder', label: '本次保存时创建或更新续费提醒', kind: FieldKind.boolean),
    FieldSpec(key: 'notes', label: '备注', kind: FieldKind.multiline),
  ],
);

final vpsConfig = EntryConfig(
  type: VaultEntryType.vpsServer,
  title: 'VPS 服务器',
  singularTitle: 'VPS',
  icon: Icons.dns_outlined,
  titleKeys: const ['name'],
  subtitleKeys: const ['provider', 'ipAddress', 'renewalDate'],
  fields: const [
    FieldSpec(key: 'name', label: '名称', required: true),
    FieldSpec(key: 'provider', label: '服务商', presets: vpsProviderPresets),
    FieldSpec(key: 'region', label: '地区'),
    FieldSpec(key: 'ipAddress', label: 'IP 地址'),
    FieldSpec(key: 'sshPort', label: 'SSH 端口', kind: FieldKind.number),
    FieldSpec(key: 'username', label: '用户名'),
    FieldSpec(key: 'cost', label: '费用', kind: FieldKind.number),
    FieldSpec(key: 'currency', label: '币种', kind: FieldKind.choice, choices: currencyChoices, allowCustom: true),
    FieldSpec(key: 'billingCycle', label: '计费周期', kind: FieldKind.choice, choices: billingCycleChoices, allowCustom: true),
    FieldSpec(key: 'renewalDate', label: '续费日期', kind: FieldKind.date),
    FieldSpec(
      key: 'status',
      label: '状态',
      kind: FieldKind.choice,
      allowCustom: true,
      choices: [
        ChoiceOption('active', '运行中'),
        ChoiceOption('stopped', '已停止'),
        ChoiceOption('retired', '已下线'),
      ],
    ),
    FieldSpec(key: 'createRenewalReminder', label: '本次保存时创建或更新续费提醒', kind: FieldKind.boolean),
    FieldSpec(key: 'sshPassword', label: 'SSH 密码', kind: FieldKind.secret),
    FieldSpec(key: 'privateKey', label: 'SSH 私钥', kind: FieldKind.secret),
    FieldSpec(key: 'privateKeyPassphrase', label: '私钥口令', kind: FieldKind.secret),
    FieldSpec(key: 'notes', label: '备注', kind: FieldKind.multiline),
  ],
);

final reminderConfig = EntryConfig(
  type: VaultEntryType.reminder,
  title: '提醒与定期事项',
  singularTitle: '提醒',
  icon: Icons.notifications_outlined,
  titleKeys: const ['title'],
  subtitleKeys: const ['dueDate', 'recurrence'],
  fields: const [
    FieldSpec(key: 'title', label: '标题', required: true),
    FieldSpec(key: 'description', label: '说明', kind: FieldKind.multiline),
    FieldSpec(key: 'dueDate', label: '到期日期', kind: FieldKind.date, required: true),
    FieldSpec(
      key: 'recurrence',
      label: '循环',
      kind: FieldKind.choice,
      choices: [
        ChoiceOption('none', '不重复'),
        ChoiceOption('daily', '每天'),
        ChoiceOption('weekly', '每周'),
        ChoiceOption('monthly', '每月'),
        ChoiceOption('yearly', '每年'),
        ChoiceOption('custom', '自定义天数'),
      ],
    ),
    FieldSpec(key: 'recurrenceInterval', label: '循环间隔', kind: FieldKind.number, hint: '例如每 2 周填 2'),
    FieldSpec(
      key: 'status',
      label: '状态',
      kind: FieldKind.choice,
      allowCustom: true,
      choices: [
        ChoiceOption('open', '待处理'),
        ChoiceOption('done', '已完成'),
      ],
    ),
  ],
);

final entryConfigs = <VaultEntryType, EntryConfig>{
  for (final config in [bankCardConfig, credentialConfig, subscriptionConfig, vpsConfig, reminderConfig])
    config.type: config,
};
