# Local Account Manager

**English**　·　[简体中文](.github/README.md)　·　[日本語](README.ja.md)　·　**[Project overview ↗](https://crazysop.github.io/projects/local-account-manager/)**

`Source only` · Flutter · Argon2id · AES-256-GCM

**Keep passwords, one-time codes and renewals in an encrypted vault without a cloud account.**

Build 1.7.0+12 from source. The optional Windows companion disconnects when the vault locks. The 1.7.0-r1 trial ZIP is not a public release here.

[Browser integration](docs/browser-connection.md)

An offline Flutter vault for passwords, one-time codes, subscriptions, servers, cards and renewal reminders. No sign-up or cloud account is required. Unlock it with your master password; move data between devices with an encrypted backup.

## Switch to English

The first launch is in Simplified Chinese. **Open the globe menu on the lock screen and choose `English`.** The same menu is available in the main window. Your choice takes effect immediately and is remembered on this device. Choose **System default** to follow a supported device language. All translations ship with the app.

简体中文 · 繁體中文 · English · 日本語 · 한국어 · Français · Deutsch · Español

- The calendar, password-action tooltips and validation messages follow the app language. Enter `9.99` in English or `9,99` in German, French and Spanish. In decimal-comma locales, `12.000` is ambiguous and cannot be saved: enter `12000` for twelve thousand or `12,000` for twelve with three decimal places. Previously saved amounts are not changed.
- Changing language does not translate a saved username, password, note or service name, or rewrite an encrypted backup. Built-in choices can display translated labels without changing their stored values.
- The globe menu controls the **app**, not the operating system. Android launcher labels follow the device language. The iOS home-screen name and the native Linux window title are currently in Simplified Chinese.

## Privacy and reminders

On Windows, `1.7.0+12` adds an opt-in Chrome / Edge companion. Choose a login for the active HTTPS site, or explicitly create or update one. It disconnects when the vault locks. [Setup and supported forms](docs/browser-connection.md).

If you already have the separately distributed Windows trial, use revision `1.7.0-r1`, which includes the x64 VC++ runtime and extension `0.1.1`. Change and verify the password on the website before replacing the local copy. The extension does not retain the old password.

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

Previously built `1.6.2+11` packages do not include the password-change, amount, or legacy-date fixes in the current source. The Android release configuration uses a debug signing key for sideload testing; physical-device checks and production signing are pending. No release build has been verified for iOS/iPadOS, macOS or Linux.

[Translation guide](docs/i18n.md) · [Flutter entry point](flutter_app/lib/main.dart) · [Third-party notices](THIRD_PARTY_LICENSES)
