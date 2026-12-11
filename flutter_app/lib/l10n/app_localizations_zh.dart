// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get browserLink => '浏览器连接';

  @override
  String get browserHint => '为本次解锁配对 Chrome 或 Edge。';

  @override
  String get browserHelp =>
      '开启连接后，将配对码粘贴到配套浏览器扩展。配对码可以访问对应网站的账号，请勿分享。锁定保险库或满 15 分钟即断开。';

  @override
  String get pairCode => '本次连接的配对码';

  @override
  String get copyPairCode => '复制配对码';

  @override
  String get browserStart => '开启连接';

  @override
  String get browserStop => '断开连接';

  @override
  String get useNewMaster => '主密码已修改。请用新密码解锁。';

  @override
  String get useOriginalMaster => '修改未完成。请用原主密码解锁。';

  @override
  String get recoverLocalCopy => '用当前输入的密码恢复本地副本';

  @override
  String get recoverLocalWarning => '副本可能缺少最近的更改。验证成功后将恢复副本，并另外保留恢复前的加密主文件。';

  @override
  String get amountFormat => '请输入不带千位分隔符的金额，例如 9.99。';

  @override
  String get clearDate => '清除日期';

  @override
  String get appName => '本地账号管理器';

  @override
  String get vaultTag => '离线加密保险库';

  @override
  String get language => '界面语言';

  @override
  String get system => '跟随系统';

  @override
  String get overview => '总览';

  @override
  String get search => '搜索';

  @override
  String get security => '安全与备份';

  @override
  String get accounts => '账号密码';

  @override
  String get account => '账号';

  @override
  String get cards => '银行卡';

  @override
  String get card => '银行卡';

  @override
  String get subscriptions => 'AI 订阅';

  @override
  String get subscription => '订阅';

  @override
  String get servers => 'VPS 服务器';

  @override
  String get server => 'VPS';

  @override
  String get reminders => '提醒与定期事项';

  @override
  String get reminder => '提醒';

  @override
  String createKind(String kind) {
    return '新建$kind';
  }

  @override
  String editKind(String kind) {
    return '编辑$kind';
  }

  @override
  String deleteKind(String kind) {
    return '删除$kind';
  }

  @override
  String emptyKind(String kind) {
    return '还没有$kind';
  }

  @override
  String noKind(String kind) {
    return '没有匹配的$kind';
  }

  @override
  String get addHint => '使用右下角按钮新建记录。';

  @override
  String findKind(String kind) {
    return '搜索$kind';
  }

  @override
  String groupCount(String kind, int n) {
    return '$kind（$n）';
  }

  @override
  String created(String kind) {
    return '已创建$kind';
  }

  @override
  String saved(String kind) {
    return '已保存$kind';
  }

  @override
  String synced(String result) {
    return '$result，已同步应用内续费提醒';
  }

  @override
  String moveTrash(String name) {
    return '将“$name”移入回收站？可以在「安全与备份」中恢复。';
  }

  @override
  String get trashMoved => '已移入回收站';

  @override
  String get favorite => '收藏';

  @override
  String get unfavorite => '取消收藏';

  @override
  String get complete => '完成并顺延';

  @override
  String get more => '更多操作';

  @override
  String get details => '查看详情';

  @override
  String get edit => '编辑';

  @override
  String get delete => '删除';

  @override
  String get cancel => '取消';

  @override
  String get close => '关闭';

  @override
  String get save => '保存';

  @override
  String get saving => '保存中';

  @override
  String get ok => '确定';

  @override
  String get reminderUpdated => '提醒已更新';

  @override
  String get overdue => '逾期';

  @override
  String get dueToday => '今天到期';

  @override
  String get weekAhead => '未来 7 天';

  @override
  String get renewMonth => '30 天内续费';

  @override
  String get recordCounts => '记录数量';

  @override
  String get upcoming => '即将到期';

  @override
  String get noOpen => '暂无待处理提醒';

  @override
  String daysLate(String date, int n) {
    return '$date · 已逾期 $n 天';
  }

  @override
  String todayDate(String date) {
    return '$date · 今天到期';
  }

  @override
  String daysUntil(String date, int n) {
    return '$date · $n 天后';
  }

  @override
  String get anySearch => '搜索所有类型：账号、银行卡、订阅、VPS、提醒';

  @override
  String get searchHint => '输入关键字，跨所有类型搜索非秘密字段';

  @override
  String get noResults => '没有匹配的记录';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get setup => '创建本地保险库';

  @override
  String get unlockTitle => '解锁保险库';

  @override
  String get localOnly => '数据只保存在这台设备上，并使用主密码加密。';

  @override
  String get master => '主密码';

  @override
  String get passHint => '至少 8 个可打印 ASCII 字符，建议 12 位以上';

  @override
  String get pasteOriginal => '可粘贴原主密码';

  @override
  String get confirmMaster => '确认主密码';

  @override
  String get working => '正在处理';

  @override
  String get createEnter => '创建并进入';

  @override
  String get unlock => '解锁';

  @override
  String get restoreBackup => '从加密备份恢复';

  @override
  String get lostWarning => '忘记主密码无法找回数据。请使用长密码，并定期导出加密备份。';

  @override
  String get backupPassDialog => '输入备份密码';

  @override
  String get backupPass => '备份加密密码';

  @override
  String get chooseBackup => '选择加密备份';

  @override
  String get restore => '恢复';

  @override
  String get lock => '立即锁定';

  @override
  String get tools => '安全工具';

  @override
  String get audit => '密码安全检查';

  @override
  String get auditHint => '在本机查找较弱或重复使用的密码';

  @override
  String get trash => '回收站';

  @override
  String get trashHint => '找回误删的记录';

  @override
  String get changeMaster => '修改主密码';

  @override
  String get changeHint => '更换解锁密码；忘记主密码无法找回';

  @override
  String get encryptedBackup => '加密备份';

  @override
  String get exportBackup => '导出加密备份';

  @override
  String get exportHint => '将密文副本保存到你选择的位置';

  @override
  String get importBackup => '导入备份';

  @override
  String get importHint => '用备份密码打开，再选择合并或替换';

  @override
  String get storage => '存储位置';

  @override
  String get fileOnDevice => '此设备上的加密文件';

  @override
  String get licenses => '查看第三方许可';

  @override
  String get licenseHint => '字体、框架和依赖的授权声明';

  @override
  String get session => '保险库会话';

  @override
  String get unlocked => '已解锁';

  @override
  String get minutes => ' 分钟';

  @override
  String get idleLock => '无操作后自动锁定';

  @override
  String get exportCancelled => '已取消导出';

  @override
  String get exported => '加密备份已导出';

  @override
  String get imported => '备份导入完成';

  @override
  String get passwordChanged => '主密码已修改';

  @override
  String get importTitle => '导入加密备份';

  @override
  String get merge => '合并';

  @override
  String get mergeHint => '按修订号保留较新记录';

  @override
  String get replace => '替换';

  @override
  String get replaceHint => '用备份内容覆盖当前记录';

  @override
  String get importAction => '导入';

  @override
  String get currentMaster => '当前主密码';

  @override
  String get newMaster => '新主密码';

  @override
  String get confirmNew => '确认新主密码';

  @override
  String get change => '修改';

  @override
  String get newShort => '新主密码至少需要 8 个字符';

  @override
  String get newMismatch => '两次输入的新密码不一致';

  @override
  String get mismatch => '两次输入的主密码不一致';

  @override
  String get noPasswords => '暂无可检查的密码';

  @override
  String auditCounts(int total, int weak, int reused) {
    return '检查了 $total 个密码字段：$weak 个较弱，$reused 个重复';
  }

  @override
  String get auditScope => '仅在本机检查账号密码、SSH 密码和私钥口令，不查询泄露数据库。';

  @override
  String get auditAdvice => '先在对应服务修改密码，再更新这里的记录。';

  @override
  String get weak => '较弱';

  @override
  String get reused => '重复使用';

  @override
  String get editRecord => '编辑记录';

  @override
  String get trashEmpty => '回收站为空';

  @override
  String deletedCount(int n) {
    return '$n 条已删除记录';
  }

  @override
  String get trashDetail => '记录仍保存在加密保险库和备份中。恢复只影响所选记录，不会恢复已解除的提醒关联。';

  @override
  String deletedOn(String kind, String date) {
    return '$kind · $date 删除';
  }

  @override
  String get unknownDate => '日期未知';

  @override
  String get restored => '已恢复到原分类';

  @override
  String get name => '名称';

  @override
  String get bank => '银行';

  @override
  String get type => '类型';

  @override
  String get lastFour => '后四位';

  @override
  String get cardNumber => '完整卡号';

  @override
  String get expiry => '有效期';

  @override
  String get billingAddress => '账单地址';

  @override
  String get notes => '备注';

  @override
  String get user => '用户名';

  @override
  String get url => '网址';

  @override
  String get category => '分类';

  @override
  String get password => '密码';

  @override
  String get totpSecret => '二次验证密钥';

  @override
  String get service => '服务名称';

  @override
  String get plan => '套餐';

  @override
  String get cost => '费用';

  @override
  String get currency => '币种';

  @override
  String get billingCycle => '计费周期';

  @override
  String get renewalDate => '续费日期';

  @override
  String get payment => '支付方式';

  @override
  String get hintAccount => '账号提示';

  @override
  String get status => '状态';

  @override
  String get syncRenewal => '本次保存时创建或更新续费提醒';

  @override
  String get provider => '服务商';

  @override
  String get region => '地区';

  @override
  String get ip => 'IP 地址';

  @override
  String get port => 'SSH 端口';

  @override
  String get sshPassword => 'SSH 密码';

  @override
  String get privateKey => 'SSH 私钥';

  @override
  String get passphrase => '私钥口令';

  @override
  String get title => '标题';

  @override
  String get description => '说明';

  @override
  String get dueDate => '到期日期';

  @override
  String get repeat => '循环';

  @override
  String get interval => '循环间隔';

  @override
  String get linked => '关联记录';

  @override
  String get unnamed => '未命名';

  @override
  String get debit => '借记卡';

  @override
  String get credit => '信用卡';

  @override
  String get prepaid => '预付卡';

  @override
  String get other => '其他';

  @override
  String get bankTransfer => '银行转账';

  @override
  String get balance => '账户余额';

  @override
  String get giftCard => '礼品卡';

  @override
  String get alipay => '支付宝';

  @override
  String get weChatPay => '微信支付';

  @override
  String get free => '免费版';

  @override
  String get personal => '个人版';

  @override
  String get pro => '专业版';

  @override
  String get team => '团队版';

  @override
  String get enterprise => '企业版';

  @override
  String get metered => '按量计费';

  @override
  String get active => '使用中';

  @override
  String get paused => '暂停';

  @override
  String get cancelled => '已取消';

  @override
  String get running => '运行中';

  @override
  String get stopped => '已停止';

  @override
  String get retired => '已下线';

  @override
  String get openStatus => '待处理';

  @override
  String get done => '已完成';

  @override
  String get oneOff => '不循环';

  @override
  String get noRepeat => '不重复';

  @override
  String get daily => '每天';

  @override
  String get weekly => '每周';

  @override
  String get monthly => '每月';

  @override
  String get quarterly => '每季度';

  @override
  String get halfYear => '每半年';

  @override
  String get yearly => '每年';

  @override
  String get customDays => '自定义天数';

  @override
  String everyDays(int n) {
    return '每 $n 天';
  }

  @override
  String everyWeeks(int n) {
    return '每 $n 周';
  }

  @override
  String everyMonths(int n) {
    return '每 $n 个月';
  }

  @override
  String everyYears(int n) {
    return '每 $n 年';
  }

  @override
  String get exampleCard => '例如：工资卡';

  @override
  String get exampleCategory => '例如：工作、AI、邮箱';

  @override
  String get exampleInterval => '例如每 2 周填 2';

  @override
  String get otherManual => '其他（手动输入）';

  @override
  String get chooseOrType => '选择或直接输入';

  @override
  String chooseField(String field) {
    return '选择$field';
  }

  @override
  String get keepReminder => '不勾选将保留已有提醒。';

  @override
  String get pickRenewalFirst => '请先选择续费日期。';

  @override
  String get inAppOnly => '仅在 App 内显示，关闭后不会弹出系统通知。';

  @override
  String get unknownRule => '已保留原规则；请选择支持的循环后再顺延。';

  @override
  String originalValue(String value) {
    return '原值：$value';
  }

  @override
  String get dateHint => '仅在 App 内提醒，退出后不通知。';

  @override
  String get chooseDate => '选择日期';

  @override
  String get billingHint => '非预设计费周期仅按续费日提醒一次。';

  @override
  String get statusHint => '仅「待处理」计入总览的到期提醒。';

  @override
  String get noLink => '不关联记录';

  @override
  String get keepLink => '保留原关联（记录不可用）';

  @override
  String get linkHint => '其他事项可不关联，在「说明」中填写。';

  @override
  String get requiredField => '必填';

  @override
  String get needDate => '请先选择续费日期';

  @override
  String get invalidTotp => '请输入 Base32 密钥或有效的 otpauth://totp 链接';

  @override
  String get needNumber => '请输入数字';

  @override
  String get positiveInterval => '循环间隔必须是正整数';

  @override
  String get invalidDate => '日期格式无效';

  @override
  String get noDetail => '没有可显示的详情';

  @override
  String get lastCompleted => '上次完成';

  @override
  String get createdAt => '创建时间';

  @override
  String get updatedAt => '更新时间';

  @override
  String get show => '显示';

  @override
  String get hide => '隐藏';

  @override
  String get showPassword => '显示密码';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get copy => '复制';

  @override
  String get copied => '已复制';

  @override
  String get copiedSecret => '已复制，90 秒后尝试清除';

  @override
  String get copyFailed => '复制失败，请重试';

  @override
  String get generator => '生成随机密码';

  @override
  String get generated => '生成的密码';

  @override
  String get regenerate => '重新生成';

  @override
  String length(int n) {
    return '长度 $n';
  }

  @override
  String get digits => '包含数字';

  @override
  String get symbols => '包含符号';

  @override
  String get excludeSimilar => '排除易混淆字符';

  @override
  String get similarHint => '不用 I、l、1、L、o、0、O';

  @override
  String get usePassword => '使用此密码';

  @override
  String get veryWeak => '很弱';

  @override
  String get weakGrade => '弱';

  @override
  String get medium => '中等';

  @override
  String get strong => '强';

  @override
  String get veryStrong => '很强';

  @override
  String get totpInvalid => '无法生成验证码，请检查密钥或 otpauth 链接。原始内容仍保留。';

  @override
  String get totp => '二次验证码';

  @override
  String get showCode => '显示验证码';

  @override
  String get hideCode => '隐藏验证码';

  @override
  String get copyCode => '复制验证码';

  @override
  String get basics => '基本信息';

  @override
  String get secrets => '安全凭据';

  @override
  String get billing => '账单';

  @override
  String get schedule => '日程';

  @override
  String get extras => '补充';

  @override
  String renewTitle(String name) {
    return '$name 续费';
  }

  @override
  String get autoRenew => '自动创建的续费提醒';

  @override
  String get noSession => '保险库尚未解锁';

  @override
  String get alreadyExists => '已存在保险库，请先解锁';

  @override
  String get conflict => '记录状态已改变，请重新打开';

  @override
  String get reminderChanged => '提醒已更新，请查看当前到期日';

  @override
  String get lockedAgain => '保险库已锁定，请重新解锁';

  @override
  String get shortPassword => '主密码至少需要 8 个字符';

  @override
  String get asciiPassword => '新主密码只支持可打印的英文、数字、空格和符号';

  @override
  String get renewalFirst => '请先选择续费日期，再同步续费提醒';

  @override
  String get unsupportedRule => '暂不支持这条提醒的循环规则，请先编辑循环再完成';

  @override
  String get badPassword => '主密码错误或备份文件已损坏';

  @override
  String get badFile => '保险库或备份文件格式无效';

  @override
  String get ioError => '无法读写文件，请检查存储空间、文件权限或其他已打开的窗口';

  @override
  String get retry => '操作未完成，请重试；如问题持续，请保留现有保险库和备份';

  @override
  String get badCrypto => '不支持或无效的保险库加密参数';

  @override
  String get noRecovery => '保险库文件损坏，未找到可用的本地副本';

  @override
  String get otherWindow => '保险库已被其他窗口更改，请锁定后重新解锁';

  @override
  String get inTrash => '记录已移入回收站，请先恢复';

  @override
  String get notInTrash => '记录已不在回收站';

  @override
  String get recentEntries => '最近更新';

  @override
  String get starredEntries => '收藏夹';

  @override
  String get noStarred => '还没有收藏，点记录旁的星标即可添加。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get browserLink => '瀏覽器連線';

  @override
  String get browserHint => '為本次解鎖配對 Chrome 或 Edge。';

  @override
  String get browserHelp =>
      '開啟連線後，將配對碼貼到配套瀏覽器擴充功能。配對碼能存取對應網站的帳號，請勿分享。鎖定保險庫或滿 15 分鐘即中斷。';

  @override
  String get pairCode => '本次連線的配對碼';

  @override
  String get copyPairCode => '複製配對碼';

  @override
  String get browserStart => '開啟連線';

  @override
  String get browserStop => '中斷連線';

  @override
  String get useNewMaster => '主密碼已修改。請用新密碼解鎖。';

  @override
  String get useOriginalMaster => '修改未完成。請用原主密碼解鎖。';

  @override
  String get recoverLocalCopy => '用目前輸入的密碼還原本機副本';

  @override
  String get recoverLocalWarning => '副本可能缺少最近的變更。驗證成功後將還原副本，並另外保留還原前的加密主檔。';

  @override
  String get amountFormat => '請輸入不含千位分隔符號的金額，例如 9.99。';

  @override
  String get clearDate => '清除日期';

  @override
  String get appName => '本地帳號管理器';

  @override
  String get vaultTag => '離線加密保險庫';

  @override
  String get language => '介面語言';

  @override
  String get system => '跟隨系統';

  @override
  String get overview => '總覽';

  @override
  String get search => '搜索';

  @override
  String get security => '安全與備份';

  @override
  String get accounts => '帳號密碼';

  @override
  String get account => '帳號';

  @override
  String get cards => '銀行卡';

  @override
  String get card => '銀行卡';

  @override
  String get subscriptions => 'AI 訂閱';

  @override
  String get subscription => '訂閱';

  @override
  String get servers => 'VPS 伺服器';

  @override
  String get server => 'VPS';

  @override
  String get reminders => '提醒與定期事項';

  @override
  String get reminder => '提醒';

  @override
  String createKind(String kind) {
    return '新建$kind';
  }

  @override
  String editKind(String kind) {
    return '編輯$kind';
  }

  @override
  String deleteKind(String kind) {
    return '刪除$kind';
  }

  @override
  String emptyKind(String kind) {
    return '還沒有$kind';
  }

  @override
  String noKind(String kind) {
    return '沒有匹配的$kind';
  }

  @override
  String get addHint => '使用右下角按鈕新建記錄。';

  @override
  String findKind(String kind) {
    return '搜索$kind';
  }

  @override
  String groupCount(String kind, int n) {
    return '$kind（$n）';
  }

  @override
  String created(String kind) {
    return '已創建$kind';
  }

  @override
  String saved(String kind) {
    return '已保存$kind';
  }

  @override
  String synced(String result) {
    return '$result，已同步應用內續費提醒';
  }

  @override
  String moveTrash(String name) {
    return '將“$name”移入資源回收筒？可以在「安全與備份」中恢復。';
  }

  @override
  String get trashMoved => '已移入資源回收筒';

  @override
  String get favorite => '收藏';

  @override
  String get unfavorite => '取消收藏';

  @override
  String get complete => '完成并順延';

  @override
  String get more => '更多操作';

  @override
  String get details => '查看詳情';

  @override
  String get edit => '編輯';

  @override
  String get delete => '刪除';

  @override
  String get cancel => '取消';

  @override
  String get close => '關閉';

  @override
  String get save => '保存';

  @override
  String get saving => '保存中';

  @override
  String get ok => '確定';

  @override
  String get reminderUpdated => '提醒已更新';

  @override
  String get overdue => '逾期';

  @override
  String get dueToday => '今天到期';

  @override
  String get weekAhead => '未來 7 天';

  @override
  String get renewMonth => '30 天內續費';

  @override
  String get recordCounts => '記錄數量';

  @override
  String get upcoming => '即將到期';

  @override
  String get noOpen => '暫無待處理提醒';

  @override
  String daysLate(String date, int n) {
    return '$date · 已逾期 $n 天';
  }

  @override
  String todayDate(String date) {
    return '$date · 今天到期';
  }

  @override
  String daysUntil(String date, int n) {
    return '$date · $n 天后';
  }

  @override
  String get anySearch => '搜索所有類型：帳號、銀行卡、訂閱、VPS、提醒';

  @override
  String get searchHint => '輸入關鍵字，跨所有類型搜索非秘密欄位';

  @override
  String get noResults => '沒有匹配的記錄';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get setup => '創建本地保險庫';

  @override
  String get unlockTitle => '解鎖保險庫';

  @override
  String get localOnly => '資料只保存在這臺設備上，并使用主密碼加密。';

  @override
  String get master => '主密碼';

  @override
  String get passHint => '至少 8 個可打印 ASCII 字元，建議 12 位以上';

  @override
  String get pasteOriginal => '可粘貼原主密碼';

  @override
  String get confirmMaster => '確認主密碼';

  @override
  String get working => '正在處理';

  @override
  String get createEnter => '創建并進入';

  @override
  String get unlock => '解鎖';

  @override
  String get restoreBackup => '從加密備份恢復';

  @override
  String get lostWarning => '忘記主密碼無法找回資料。請使用長密碼，并定期導出加密備份。';

  @override
  String get backupPassDialog => '輸入備份密碼';

  @override
  String get backupPass => '備份加密密碼';

  @override
  String get chooseBackup => '選擇加密備份';

  @override
  String get restore => '恢復';

  @override
  String get lock => '立即鎖定';

  @override
  String get tools => '安全工具';

  @override
  String get audit => '密碼安全檢查';

  @override
  String get auditHint => '在本機查找較弱或重復使用的密碼';

  @override
  String get trash => '資源回收筒';

  @override
  String get trashHint => '找回誤刪的記錄';

  @override
  String get changeMaster => '修改主密碼';

  @override
  String get changeHint => '更換解鎖密碼；忘記主密碼無法找回';

  @override
  String get encryptedBackup => '加密備份';

  @override
  String get exportBackup => '導出加密備份';

  @override
  String get exportHint => '將密文副本保存到你選擇的位置';

  @override
  String get importBackup => '導入備份';

  @override
  String get importHint => '用備份密碼打開，再選擇合并或替換';

  @override
  String get storage => '存儲位置';

  @override
  String get fileOnDevice => '此設備上的加密檔案';

  @override
  String get licenses => '查看第三方許可';

  @override
  String get licenseHint => '字體、框架和依賴的授權聲明';

  @override
  String get session => '保險庫會話';

  @override
  String get unlocked => '已解鎖';

  @override
  String get minutes => ' 分鐘';

  @override
  String get idleLock => '無操作后自動鎖定';

  @override
  String get exportCancelled => '已取消導出';

  @override
  String get exported => '加密備份已導出';

  @override
  String get imported => '備份導入完成';

  @override
  String get passwordChanged => '主密碼已修改';

  @override
  String get importTitle => '導入加密備份';

  @override
  String get merge => '合并';

  @override
  String get mergeHint => '按修訂號保留較新記錄';

  @override
  String get replace => '替換';

  @override
  String get replaceHint => '用備份內容覆蓋當前記錄';

  @override
  String get importAction => '導入';

  @override
  String get currentMaster => '當前主密碼';

  @override
  String get newMaster => '新主密碼';

  @override
  String get confirmNew => '確認新主密碼';

  @override
  String get change => '修改';

  @override
  String get newShort => '新主密碼至少需要 8 個字元';

  @override
  String get newMismatch => '兩次輸入的新密碼不一致';

  @override
  String get mismatch => '兩次輸入的主密碼不一致';

  @override
  String get noPasswords => '暫無可檢查的密碼';

  @override
  String auditCounts(int total, int weak, int reused) {
    return '檢查了 $total 個密碼欄位：$weak 個較弱，$reused 個重復';
  }

  @override
  String get auditScope => '僅在本機檢查帳號密碼、SSH 密碼和私鑰口令，不查詢泄露資料庫。';

  @override
  String get auditAdvice => '先在對應服務修改密碼，再更新這里的記錄。';

  @override
  String get weak => '較弱';

  @override
  String get reused => '重復使用';

  @override
  String get editRecord => '編輯記錄';

  @override
  String get trashEmpty => '資源回收筒為空';

  @override
  String deletedCount(int n) {
    return '$n 條已刪除記錄';
  }

  @override
  String get trashDetail => '記錄仍保存在加密保險庫和備份中。恢復只影響所選記錄，不會恢復已解除的提醒關聯。';

  @override
  String deletedOn(String kind, String date) {
    return '$kind · $date 刪除';
  }

  @override
  String get unknownDate => '日期未知';

  @override
  String get restored => '已恢復到原分類';

  @override
  String get name => '名稱';

  @override
  String get bank => '銀行';

  @override
  String get type => '類型';

  @override
  String get lastFour => '后四位';

  @override
  String get cardNumber => '完整卡號';

  @override
  String get expiry => '有效期';

  @override
  String get billingAddress => '帳單地址';

  @override
  String get notes => '備注';

  @override
  String get user => '使用者名稱';

  @override
  String get url => '網址';

  @override
  String get category => '分類';

  @override
  String get password => '密碼';

  @override
  String get totpSecret => '二次驗證密鑰';

  @override
  String get service => '服務名稱';

  @override
  String get plan => '套餐';

  @override
  String get cost => '費用';

  @override
  String get currency => '幣種';

  @override
  String get billingCycle => '計費周期';

  @override
  String get renewalDate => '續費日期';

  @override
  String get payment => '付款方式';

  @override
  String get hintAccount => '帳號提示';

  @override
  String get status => '狀態';

  @override
  String get syncRenewal => '本次保存時創建或更新續費提醒';

  @override
  String get provider => '供應商';

  @override
  String get region => '地區';

  @override
  String get ip => 'IP 地址';

  @override
  String get port => 'SSH 端口';

  @override
  String get sshPassword => 'SSH 密碼';

  @override
  String get privateKey => 'SSH 私鑰';

  @override
  String get passphrase => '私鑰口令';

  @override
  String get title => '標題';

  @override
  String get description => '說明';

  @override
  String get dueDate => '到期日期';

  @override
  String get repeat => '循環';

  @override
  String get interval => '循環間隔';

  @override
  String get linked => '關聯記錄';

  @override
  String get unnamed => '未命名';

  @override
  String get debit => '借記卡';

  @override
  String get credit => '信用卡';

  @override
  String get prepaid => '預付卡';

  @override
  String get other => '其他';

  @override
  String get bankTransfer => '銀行轉帳';

  @override
  String get balance => '帳戶余額';

  @override
  String get giftCard => '禮品卡';

  @override
  String get alipay => '支付寶';

  @override
  String get weChatPay => '微信支付';

  @override
  String get free => '免費版';

  @override
  String get personal => '個人版';

  @override
  String get pro => '專業版';

  @override
  String get team => '團隊版';

  @override
  String get enterprise => '企業版';

  @override
  String get metered => '按量計費';

  @override
  String get active => '使用中';

  @override
  String get paused => '暫停';

  @override
  String get cancelled => '已取消';

  @override
  String get running => '運行中';

  @override
  String get stopped => '已停止';

  @override
  String get retired => '已下線';

  @override
  String get openStatus => '待處理';

  @override
  String get done => '已完成';

  @override
  String get oneOff => '不循環';

  @override
  String get noRepeat => '不重復';

  @override
  String get daily => '每天';

  @override
  String get weekly => '每周';

  @override
  String get monthly => '每月';

  @override
  String get quarterly => '每季度';

  @override
  String get halfYear => '每半年';

  @override
  String get yearly => '每年';

  @override
  String get customDays => '自定義天數';

  @override
  String everyDays(int n) {
    return '每 $n 天';
  }

  @override
  String everyWeeks(int n) {
    return '每 $n 周';
  }

  @override
  String everyMonths(int n) {
    return '每 $n 個月';
  }

  @override
  String everyYears(int n) {
    return '每 $n 年';
  }

  @override
  String get exampleCard => '例如：工資卡';

  @override
  String get exampleCategory => '例如：工作、AI、郵箱';

  @override
  String get exampleInterval => '例如每 2 周填 2';

  @override
  String get otherManual => '其他（手動輸入）';

  @override
  String get chooseOrType => '選擇或直接輸入';

  @override
  String chooseField(String field) {
    return '選擇$field';
  }

  @override
  String get keepReminder => '不勾選將保留已有提醒。';

  @override
  String get pickRenewalFirst => '請先選擇續費日期。';

  @override
  String get inAppOnly => '僅在 App 內顯示，關閉后不會彈出系統通知。';

  @override
  String get unknownRule => '已保留原規則；請選擇支持的循環后再順延。';

  @override
  String originalValue(String value) {
    return '原值：$value';
  }

  @override
  String get dateHint => '僅在 App 內提醒，退出后不通知。';

  @override
  String get chooseDate => '選擇日期';

  @override
  String get billingHint => '非預設計費周期僅按續費日提醒一次。';

  @override
  String get statusHint => '僅「待處理」計入總覽的到期提醒。';

  @override
  String get noLink => '不關聯記錄';

  @override
  String get keepLink => '保留原關聯（記錄不可用）';

  @override
  String get linkHint => '其他事項可不關聯，在「說明」中填寫。';

  @override
  String get requiredField => '必填';

  @override
  String get needDate => '請先選擇續費日期';

  @override
  String get invalidTotp => '請輸入 Base32 密鑰或有效的 otpauth://totp 連結';

  @override
  String get needNumber => '請輸入數字';

  @override
  String get positiveInterval => '循環間隔必須是正整數';

  @override
  String get invalidDate => '日期格式無效';

  @override
  String get noDetail => '沒有可顯示的詳情';

  @override
  String get lastCompleted => '上次完成';

  @override
  String get createdAt => '創建時間';

  @override
  String get updatedAt => '更新時間';

  @override
  String get show => '顯示';

  @override
  String get hide => '隱藏';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get hidePassword => '隱藏密碼';

  @override
  String get copy => '復制';

  @override
  String get copied => '已復制';

  @override
  String get copiedSecret => '已複製，90 秒後嘗試清除';

  @override
  String get copyFailed => '復制失敗，請重試';

  @override
  String get generator => '產生隨機密碼';

  @override
  String get generated => '產生的密碼';

  @override
  String get regenerate => '重新產生';

  @override
  String length(int n) {
    return '長度 $n';
  }

  @override
  String get digits => '包含數字';

  @override
  String get symbols => '包含符號';

  @override
  String get excludeSimilar => '排除易混淆字元';

  @override
  String get similarHint => '不用 I、l、1、L、o、0、O';

  @override
  String get usePassword => '使用此密碼';

  @override
  String get veryWeak => '很弱';

  @override
  String get weakGrade => '弱';

  @override
  String get medium => '中等';

  @override
  String get strong => '強';

  @override
  String get veryStrong => '很強';

  @override
  String get totpInvalid => '無法產生驗證碼，請檢查密鑰或 otpauth 連結。原始內容仍保留。';

  @override
  String get totp => '二次驗證碼';

  @override
  String get showCode => '顯示驗證碼';

  @override
  String get hideCode => '隱藏驗證碼';

  @override
  String get copyCode => '復制驗證碼';

  @override
  String get basics => '基本資訊';

  @override
  String get secrets => '安全憑據';

  @override
  String get billing => '帳單';

  @override
  String get schedule => '日程';

  @override
  String get extras => '補充';

  @override
  String renewTitle(String name) {
    return '$name 續費';
  }

  @override
  String get autoRenew => '自動創建的續費提醒';

  @override
  String get noSession => '保險庫尚未解鎖';

  @override
  String get alreadyExists => '已存在保險庫，請先解鎖';

  @override
  String get conflict => '記錄狀態已改變，請重新打開';

  @override
  String get reminderChanged => '提醒已更新，請查看當前到期日';

  @override
  String get lockedAgain => '保險庫已鎖定，請重新解鎖';

  @override
  String get shortPassword => '主密碼至少需要 8 個字元';

  @override
  String get asciiPassword => '新主密碼只支持可打印的英文、數字、空格和符號';

  @override
  String get renewalFirst => '請先選擇續費日期，再同步續費提醒';

  @override
  String get unsupportedRule => '暫不支持這條提醒的循環規則，請先編輯循環再完成';

  @override
  String get badPassword => '主密碼錯誤或備份檔案已損壞';

  @override
  String get badFile => '保險庫或備份檔案格式無效';

  @override
  String get ioError => '無法讀寫檔案，請檢查存儲空間、檔案權限或其他已打開的窗口';

  @override
  String get retry => '操作未完成，請重試；如問題持續，請保留現有保險庫和備份';

  @override
  String get badCrypto => '不支持或無效的保險庫加密參數';

  @override
  String get noRecovery => '保險庫檔案損壞，未找到可用的本地副本';

  @override
  String get otherWindow => '保險庫已被其他窗口更改，請鎖定后重新解鎖';

  @override
  String get inTrash => '記錄已移入資源回收筒，請先恢復';

  @override
  String get notInTrash => '記錄已不在資源回收筒';

  @override
  String get recentEntries => '最近更新';

  @override
  String get starredEntries => '收藏夾';

  @override
  String get noStarred => '還沒有收藏，點記錄旁的星標即可添加。';
}
