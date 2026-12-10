# 本地账号管理器

**简体中文** · [English](../README.en.md)

一个不用注册、可以断网使用的 Flutter 保险库。它把账号密码、动态验证码、订阅、VPS、银行卡和到期提醒放在本机，用主密码解锁；换设备时可以手动带走加密备份。

> **Looking for English?** On the lock screen, open the globe menu and choose **English**. No need to unlock the vault or restart the app.

## 切换语言

首次启动使用**简体中文**。在解锁页或主界面点地球图标，选一种语言，或选「跟随系统」。设置立即生效，下次打开仍然有效。所有翻译都随应用提供，无需下载语言包。

简体中文 · 繁體中文 · English · 日本語 · 한국어 · Français · Deutsch · Español

- 日期选择器、密码操作提示和校验消息随界面切换。金额不要加千位分隔符：英语可写 `9.99`，德、法、西语可写 `9,99`。**一万二千请写 `12000`**；德语或西班牙语界面输入 `12.000`，这个版本会把它存成 `12`。
- 切换语言不会翻译你保存的用户名、密码、备注或服务名，也不会改写现有备份。预设选项显示翻译后的标签，记录里的值和屏幕上的标签不是一回事。
- 地球菜单控制的是**应用内语言**，不是设备语言。Android 桌面图标名称跟随系统；iOS 桌面名称和 Linux 原生窗口标题目前仍为简体中文。

## 使用边界

新保险库使用 Argon2id 派生密钥，用 AES-256-GCM 加密全部记录。应用不做云同步，不含遥测、广告或远程配置。到期提醒显示在解锁后的应用内；关掉应用不会收到系统通知。复制秘密后应用会尝试清除剪贴板，但不能保证在后台或退出后按时清除，也不能清除其他应用的剪贴板历史。

## 从源码运行

使用 Flutter 3.47.7 / Dart 3.13.5 和目标平台的工具链。本仓库提供源码与合成测试数据，不包含用户保险库、签名密钥或安装包。

```sh
cd flutter_app
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run -d windows
```

Windows 上如果首次 `flutter pub get` 提示缺少符号链接权限，可以启用开发者模式；若已生成 `.flutter-plugins-dependencies`，也可以在 `flutter_app/` 运行 `python tools/win_plugin_links.py`，再运行 `flutter pub get`。

`1.6.2+11` 已在 Windows x64 构建；Android Release 构建目前使用调试证书，仅供侧载试用。Android 真机验收及正式签名待完成，iOS/iPadOS、macOS、Linux 尚未完成发布构建验证。

[翻译与校验指南](../docs/i18n.md) · [Flutter 入口](../flutter_app/lib/main.dart) · [第三方许可证](../THIRD_PARTY_LICENSES)
