# Local Account Manager

[简体中文](.github/README.md) · **English**

An offline Flutter vault for passwords, one-time codes, subscriptions, servers, cards and renewal reminders. No sign-up or cloud account is required. Unlock it with your master password; move data between devices with an encrypted backup.

## Switch to English

The first launch is in Simplified Chinese. **Open the globe menu on the lock screen and choose `English`.** The same menu is available in the main window. Your choice takes effect immediately and is remembered on this device. Choose **System default** to follow a supported device language. All translations ship with the app.

简体中文 · 繁體中文 · English · 日本語 · 한국어 · Français · Deutsch · Español

- The calendar, password-action tooltips and validation messages follow the app language. For decimals, enter `9.99` in English or `9,99` in German, French and Spanish. **Enter twelve thousand as `12000`**, without a thousands separator: this version saves `12.000` as `12` even in German and Spanish.
- Changing language does not translate a saved username, password, note or service name, or rewrite an encrypted backup. Built-in choices can display translated labels without changing their stored values.
- The globe menu controls the **app**, not the operating system. Android launcher labels follow the device language. The iOS home-screen name and the native Linux window title are currently in Simplified Chinese.

## Privacy and reminders

New vaults use Argon2id and AES-256-GCM to encrypt the entire collection. There is no automatic sync, telemetry, advertising or remote configuration. Due dates appear in the unlocked app, **not** as notifications after you quit. Secret clipboard cleanup is best-effort; the app cannot clear another app's clipboard history or promise cleanup after exit.

## Build from source

Use Flutter 3.47.7 / Dart 3.13.5 and the toolchain for your target platform. This repository contains source and synthetic test fixtures, not personal vaults, signing keys or installers.

```sh
cd flutter_app
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run -d windows
```

If the first `flutter pub get` on Windows reports missing symlink support, enable Developer Mode. Alternatively, once `.flutter-plugins-dependencies` exists, run `python tools/win_plugin_links.py` in `flutter_app/`, then retry `flutter pub get`.

Windows x64 has a verified `1.6.2+11` build. The Android release configuration uses a debug signing key for sideload testing; physical-device checks and production signing are pending. No release build has been verified for iOS/iPadOS, macOS or Linux.

[Translation guide](docs/i18n.md) · [Flutter entry point](flutter_app/lib/main.dart) · [Third-party notices](THIRD_PARTY_LICENSES)
