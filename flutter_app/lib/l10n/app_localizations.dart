import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @browserLink.
  ///
  /// In zh, this message translates to:
  /// **'浏览器连接'**
  String get browserLink;

  /// No description provided for @browserHint.
  ///
  /// In zh, this message translates to:
  /// **'为本次解锁配对 Chrome 或 Edge。'**
  String get browserHint;

  /// No description provided for @browserHelp.
  ///
  /// In zh, this message translates to:
  /// **'开启连接后，将配对码粘贴到配套浏览器扩展。配对码可以访问对应网站的账号，请勿分享。锁定保险库或满 15 分钟即断开。'**
  String get browserHelp;

  /// No description provided for @pairCode.
  ///
  /// In zh, this message translates to:
  /// **'本次连接的配对码'**
  String get pairCode;

  /// No description provided for @copyPairCode.
  ///
  /// In zh, this message translates to:
  /// **'复制配对码'**
  String get copyPairCode;

  /// No description provided for @browserStart.
  ///
  /// In zh, this message translates to:
  /// **'开启连接'**
  String get browserStart;

  /// No description provided for @browserStop.
  ///
  /// In zh, this message translates to:
  /// **'断开连接'**
  String get browserStop;

  /// No description provided for @useNewMaster.
  ///
  /// In zh, this message translates to:
  /// **'主密码已修改。请用新密码解锁。'**
  String get useNewMaster;

  /// No description provided for @useOriginalMaster.
  ///
  /// In zh, this message translates to:
  /// **'修改未完成。请用原主密码解锁。'**
  String get useOriginalMaster;

  /// No description provided for @recoverLocalCopy.
  ///
  /// In zh, this message translates to:
  /// **'用当前输入的密码恢复本地副本'**
  String get recoverLocalCopy;

  /// No description provided for @recoverLocalWarning.
  ///
  /// In zh, this message translates to:
  /// **'副本可能缺少最近的更改。验证成功后将恢复副本，并另外保留恢复前的加密主文件。'**
  String get recoverLocalWarning;

  /// No description provided for @amountFormat.
  ///
  /// In zh, this message translates to:
  /// **'请输入不带千位分隔符的金额，例如 9.99。'**
  String get amountFormat;

  /// No description provided for @clearDate.
  ///
  /// In zh, this message translates to:
  /// **'清除日期'**
  String get clearDate;

  /// No description provided for @appName.
  ///
  /// In zh, this message translates to:
  /// **'本地账号管理器'**
  String get appName;

  /// No description provided for @vaultTag.
  ///
  /// In zh, this message translates to:
  /// **'离线加密保险库'**
  String get vaultTag;

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'界面语言'**
  String get language;

  /// No description provided for @system.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get system;

  /// No description provided for @overview.
  ///
  /// In zh, this message translates to:
  /// **'总览'**
  String get overview;

  /// No description provided for @search.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get search;

  /// No description provided for @security.
  ///
  /// In zh, this message translates to:
  /// **'安全与备份'**
  String get security;

  /// No description provided for @accounts.
  ///
  /// In zh, this message translates to:
  /// **'账号密码'**
  String get accounts;

  /// No description provided for @account.
  ///
  /// In zh, this message translates to:
  /// **'账号'**
  String get account;

  /// No description provided for @cards.
  ///
  /// In zh, this message translates to:
  /// **'银行卡'**
  String get cards;

  /// No description provided for @card.
  ///
  /// In zh, this message translates to:
  /// **'银行卡'**
  String get card;

  /// No description provided for @subscriptions.
  ///
  /// In zh, this message translates to:
  /// **'AI 订阅'**
  String get subscriptions;

  /// No description provided for @subscription.
  ///
  /// In zh, this message translates to:
  /// **'订阅'**
  String get subscription;

  /// No description provided for @servers.
  ///
  /// In zh, this message translates to:
  /// **'VPS 服务器'**
  String get servers;

  /// No description provided for @server.
  ///
  /// In zh, this message translates to:
  /// **'VPS'**
  String get server;

  /// No description provided for @reminders.
  ///
  /// In zh, this message translates to:
  /// **'提醒与定期事项'**
  String get reminders;

  /// No description provided for @reminder.
  ///
  /// In zh, this message translates to:
  /// **'提醒'**
  String get reminder;

  /// No description provided for @createKind.
  ///
  /// In zh, this message translates to:
  /// **'新建{kind}'**
  String createKind(String kind);

  /// No description provided for @editKind.
  ///
  /// In zh, this message translates to:
  /// **'编辑{kind}'**
  String editKind(String kind);

  /// No description provided for @deleteKind.
  ///
  /// In zh, this message translates to:
  /// **'删除{kind}'**
  String deleteKind(String kind);

  /// No description provided for @emptyKind.
  ///
  /// In zh, this message translates to:
  /// **'还没有{kind}'**
  String emptyKind(String kind);

  /// No description provided for @noKind.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的{kind}'**
  String noKind(String kind);

  /// No description provided for @addHint.
  ///
  /// In zh, this message translates to:
  /// **'使用右下角按钮新建记录。'**
  String get addHint;

  /// No description provided for @findKind.
  ///
  /// In zh, this message translates to:
  /// **'搜索{kind}'**
  String findKind(String kind);

  /// No description provided for @groupCount.
  ///
  /// In zh, this message translates to:
  /// **'{kind}（{n}）'**
  String groupCount(String kind, int n);

  /// No description provided for @created.
  ///
  /// In zh, this message translates to:
  /// **'已创建{kind}'**
  String created(String kind);

  /// No description provided for @saved.
  ///
  /// In zh, this message translates to:
  /// **'已保存{kind}'**
  String saved(String kind);

  /// No description provided for @synced.
  ///
  /// In zh, this message translates to:
  /// **'{result}，已同步应用内续费提醒'**
  String synced(String result);

  /// No description provided for @moveTrash.
  ///
  /// In zh, this message translates to:
  /// **'将“{name}”移入回收站？可以在「安全与备份」中恢复。'**
  String moveTrash(String name);

  /// No description provided for @trashMoved.
  ///
  /// In zh, this message translates to:
  /// **'已移入回收站'**
  String get trashMoved;

  /// No description provided for @favorite.
  ///
  /// In zh, this message translates to:
  /// **'收藏'**
  String get favorite;

  /// No description provided for @unfavorite.
  ///
  /// In zh, this message translates to:
  /// **'取消收藏'**
  String get unfavorite;

  /// No description provided for @complete.
  ///
  /// In zh, this message translates to:
  /// **'完成并顺延'**
  String get complete;

  /// No description provided for @more.
  ///
  /// In zh, this message translates to:
  /// **'更多操作'**
  String get more;

  /// No description provided for @details.
  ///
  /// In zh, this message translates to:
  /// **'查看详情'**
  String get details;

  /// No description provided for @edit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In zh, this message translates to:
  /// **'保存中'**
  String get saving;

  /// No description provided for @ok.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get ok;

  /// No description provided for @reminderUpdated.
  ///
  /// In zh, this message translates to:
  /// **'提醒已更新'**
  String get reminderUpdated;

  /// No description provided for @overdue.
  ///
  /// In zh, this message translates to:
  /// **'逾期'**
  String get overdue;

  /// No description provided for @dueToday.
  ///
  /// In zh, this message translates to:
  /// **'今天到期'**
  String get dueToday;

  /// No description provided for @weekAhead.
  ///
  /// In zh, this message translates to:
  /// **'未来 7 天'**
  String get weekAhead;

  /// No description provided for @renewMonth.
  ///
  /// In zh, this message translates to:
  /// **'30 天内续费'**
  String get renewMonth;

  /// No description provided for @recordCounts.
  ///
  /// In zh, this message translates to:
  /// **'记录数量'**
  String get recordCounts;

  /// No description provided for @upcoming.
  ///
  /// In zh, this message translates to:
  /// **'即将到期'**
  String get upcoming;

  /// No description provided for @noOpen.
  ///
  /// In zh, this message translates to:
  /// **'暂无待处理提醒'**
  String get noOpen;

  /// No description provided for @daysLate.
  ///
  /// In zh, this message translates to:
  /// **'{date} · 已逾期 {n} 天'**
  String daysLate(String date, int n);

  /// No description provided for @todayDate.
  ///
  /// In zh, this message translates to:
  /// **'{date} · 今天到期'**
  String todayDate(String date);

  /// No description provided for @daysUntil.
  ///
  /// In zh, this message translates to:
  /// **'{date} · {n} 天后'**
  String daysUntil(String date, int n);

  /// No description provided for @anySearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索所有类型：账号、银行卡、订阅、VPS、提醒'**
  String get anySearch;

  /// No description provided for @searchHint.
  ///
  /// In zh, this message translates to:
  /// **'输入关键字，跨所有类型搜索非秘密字段'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的记录'**
  String get noResults;

  /// No description provided for @clearSearch.
  ///
  /// In zh, this message translates to:
  /// **'清除搜索'**
  String get clearSearch;

  /// No description provided for @setup.
  ///
  /// In zh, this message translates to:
  /// **'创建本地保险库'**
  String get setup;

  /// No description provided for @unlockTitle.
  ///
  /// In zh, this message translates to:
  /// **'解锁保险库'**
  String get unlockTitle;

  /// No description provided for @localOnly.
  ///
  /// In zh, this message translates to:
  /// **'数据只保存在这台设备上，并使用主密码加密。'**
  String get localOnly;

  /// No description provided for @master.
  ///
  /// In zh, this message translates to:
  /// **'主密码'**
  String get master;

  /// No description provided for @passHint.
  ///
  /// In zh, this message translates to:
  /// **'至少 8 个可打印 ASCII 字符，建议 12 位以上'**
  String get passHint;

  /// No description provided for @pasteOriginal.
  ///
  /// In zh, this message translates to:
  /// **'可粘贴原主密码'**
  String get pasteOriginal;

  /// No description provided for @confirmMaster.
  ///
  /// In zh, this message translates to:
  /// **'确认主密码'**
  String get confirmMaster;

  /// No description provided for @working.
  ///
  /// In zh, this message translates to:
  /// **'正在处理'**
  String get working;

  /// No description provided for @createEnter.
  ///
  /// In zh, this message translates to:
  /// **'创建并进入'**
  String get createEnter;

  /// No description provided for @unlock.
  ///
  /// In zh, this message translates to:
  /// **'解锁'**
  String get unlock;

  /// No description provided for @restoreBackup.
  ///
  /// In zh, this message translates to:
  /// **'从加密备份恢复'**
  String get restoreBackup;

  /// No description provided for @lostWarning.
  ///
  /// In zh, this message translates to:
  /// **'忘记主密码无法找回数据。请使用长密码，并定期导出加密备份。'**
  String get lostWarning;

  /// No description provided for @backupPassDialog.
  ///
  /// In zh, this message translates to:
  /// **'输入备份密码'**
  String get backupPassDialog;

  /// No description provided for @backupPass.
  ///
  /// In zh, this message translates to:
  /// **'备份加密密码'**
  String get backupPass;

  /// No description provided for @chooseBackup.
  ///
  /// In zh, this message translates to:
  /// **'选择加密备份'**
  String get chooseBackup;

  /// No description provided for @restore.
  ///
  /// In zh, this message translates to:
  /// **'恢复'**
  String get restore;

  /// No description provided for @lock.
  ///
  /// In zh, this message translates to:
  /// **'立即锁定'**
  String get lock;

  /// No description provided for @tools.
  ///
  /// In zh, this message translates to:
  /// **'安全工具'**
  String get tools;

  /// No description provided for @audit.
  ///
  /// In zh, this message translates to:
  /// **'密码安全检查'**
  String get audit;

  /// No description provided for @auditHint.
  ///
  /// In zh, this message translates to:
  /// **'在本机查找较弱或重复使用的密码'**
  String get auditHint;

  /// No description provided for @trash.
  ///
  /// In zh, this message translates to:
  /// **'回收站'**
  String get trash;

  /// No description provided for @trashHint.
  ///
  /// In zh, this message translates to:
  /// **'找回误删的记录'**
  String get trashHint;

  /// No description provided for @changeMaster.
  ///
  /// In zh, this message translates to:
  /// **'修改主密码'**
  String get changeMaster;

  /// No description provided for @changeHint.
  ///
  /// In zh, this message translates to:
  /// **'更换解锁密码；忘记主密码无法找回'**
  String get changeHint;

  /// No description provided for @encryptedBackup.
  ///
  /// In zh, this message translates to:
  /// **'加密备份'**
  String get encryptedBackup;

  /// No description provided for @exportBackup.
  ///
  /// In zh, this message translates to:
  /// **'导出加密备份'**
  String get exportBackup;

  /// No description provided for @exportHint.
  ///
  /// In zh, this message translates to:
  /// **'将密文副本保存到你选择的位置'**
  String get exportHint;

  /// No description provided for @importBackup.
  ///
  /// In zh, this message translates to:
  /// **'导入备份'**
  String get importBackup;

  /// No description provided for @importHint.
  ///
  /// In zh, this message translates to:
  /// **'用备份密码打开，再选择合并或替换'**
  String get importHint;

  /// No description provided for @storage.
  ///
  /// In zh, this message translates to:
  /// **'存储位置'**
  String get storage;

  /// No description provided for @fileOnDevice.
  ///
  /// In zh, this message translates to:
  /// **'此设备上的加密文件'**
  String get fileOnDevice;

  /// No description provided for @licenses.
  ///
  /// In zh, this message translates to:
  /// **'查看第三方许可'**
  String get licenses;

  /// No description provided for @licenseHint.
  ///
  /// In zh, this message translates to:
  /// **'字体、框架和依赖的授权声明'**
  String get licenseHint;

  /// No description provided for @session.
  ///
  /// In zh, this message translates to:
  /// **'保险库会话'**
  String get session;

  /// No description provided for @unlocked.
  ///
  /// In zh, this message translates to:
  /// **'已解锁'**
  String get unlocked;

  /// No description provided for @minutes.
  ///
  /// In zh, this message translates to:
  /// **' 分钟'**
  String get minutes;

  /// No description provided for @idleLock.
  ///
  /// In zh, this message translates to:
  /// **'无操作后自动锁定'**
  String get idleLock;

  /// No description provided for @exportCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消导出'**
  String get exportCancelled;

  /// No description provided for @exported.
  ///
  /// In zh, this message translates to:
  /// **'加密备份已导出'**
  String get exported;

  /// No description provided for @imported.
  ///
  /// In zh, this message translates to:
  /// **'备份导入完成'**
  String get imported;

  /// No description provided for @passwordChanged.
  ///
  /// In zh, this message translates to:
  /// **'主密码已修改'**
  String get passwordChanged;

  /// No description provided for @importTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入加密备份'**
  String get importTitle;

  /// No description provided for @merge.
  ///
  /// In zh, this message translates to:
  /// **'合并'**
  String get merge;

  /// No description provided for @mergeHint.
  ///
  /// In zh, this message translates to:
  /// **'按修订号保留较新记录'**
  String get mergeHint;

  /// No description provided for @replace.
  ///
  /// In zh, this message translates to:
  /// **'替换'**
  String get replace;

  /// No description provided for @replaceHint.
  ///
  /// In zh, this message translates to:
  /// **'用备份内容覆盖当前记录'**
  String get replaceHint;

  /// No description provided for @importAction.
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get importAction;

  /// No description provided for @currentMaster.
  ///
  /// In zh, this message translates to:
  /// **'当前主密码'**
  String get currentMaster;

  /// No description provided for @newMaster.
  ///
  /// In zh, this message translates to:
  /// **'新主密码'**
  String get newMaster;

  /// No description provided for @confirmNew.
  ///
  /// In zh, this message translates to:
  /// **'确认新主密码'**
  String get confirmNew;

  /// No description provided for @change.
  ///
  /// In zh, this message translates to:
  /// **'修改'**
  String get change;

  /// No description provided for @newShort.
  ///
  /// In zh, this message translates to:
  /// **'新主密码至少需要 8 个字符'**
  String get newShort;

  /// No description provided for @newMismatch.
  ///
  /// In zh, this message translates to:
  /// **'两次输入的新密码不一致'**
  String get newMismatch;

  /// No description provided for @mismatch.
  ///
  /// In zh, this message translates to:
  /// **'两次输入的主密码不一致'**
  String get mismatch;

  /// No description provided for @noPasswords.
  ///
  /// In zh, this message translates to:
  /// **'暂无可检查的密码'**
  String get noPasswords;

  /// No description provided for @auditCounts.
  ///
  /// In zh, this message translates to:
  /// **'检查了 {total} 个密码字段：{weak} 个较弱，{reused} 个重复'**
  String auditCounts(int total, int weak, int reused);

  /// No description provided for @auditScope.
  ///
  /// In zh, this message translates to:
  /// **'仅在本机检查账号密码、SSH 密码和私钥口令，不查询泄露数据库。'**
  String get auditScope;

  /// No description provided for @auditAdvice.
  ///
  /// In zh, this message translates to:
  /// **'先在对应服务修改密码，再更新这里的记录。'**
  String get auditAdvice;

  /// No description provided for @weak.
  ///
  /// In zh, this message translates to:
  /// **'较弱'**
  String get weak;

  /// No description provided for @reused.
  ///
  /// In zh, this message translates to:
  /// **'重复使用'**
  String get reused;

  /// No description provided for @editRecord.
  ///
  /// In zh, this message translates to:
  /// **'编辑记录'**
  String get editRecord;

  /// No description provided for @trashEmpty.
  ///
  /// In zh, this message translates to:
  /// **'回收站为空'**
  String get trashEmpty;

  /// No description provided for @deletedCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 条已删除记录'**
  String deletedCount(int n);

  /// No description provided for @trashDetail.
  ///
  /// In zh, this message translates to:
  /// **'记录仍保存在加密保险库和备份中。恢复只影响所选记录，不会恢复已解除的提醒关联。'**
  String get trashDetail;

  /// No description provided for @deletedOn.
  ///
  /// In zh, this message translates to:
  /// **'{kind} · {date} 删除'**
  String deletedOn(String kind, String date);

  /// No description provided for @unknownDate.
  ///
  /// In zh, this message translates to:
  /// **'日期未知'**
  String get unknownDate;

  /// No description provided for @restored.
  ///
  /// In zh, this message translates to:
  /// **'已恢复到原分类'**
  String get restored;

  /// No description provided for @name.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get name;

  /// No description provided for @bank.
  ///
  /// In zh, this message translates to:
  /// **'银行'**
  String get bank;

  /// No description provided for @type.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get type;

  /// No description provided for @lastFour.
  ///
  /// In zh, this message translates to:
  /// **'后四位'**
  String get lastFour;

  /// No description provided for @cardNumber.
  ///
  /// In zh, this message translates to:
  /// **'完整卡号'**
  String get cardNumber;

  /// No description provided for @expiry.
  ///
  /// In zh, this message translates to:
  /// **'有效期'**
  String get expiry;

  /// No description provided for @billingAddress.
  ///
  /// In zh, this message translates to:
  /// **'账单地址'**
  String get billingAddress;

  /// No description provided for @notes.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get notes;

  /// No description provided for @user.
  ///
  /// In zh, this message translates to:
  /// **'用户名'**
  String get user;

  /// No description provided for @url.
  ///
  /// In zh, this message translates to:
  /// **'网址'**
  String get url;

  /// No description provided for @category.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get category;

  /// No description provided for @password.
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get password;

  /// No description provided for @totpSecret.
  ///
  /// In zh, this message translates to:
  /// **'二次验证密钥'**
  String get totpSecret;

  /// No description provided for @service.
  ///
  /// In zh, this message translates to:
  /// **'服务名称'**
  String get service;

  /// No description provided for @plan.
  ///
  /// In zh, this message translates to:
  /// **'套餐'**
  String get plan;

  /// No description provided for @cost.
  ///
  /// In zh, this message translates to:
  /// **'费用'**
  String get cost;

  /// No description provided for @currency.
  ///
  /// In zh, this message translates to:
  /// **'币种'**
  String get currency;

  /// No description provided for @billingCycle.
  ///
  /// In zh, this message translates to:
  /// **'计费周期'**
  String get billingCycle;

  /// No description provided for @renewalDate.
  ///
  /// In zh, this message translates to:
  /// **'续费日期'**
  String get renewalDate;

  /// No description provided for @payment.
  ///
  /// In zh, this message translates to:
  /// **'支付方式'**
  String get payment;

  /// No description provided for @hintAccount.
  ///
  /// In zh, this message translates to:
  /// **'账号提示'**
  String get hintAccount;

  /// No description provided for @status.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get status;

  /// No description provided for @syncRenewal.
  ///
  /// In zh, this message translates to:
  /// **'本次保存时创建或更新续费提醒'**
  String get syncRenewal;

  /// No description provided for @provider.
  ///
  /// In zh, this message translates to:
  /// **'服务商'**
  String get provider;

  /// No description provided for @region.
  ///
  /// In zh, this message translates to:
  /// **'地区'**
  String get region;

  /// No description provided for @ip.
  ///
  /// In zh, this message translates to:
  /// **'IP 地址'**
  String get ip;

  /// No description provided for @port.
  ///
  /// In zh, this message translates to:
  /// **'SSH 端口'**
  String get port;

  /// No description provided for @sshPassword.
  ///
  /// In zh, this message translates to:
  /// **'SSH 密码'**
  String get sshPassword;

  /// No description provided for @privateKey.
  ///
  /// In zh, this message translates to:
  /// **'SSH 私钥'**
  String get privateKey;

  /// No description provided for @passphrase.
  ///
  /// In zh, this message translates to:
  /// **'私钥口令'**
  String get passphrase;

  /// No description provided for @title.
  ///
  /// In zh, this message translates to:
  /// **'标题'**
  String get title;

  /// No description provided for @description.
  ///
  /// In zh, this message translates to:
  /// **'说明'**
  String get description;

  /// No description provided for @dueDate.
  ///
  /// In zh, this message translates to:
  /// **'到期日期'**
  String get dueDate;

  /// No description provided for @repeat.
  ///
  /// In zh, this message translates to:
  /// **'循环'**
  String get repeat;

  /// No description provided for @interval.
  ///
  /// In zh, this message translates to:
  /// **'循环间隔'**
  String get interval;

  /// No description provided for @linked.
  ///
  /// In zh, this message translates to:
  /// **'关联记录'**
  String get linked;

  /// No description provided for @unnamed.
  ///
  /// In zh, this message translates to:
  /// **'未命名'**
  String get unnamed;

  /// No description provided for @debit.
  ///
  /// In zh, this message translates to:
  /// **'借记卡'**
  String get debit;

  /// No description provided for @credit.
  ///
  /// In zh, this message translates to:
  /// **'信用卡'**
  String get credit;

  /// No description provided for @prepaid.
  ///
  /// In zh, this message translates to:
  /// **'预付卡'**
  String get prepaid;

  /// No description provided for @other.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get other;

  /// No description provided for @bankTransfer.
  ///
  /// In zh, this message translates to:
  /// **'银行转账'**
  String get bankTransfer;

  /// No description provided for @balance.
  ///
  /// In zh, this message translates to:
  /// **'账户余额'**
  String get balance;

  /// No description provided for @giftCard.
  ///
  /// In zh, this message translates to:
  /// **'礼品卡'**
  String get giftCard;

  /// No description provided for @alipay.
  ///
  /// In zh, this message translates to:
  /// **'支付宝'**
  String get alipay;

  /// No description provided for @weChatPay.
  ///
  /// In zh, this message translates to:
  /// **'微信支付'**
  String get weChatPay;

  /// No description provided for @free.
  ///
  /// In zh, this message translates to:
  /// **'免费版'**
  String get free;

  /// No description provided for @personal.
  ///
  /// In zh, this message translates to:
  /// **'个人版'**
  String get personal;

  /// No description provided for @pro.
  ///
  /// In zh, this message translates to:
  /// **'专业版'**
  String get pro;

  /// No description provided for @team.
  ///
  /// In zh, this message translates to:
  /// **'团队版'**
  String get team;

  /// No description provided for @enterprise.
  ///
  /// In zh, this message translates to:
  /// **'企业版'**
  String get enterprise;

  /// No description provided for @metered.
  ///
  /// In zh, this message translates to:
  /// **'按量计费'**
  String get metered;

  /// No description provided for @active.
  ///
  /// In zh, this message translates to:
  /// **'使用中'**
  String get active;

  /// No description provided for @paused.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get paused;

  /// No description provided for @cancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消'**
  String get cancelled;

  /// No description provided for @running.
  ///
  /// In zh, this message translates to:
  /// **'运行中'**
  String get running;

  /// No description provided for @stopped.
  ///
  /// In zh, this message translates to:
  /// **'已停止'**
  String get stopped;

  /// No description provided for @retired.
  ///
  /// In zh, this message translates to:
  /// **'已下线'**
  String get retired;

  /// No description provided for @openStatus.
  ///
  /// In zh, this message translates to:
  /// **'待处理'**
  String get openStatus;

  /// No description provided for @done.
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get done;

  /// No description provided for @oneOff.
  ///
  /// In zh, this message translates to:
  /// **'不循环'**
  String get oneOff;

  /// No description provided for @noRepeat.
  ///
  /// In zh, this message translates to:
  /// **'不重复'**
  String get noRepeat;

  /// No description provided for @daily.
  ///
  /// In zh, this message translates to:
  /// **'每天'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In zh, this message translates to:
  /// **'每周'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In zh, this message translates to:
  /// **'每月'**
  String get monthly;

  /// No description provided for @quarterly.
  ///
  /// In zh, this message translates to:
  /// **'每季度'**
  String get quarterly;

  /// No description provided for @halfYear.
  ///
  /// In zh, this message translates to:
  /// **'每半年'**
  String get halfYear;

  /// No description provided for @yearly.
  ///
  /// In zh, this message translates to:
  /// **'每年'**
  String get yearly;

  /// No description provided for @customDays.
  ///
  /// In zh, this message translates to:
  /// **'自定义天数'**
  String get customDays;

  /// No description provided for @everyDays.
  ///
  /// In zh, this message translates to:
  /// **'每 {n} 天'**
  String everyDays(int n);

  /// No description provided for @everyWeeks.
  ///
  /// In zh, this message translates to:
  /// **'每 {n} 周'**
  String everyWeeks(int n);

  /// No description provided for @everyMonths.
  ///
  /// In zh, this message translates to:
  /// **'每 {n} 个月'**
  String everyMonths(int n);

  /// No description provided for @everyYears.
  ///
  /// In zh, this message translates to:
  /// **'每 {n} 年'**
  String everyYears(int n);

  /// No description provided for @exampleCard.
  ///
  /// In zh, this message translates to:
  /// **'例如：工资卡'**
  String get exampleCard;

  /// No description provided for @exampleCategory.
  ///
  /// In zh, this message translates to:
  /// **'例如：工作、AI、邮箱'**
  String get exampleCategory;

  /// No description provided for @exampleInterval.
  ///
  /// In zh, this message translates to:
  /// **'例如每 2 周填 2'**
  String get exampleInterval;

  /// No description provided for @otherManual.
  ///
  /// In zh, this message translates to:
  /// **'其他（手动输入）'**
  String get otherManual;

  /// No description provided for @chooseOrType.
  ///
  /// In zh, this message translates to:
  /// **'选择或直接输入'**
  String get chooseOrType;

  /// No description provided for @chooseField.
  ///
  /// In zh, this message translates to:
  /// **'选择{field}'**
  String chooseField(String field);

  /// No description provided for @keepReminder.
  ///
  /// In zh, this message translates to:
  /// **'不勾选将保留已有提醒。'**
  String get keepReminder;

  /// No description provided for @pickRenewalFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先选择续费日期。'**
  String get pickRenewalFirst;

  /// No description provided for @inAppOnly.
  ///
  /// In zh, this message translates to:
  /// **'仅在 App 内显示，关闭后不会弹出系统通知。'**
  String get inAppOnly;

  /// No description provided for @unknownRule.
  ///
  /// In zh, this message translates to:
  /// **'已保留原规则；请选择支持的循环后再顺延。'**
  String get unknownRule;

  /// No description provided for @originalValue.
  ///
  /// In zh, this message translates to:
  /// **'原值：{value}'**
  String originalValue(String value);

  /// No description provided for @dateHint.
  ///
  /// In zh, this message translates to:
  /// **'仅在 App 内提醒，退出后不通知。'**
  String get dateHint;

  /// No description provided for @chooseDate.
  ///
  /// In zh, this message translates to:
  /// **'选择日期'**
  String get chooseDate;

  /// No description provided for @billingHint.
  ///
  /// In zh, this message translates to:
  /// **'非预设计费周期仅按续费日提醒一次。'**
  String get billingHint;

  /// No description provided for @statusHint.
  ///
  /// In zh, this message translates to:
  /// **'仅「待处理」计入总览的到期提醒。'**
  String get statusHint;

  /// No description provided for @noLink.
  ///
  /// In zh, this message translates to:
  /// **'不关联记录'**
  String get noLink;

  /// No description provided for @keepLink.
  ///
  /// In zh, this message translates to:
  /// **'保留原关联（记录不可用）'**
  String get keepLink;

  /// No description provided for @linkHint.
  ///
  /// In zh, this message translates to:
  /// **'其他事项可不关联，在「说明」中填写。'**
  String get linkHint;

  /// No description provided for @requiredField.
  ///
  /// In zh, this message translates to:
  /// **'必填'**
  String get requiredField;

  /// No description provided for @needDate.
  ///
  /// In zh, this message translates to:
  /// **'请先选择续费日期'**
  String get needDate;

  /// No description provided for @invalidTotp.
  ///
  /// In zh, this message translates to:
  /// **'请输入 Base32 密钥或有效的 otpauth://totp 链接'**
  String get invalidTotp;

  /// No description provided for @needNumber.
  ///
  /// In zh, this message translates to:
  /// **'请输入数字'**
  String get needNumber;

  /// No description provided for @positiveInterval.
  ///
  /// In zh, this message translates to:
  /// **'循环间隔必须是正整数'**
  String get positiveInterval;

  /// No description provided for @invalidDate.
  ///
  /// In zh, this message translates to:
  /// **'日期格式无效'**
  String get invalidDate;

  /// No description provided for @noDetail.
  ///
  /// In zh, this message translates to:
  /// **'没有可显示的详情'**
  String get noDetail;

  /// No description provided for @lastCompleted.
  ///
  /// In zh, this message translates to:
  /// **'上次完成'**
  String get lastCompleted;

  /// No description provided for @createdAt.
  ///
  /// In zh, this message translates to:
  /// **'创建时间'**
  String get createdAt;

  /// No description provided for @updatedAt.
  ///
  /// In zh, this message translates to:
  /// **'更新时间'**
  String get updatedAt;

  /// No description provided for @show.
  ///
  /// In zh, this message translates to:
  /// **'显示'**
  String get show;

  /// No description provided for @hide.
  ///
  /// In zh, this message translates to:
  /// **'隐藏'**
  String get hide;

  /// No description provided for @showPassword.
  ///
  /// In zh, this message translates to:
  /// **'显示密码'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In zh, this message translates to:
  /// **'隐藏密码'**
  String get hidePassword;

  /// No description provided for @copy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get copied;

  /// No description provided for @copiedSecret.
  ///
  /// In zh, this message translates to:
  /// **'已复制，90 秒后尝试清除'**
  String get copiedSecret;

  /// No description provided for @copyFailed.
  ///
  /// In zh, this message translates to:
  /// **'复制失败，请重试'**
  String get copyFailed;

  /// No description provided for @generator.
  ///
  /// In zh, this message translates to:
  /// **'生成随机密码'**
  String get generator;

  /// No description provided for @generated.
  ///
  /// In zh, this message translates to:
  /// **'生成的密码'**
  String get generated;

  /// No description provided for @regenerate.
  ///
  /// In zh, this message translates to:
  /// **'重新生成'**
  String get regenerate;

  /// No description provided for @length.
  ///
  /// In zh, this message translates to:
  /// **'长度 {n}'**
  String length(int n);

  /// No description provided for @digits.
  ///
  /// In zh, this message translates to:
  /// **'包含数字'**
  String get digits;

  /// No description provided for @symbols.
  ///
  /// In zh, this message translates to:
  /// **'包含符号'**
  String get symbols;

  /// No description provided for @excludeSimilar.
  ///
  /// In zh, this message translates to:
  /// **'排除易混淆字符'**
  String get excludeSimilar;

  /// No description provided for @similarHint.
  ///
  /// In zh, this message translates to:
  /// **'不用 I、l、1、L、o、0、O'**
  String get similarHint;

  /// No description provided for @usePassword.
  ///
  /// In zh, this message translates to:
  /// **'使用此密码'**
  String get usePassword;

  /// No description provided for @veryWeak.
  ///
  /// In zh, this message translates to:
  /// **'很弱'**
  String get veryWeak;

  /// No description provided for @weakGrade.
  ///
  /// In zh, this message translates to:
  /// **'弱'**
  String get weakGrade;

  /// No description provided for @medium.
  ///
  /// In zh, this message translates to:
  /// **'中等'**
  String get medium;

  /// No description provided for @strong.
  ///
  /// In zh, this message translates to:
  /// **'强'**
  String get strong;

  /// No description provided for @veryStrong.
  ///
  /// In zh, this message translates to:
  /// **'很强'**
  String get veryStrong;

  /// No description provided for @totpInvalid.
  ///
  /// In zh, this message translates to:
  /// **'无法生成验证码，请检查密钥或 otpauth 链接。原始内容仍保留。'**
  String get totpInvalid;

  /// No description provided for @totp.
  ///
  /// In zh, this message translates to:
  /// **'二次验证码'**
  String get totp;

  /// No description provided for @showCode.
  ///
  /// In zh, this message translates to:
  /// **'显示验证码'**
  String get showCode;

  /// No description provided for @hideCode.
  ///
  /// In zh, this message translates to:
  /// **'隐藏验证码'**
  String get hideCode;

  /// No description provided for @copyCode.
  ///
  /// In zh, this message translates to:
  /// **'复制验证码'**
  String get copyCode;

  /// No description provided for @basics.
  ///
  /// In zh, this message translates to:
  /// **'基本信息'**
  String get basics;

  /// No description provided for @secrets.
  ///
  /// In zh, this message translates to:
  /// **'安全凭据'**
  String get secrets;

  /// No description provided for @billing.
  ///
  /// In zh, this message translates to:
  /// **'账单'**
  String get billing;

  /// No description provided for @schedule.
  ///
  /// In zh, this message translates to:
  /// **'日程'**
  String get schedule;

  /// No description provided for @extras.
  ///
  /// In zh, this message translates to:
  /// **'补充'**
  String get extras;

  /// No description provided for @renewTitle.
  ///
  /// In zh, this message translates to:
  /// **'{name} 续费'**
  String renewTitle(String name);

  /// No description provided for @autoRenew.
  ///
  /// In zh, this message translates to:
  /// **'自动创建的续费提醒'**
  String get autoRenew;

  /// No description provided for @noSession.
  ///
  /// In zh, this message translates to:
  /// **'保险库尚未解锁'**
  String get noSession;

  /// No description provided for @alreadyExists.
  ///
  /// In zh, this message translates to:
  /// **'已存在保险库，请先解锁'**
  String get alreadyExists;

  /// No description provided for @conflict.
  ///
  /// In zh, this message translates to:
  /// **'记录状态已改变，请重新打开'**
  String get conflict;

  /// No description provided for @reminderChanged.
  ///
  /// In zh, this message translates to:
  /// **'提醒已更新，请查看当前到期日'**
  String get reminderChanged;

  /// No description provided for @lockedAgain.
  ///
  /// In zh, this message translates to:
  /// **'保险库已锁定，请重新解锁'**
  String get lockedAgain;

  /// No description provided for @shortPassword.
  ///
  /// In zh, this message translates to:
  /// **'主密码至少需要 8 个字符'**
  String get shortPassword;

  /// No description provided for @asciiPassword.
  ///
  /// In zh, this message translates to:
  /// **'新主密码只支持可打印的英文、数字、空格和符号'**
  String get asciiPassword;

  /// No description provided for @renewalFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先选择续费日期，再同步续费提醒'**
  String get renewalFirst;

  /// No description provided for @unsupportedRule.
  ///
  /// In zh, this message translates to:
  /// **'暂不支持这条提醒的循环规则，请先编辑循环再完成'**
  String get unsupportedRule;

  /// No description provided for @badPassword.
  ///
  /// In zh, this message translates to:
  /// **'主密码错误或备份文件已损坏'**
  String get badPassword;

  /// No description provided for @badFile.
  ///
  /// In zh, this message translates to:
  /// **'保险库或备份文件格式无效'**
  String get badFile;

  /// No description provided for @ioError.
  ///
  /// In zh, this message translates to:
  /// **'无法读写文件，请检查存储空间、文件权限或其他已打开的窗口'**
  String get ioError;

  /// No description provided for @retry.
  ///
  /// In zh, this message translates to:
  /// **'操作未完成，请重试；如问题持续，请保留现有保险库和备份'**
  String get retry;

  /// No description provided for @badCrypto.
  ///
  /// In zh, this message translates to:
  /// **'不支持或无效的保险库加密参数'**
  String get badCrypto;

  /// No description provided for @noRecovery.
  ///
  /// In zh, this message translates to:
  /// **'保险库文件损坏，未找到可用的本地副本'**
  String get noRecovery;

  /// No description provided for @otherWindow.
  ///
  /// In zh, this message translates to:
  /// **'保险库已被其他窗口更改，请锁定后重新解锁'**
  String get otherWindow;

  /// No description provided for @inTrash.
  ///
  /// In zh, this message translates to:
  /// **'记录已移入回收站，请先恢复'**
  String get inTrash;

  /// No description provided for @notInTrash.
  ///
  /// In zh, this message translates to:
  /// **'记录已不在回收站'**
  String get notInTrash;

  /// No description provided for @recentEntries.
  ///
  /// In zh, this message translates to:
  /// **'最近更新'**
  String get recentEntries;

  /// No description provided for @starredEntries.
  ///
  /// In zh, this message translates to:
  /// **'收藏夹'**
  String get starredEntries;

  /// No description provided for @noStarred.
  ///
  /// In zh, this message translates to:
  /// **'还没有收藏，点记录旁的星标即可添加。'**
  String get noStarred;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'ko',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
