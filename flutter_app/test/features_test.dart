import 'dart:io';

import 'package:account_manager/core/vault_models.dart';
import 'package:account_manager/core/vault_store.dart';
import 'package:account_manager/main.dart';
import 'package:account_manager/state/vault_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryVaultStore extends VaultStore {
  MemoryVaultStore() : super(File('memory-vault.json'));

  Map<String, Object?>? envelope;

  @override
  bool get exists => envelope != null;

  @override
  Future<Map<String, Object?>?> readEnvelope() async => envelope;

  @override
  Future<void> writeEnvelope(Map<String, Object?> value, {bool rekey = false, void Function()? beforeCommit}) async {
    beforeCommit?.call();
    envelope = value;
  }
}

void main() {
  Future<VaultController> pumpApp(WidgetTester tester) async {
    final tempDir = Directory.systemTemp.createTempSync('lam-feature-test-');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });
    final store = MemoryVaultStore();
    final controller = VaultController(store);
    addTearDown(controller.dispose);
    await tester.runAsync(() => controller.createVault('feature-test-password'));
    await tester.pumpWidget(AccountManagerApp(controller: controller));
    await tester.pumpAndSettle();
    return controller;
  }

  /// 保存/加密是真实异步任务，先释放真实区域的队列，再驱动假时钟。
  Future<void> flushAsync(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    for (var index = 0; index < 10; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> addCredential(WidgetTester tester, String title, {String? password, String? totp}) async {
    await tester.tap(find.text('账号密码').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('新建账号'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), title);
    if (password != null) {
      await tester.enterText(fields.at(4), password);
    }
    if (totp != null) {
      await tester.tap(find.byKey(const ValueKey('tab-security')));
      await tester.pumpAndSettle();
      await tester.enterText(fields.first, totp);
    }
    await tester.tap(find.text('保存'));
    await flushAsync(tester);
  }

  testWidgets('favorite toggle persists and pinned entry shows star', (tester) async {
    final controller = await pumpApp(tester);
    await addCredential(tester, '收藏目标');

    expect(find.text('收藏目标'), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsOneWidget);
    await tester.tap(find.byIcon(Icons.star_border));
    await flushAsync(tester);

    final entry = controller.data.entries.firstWhere((item) => item.data['title'] == '收藏目标');
    expect(entry.data['favorite'], true);
    expect(find.byIcon(Icons.star), findsWidgets);

    await tester.tap(find.byTooltip('取消收藏'));
    await flushAsync(tester);
    final unfavorited = controller.data.entries.firstWhere((item) => item.data['title'] == '收藏目标');
    expect(unfavorited.data['favorite'], isNot(true));
  });

  testWidgets('global search finds entries across types', (tester) async {
    await pumpApp(tester);
    await addCredential(tester, '跨类型邮箱账号');

    await tester.tap(find.text('VPS 服务器').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('新建VPS'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '东京节点');
    await tester.tap(find.text('保存'));
    await flushAsync(tester);

    await tester.tap(find.text('搜索').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '东京');
    await tester.pumpAndSettle();

    expect(find.text('东京节点'), findsOneWidget);
    expect(find.textContaining('VPS 服务器（1）'), findsOneWidget);
    expect(find.text('跨类型邮箱账号'), findsNothing);

    await tester.enterText(find.byType(TextField).first, '邮箱');
    await tester.pumpAndSettle();
    expect(find.text('跨类型邮箱账号'), findsOneWidget);
  });

  testWidgets('credential detail shows live TOTP code for valid secret', (tester) async {
    await pumpApp(tester);
    await addCredential(tester, '动态码账号', totp: 'JBSWY3DPEHPK3PXP');

    await tester.tap(find.text('动态码账号'));
    // 详情页的验证码卡片有每秒刷新的周期定时器，不能用 pumpAndSettle。
    for (var index = 0; index < 8; index++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    expect(find.text('二次验证码'), findsOneWidget);
    final code = find.textContaining(RegExp(r'^\d{3} \d{3}$'));
    expect(code, findsNothing);
    await tester.tap(find.byTooltip('显示验证码'));
    await tester.pump();
    expect(code, findsOneWidget);
    expect(find.byTooltip('复制验证码'), findsOneWidget);

    await tester.tap(find.text('关闭'));
    for (var index = 0; index < 8; index++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.text('二次验证码'), findsNothing);
  });

  testWidgets('password generator dialog fills the editor field', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('账号密码').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('新建账号'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('生成随机密码'));
    await tester.pumpAndSettle();
    expect(find.text('生成随机密码'), findsOneWidget);
    expect(find.text('排除易混淆字符'), findsOneWidget);

    final preview = tester.widget<Text>(find.byKey(const ValueKey('password-preview'))).data!;
    expect(preview.length, 20);

    await tester.tap(find.text('使用此密码'));
    await tester.pumpAndSettle();

    final fields = tester.widgetList<TextFormField>(find.byType(TextFormField)).toList();
    expect(fields[4].controller!.text.length, 20);
    expect(fields[4].controller!.text, preview);
  });

  testWidgets('strength bar appears in vault setup and editor password fields', (tester) async {
    final store = MemoryVaultStore();
    final controller = VaultController(store);
    addTearDown(controller.dispose);
    await controller.initialize();
    await tester.pumpWidget(AccountManagerApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('创建本地保险库'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'kX9#mQ2vLp!zR4wT');
    await tester.pump();
    expect(find.text('很强'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'abc');
    await tester.pump();
    expect(find.text('很弱'), findsWidgets);
  });

  testWidgets('editor shows strength bar under password field', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('账号密码').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('新建账号'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(4), 'kX9#mQ2vLp!zR4wT8y');
    await tester.pump();
    expect(find.text('很强'), findsOneWidget);
  });

  testWidgets('favorite survives editing the entry', (tester) async {
    final controller = await pumpApp(tester);
    await addCredential(tester, '编辑保留收藏', password: 'some-password');

    await tester.tap(find.byIcon(Icons.star_border));
    await flushAsync(tester);

    // 通过菜单打开编辑器，修改标题后保存。
    await tester.tap(find.byTooltip('更多操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'edited-user');
    await tester.tap(find.text('保存'));
    await flushAsync(tester);

    final entry = controller.data.entries.firstWhere((item) => item.data['title'] == '编辑保留收藏');
    expect(entry.data['favorite'], true);
    expect(entry.data['username'], 'edited-user');
    expect(entry.data['password'], 'some-password');
  });

  testWidgets('phone settings: audit hides secrets, trash restores, lock removes tools', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final c = await pumpApp(tester);
    const secret = 'qwerty123';
    await tester.runAsync(() async {
      await c.saveEntry(VaultEntryType.credential, {'title': '示例邮箱', 'password': secret});
      final vps = await c.saveEntry(VaultEntryType.vpsServer, {'name': '示例主机', 'sshPassword': secret});
      await c.deleteEntry(vps.id);
    });
    await tester.pump();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('安全与备份'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('密码安全检查'));
    await tester.pumpAndSettle();
    expect(find.text('示例邮箱'), findsOneWidget);
    expect(find.text('示例主机'), findsNothing);
    expect(find.textContaining('1 个较弱，0 个重复'), findsOneWidget);
    expect(find.textContaining(secret), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('回收站'));
    await tester.pumpAndSettle();
    expect(find.text('示例主机'), findsOneWidget);
    expect(find.textContaining(secret), findsNothing);
    await tester.tap(find.text('恢复'));
    await flushAsync(tester);
    expect(find.text('回收站为空'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('密码安全检查'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 个较弱，2 个重复'), findsOneWidget);
    await c.lock();
    await tester.pumpAndSettle();
    expect(find.text('解锁保险库'), findsOneWidget);
    expect(find.text('示例邮箱', skipOffstage: false), findsNothing);
    expect(find.text('示例主机', skipOffstage: false), findsNothing);
  });

  testWidgets('an editor conflict keeps the draft open without changing the record', (tester) async {
    final c = await pumpApp(tester);
    await addCredential(tester, '原名称');
    final item = c.data.entries.single;
    await tester.tap(find.byTooltip('更多操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '未保存的名称');
    await tester.runAsync(() => c.toggleFavorite(item.id));
    await tester.pump();
    await tester.tap(find.text('保存'));
    await flushAsync(tester);
    expect(find.text('记录状态已改变，请重新打开'), findsOneWidget);
    expect(find.text('未保存的名称'), findsOneWidget);
    expect(c.data.entries.single.data['title'], '原名称');
    expect(c.data.entries.single.data['favorite'], true);
  });
}
