import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/vault_store.dart';
import 'l10n/app_localizations.dart';
import 'l10n/language.dart';
import 'state/vault_controller.dart';
import 'ui/app_theme.dart';
import 'ui/auth_screen.dart';
import 'ui/editing_activity.dart';
import 'ui/home_shell.dart';
import 'ui/secret_clipboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['Noto Sans SC'],
      await rootBundle.loadString('assets/fonts/OFL.txt'),
    );
  });
  final store = await VaultStore.defaultStore();
  final controller = VaultController(store);
  await controller.initialize();
  runApp(AccountManagerApp(controller: controller, language: await LanguagePreference.load()));
}

class AccountManagerApp extends StatefulWidget {
  const AccountManagerApp({super.key, required this.controller, this.language});

  final VaultController controller;
  final LanguagePreference? language;
  @override
  State<AccountManagerApp> createState() => _AccountManagerAppState();
}

class _AccountManagerAppState extends State<AccountManagerApp> with WidgetsBindingObserver {
  final _defaultLanguage = LanguagePreference();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // This observer survives replacement of the unlocked Navigator.
    if (state == AppLifecycleState.resumed) unawaited(SecretClipboard.onResume());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _defaultLanguage.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final language = widget.language ?? _defaultLanguage;
    final controller = widget.controller;
    final light = buildAppTheme(Brightness.light);
    final dark = buildAppTheme(Brightness.dark);
    return ListenableBuilder(
      listenable: Listenable.merge([controller, language]),
      builder: (context, _) => LanguageScope(preference: language, child: MaterialApp(
        // Replacing the Navigator drops the entire unlocked route stack, even
        // dialogs, dropdowns and selectable text overlays holding cleartext.
        key: ValueKey(controller.lifecycle),
        onGenerateTitle: (context) => context.l10n.appName,
        locale: language.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        localeListResolutionCallback: resolveLanguage,
        debugShowCheckedModeBanner: false,
        theme: light,
        darkTheme: dark,
        builder: (context, navigator) => _WindowTitle(
          title: context.l10n.appName,
          child: controller.isUnlocked ? _SessionGuard(controller: controller, child: navigator!) : navigator!,
        ),
        home: switch (controller.lifecycle) {
          VaultLifecycle.loading => const Scaffold(body: Center(child: CircularProgressIndicator())),
          VaultLifecycle.setup || VaultLifecycle.locked => AuthScreen(controller: controller),
          VaultLifecycle.unlocked => HomeShell(controller: controller),
        },
      )),
    );
  }
}

class _WindowTitle extends StatefulWidget {
  const _WindowTitle({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  State<_WindowTitle> createState() => _WindowTitleState();
}

class _WindowTitleState extends State<_WindowTitle> {
  static const _channel = MethodChannel('account_manager/window');
  @override
  void initState() {
    super.initState();
    _sync();
  }
  @override
  void didUpdateWidget(_WindowTitle old) {
    super.didUpdateWidget(old);
    if (old.title != widget.title) _sync();
  }
  Future<void> _sync() async {
    if (defaultTargetPlatform != TargetPlatform.windows) return;
    try {
      await _channel.invokeMethod<void>('setTitle', widget.title);
    } on MissingPluginException {
      // Embedders without native chrome (including widget tests).
    }
  }
  @override
  Widget build(BuildContext context) => widget.child;
}

class _SessionGuard extends StatefulWidget {
  const _SessionGuard({required this.controller, required this.child});
  final VaultController controller;
  final Widget child;

  @override
  State<_SessionGuard> createState() => _SessionGuardState();
}

class _SessionGuardState extends State<_SessionGuard> with WidgetsBindingObserver {
  static const delay = Duration(minutes: 15);
  Timer? _timer;
  late DateTime _deadline;

  @override
  void initState() {
    super.initState();
    _arm();
    HardwareKeyboard.instance.addHandler(_onKey);
    WidgetsBinding.instance.addObserver(this);
  }

  void _arm() {
    _deadline = DateTime.now().add(delay);
    _timer?.cancel();
    _timer = Timer(delay, widget.controller.lock);
  }

  void _activity() {
    if (!widget.controller.isUnlocked) return;
    if (!DateTime.now().isBefore(_deadline)) {
      widget.controller.lock();
    } else {
      _arm();
    }
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent || event is KeyRepeatEvent) _activity();
    return false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final mobile =
        defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;
    if (state == AppLifecycleState.paused && mobile && !widget.controller.pickingFile) {
      widget.controller.lock();
    }
    if (state == AppLifecycleState.resumed && !DateTime.now().isBefore(_deadline)) {
      widget.controller.lock();
    }
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<EditingActivity>(
        onNotification: (_) { _activity(); return false; },
        child: Listener(onPointerDown: (_) => _activity(), onPointerSignal: (_) => _activity(), child: widget.child),
      );

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_onKey);
    unawaited(SecretClipboard.clear());
    super.dispose();
  }
}
