# Local Account Manager

[English](README.en.md)　·　[简体中文](.github/README.md)　·　**日本語**　·　**[プロジェクト紹介 ↗](https://crazysop.github.io/projects/local-account-manager/?lang=ja)**

`ソースのみ` · Flutter · Argon2id · AES-256-GCM

**パスワード、ワンタイムコード、更新予定をクラウド登録なしで暗号化して保存します。**

ソースは 1.7.0+12 です。Windows の Chrome / Edge 連携は保管庫のロック時に切断されます。試用版 1.7.0-r1 の配布はありません。

[ブラウザー連携](docs/browser-connection.md)

## Windows でソースから起動する

Flutter 3.47.7、Dart 3.13.5、Windows のビルド環境を用意し、リポジトリのルートから実行します。

```sh
cd flutter_app
flutter pub get
flutter run -d windows
```

シンボリックリンクの設定で失敗する場合は、[英語版のビルド手順](README.en.md)も参照してください。Android の署名設定は試用向けです。iOS、macOS、Linux のリリースビルドは未確認です。

## 最初にすること

初回は簡体字中国語で表示されます。ロック画面の地球アイコンを押し、「日本語」を選択してください。アカウント登録は不要です。

## 保管と移行

新規の保管庫には Argon2id と AES-256-GCM を使用します。自動同期はありません。別の端末への移行には暗号化バックアップを使います。

Windows でブラウザーと連携する場合は、[接続手順](docs/browser-connection.md)をご覧ください。サイト側で新しいパスワードを確認してから保管庫を更新してください。
