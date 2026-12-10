import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'app_localizations.dart';
import 'app_localizations_zh.dart';

extension AppStrings on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ?? AppLocalizationsZh();
}

const languageNames = {
  'zh': '简体中文', 'zh-Hant': '繁體中文', 'en': 'English', 'ja': '日本語',
  'ko': '한국어', 'fr': 'Français', 'de': 'Deutsch', 'es': 'Español',
};

Locale resolveLanguage(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final locale in preferred ?? const <Locale>[]) {
    if (locale.languageCode == 'zh') {
      final traditional = locale.scriptCode == 'Hant' ||
          (locale.scriptCode == null && const {'TW', 'HK', 'MO'}.contains(locale.countryCode));
      return traditional ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant') : const Locale('zh');
    }
    if (languageNames.containsKey(locale.languageCode)) return locale;
  }
  return const Locale('zh');
}

class LanguagePreference extends ChangeNotifier {
  LanguagePreference({String initial = 'zh', this.file}) : _tag = initial;
  final File? file;
  String _tag;
  String get tag => _tag;
  Locale? get locale => _tag == 'system' ? null : _tag == 'zh-Hant'
      ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant') : Locale(_tag);
  Future<void> _writes = Future.value();

  static Future<LanguagePreference> load() async {
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}ui-language.txt');
    var tag = 'zh';
    try {
      final value = (await file.readAsString()).trim();
      if (languageNames.containsKey(value) || value == 'system') tag = value;
    } on FileSystemException {
      // First run or unreadable preference: the vault is independent.
    }
    return LanguagePreference(initial: tag, file: file);
  }

  Future<void> select(String next) {
    if ((!languageNames.containsKey(next) && next != 'system') || _tag == next) return Future.value();
    _tag = next;
    notifyListeners();
    final target = file;
    if (target == null) return Future.value();
    final write = _writes.then((_) async {
      await target.parent.create(recursive: true);
      await target.writeAsString(next, flush: true);
    });
    _writes = write.catchError((Object _) {});
    return write;
  }
}

class LanguageScope extends InheritedNotifier<LanguagePreference> {
  const LanguageScope({super.key, required LanguagePreference preference, required super.child})
      : super(notifier: preference);
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final pref = context.dependOnInheritedWidgetOfExactType<LanguageScope>()?.notifier;
    if (pref == null) return const SizedBox.shrink();
    return PopupMenuButton<String>(
      tooltip: context.l10n.language, icon: const Icon(Icons.language_outlined, size: 20),
      initialValue: pref.tag,
      itemBuilder: (_) => [
        for (final item in {'system': context.l10n.system, ...languageNames}.entries)
          CheckedPopupMenuItem(value: item.key, checked: item.key == pref.tag, child: Text(item.value)),
      ],
      onSelected: (tag) async {
        try {
          await pref.select(tag);
        } on FileSystemException {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.ioError)));
        }
      },
    );
  }
}
