# Windows 浏览器连接 / Windows browser connection

这是手动触发的 Chrome / Edge 扩展，不是自动采集网站密码的后台服务。需要桌面应用 `1.7.0+12` 或包含此功能的更新版本；旧包不能配对。

1. **完整解压 `account_manager-windows-x64-1.7.0-r1.zip` 到一个新目录**，再运行 `account_manager.exe`。把同目录的 DLL 和 `data/` 留在原位。修订包随附微软 x64 VC++ 运行库，不安装系统服务或修改注册表；公司策略仍可能限制运行程序或加载扩展。旧 `1.7.0.zip` 没有这些 DLL，需要已安装的 VC++ x64 运行库，请优先用修订包。在 `chrome://extensions` 或 `edge://extensions` 开启开发者模式，选择「加载已解压的扩展」，选**新目录里的 `browser_extension`**。核对扩展版本 `0.1.1`、ID `glcgdojepbmoappobeecpjigbijfglcm`。
2. 在 Windows 应用解锁，打开「安全与备份 → 安全工具 → 浏览器连接」，点「开启连接」并复制配对码。进入要登录的 **HTTPS** 网站，点工具栏里的扩展，粘贴配对码。它不是主密码；不要将配对码发给别人。
3. **填充：** 先把用户名和密码框滚动到当前窗口可见区域，核对扩展顶部站点，选择账号并点「填入所选账号」。它不会提交。仅支持顶层页面中唯一、可见、向同一 HTTPS 来源 POST 的普通登录表单。iframe、跨站、HTTP、含糊或多步骤表单请改用手动复制。
4. **更新密码：先改网站，再改保险库。** 先在网站上完成改密并确认新密码可以登录，再打开扩展、选中本站对应账号，点「更新密码」。在**扩展自己的输入框**输入同一个新密码，核对站点和用户名后才点「确认覆盖本地密码」。这一步不会更改网站密码；**旧密码不会保留在条目历史中**。如果网站未接受新密码或两次输入不一致，就点「取消」；不要依赖 `.bak` 找回旧值。新注册的账号用「新建账号」另行确认。扩展不读取页面或浏览器已保存的密码，也不会监听提交；重复新建或修订冲突会拒绝保存。

**两种容易误判的提示：**
- 保存后若提示「未能连接」，写入结果未知：桌面端可能已保存但应答没送达。先在桌面应用核对该站点、用户名和当前记录，不要直接重试。
- 只有密码、缺少用户名的旧条目可能出现在列表却不能填。请先在桌面补全用户名。地址末尾带点的主机名等非常规地址可能被当作配对失效；返回正常的 HTTPS 地址后重新配对，或使用手动复制。

**匹配范围：** 使用完整的 HTTPS 主机和有效端口；路径不同可以匹配，子域名、相似域名和不同端口不合并。不推测缺少 `https://` 的网址。仅处理账号条目，不传输银行卡、SSH 私钥、备注或 TOTP 密钥。

**配对码是临时授权，不是公开编号。** 持有它的本机程序也可能按站点请求或修改登录条目。请只粘贴进可信扩展，不要贴到网站、工单或聊天中；系统剪贴板历史不在应用控制之内。不再使用时可在桌面应用立即断开。

**连接边界：** 默认关闭。开启后仅在本机 IPv4 回环地址的临时端口监听，不向公网请求；配对密钥每次重新生成，请求和应答使用 AES-256-GCM，并拒绝重放。扩展只在点击时访问当前标签，不注入常驻脚本。配对信息只放在浏览器的会话存储中，不写入磁盘配置或云同步。锁库、关闭应用、手动断开或满 15 分钟都会让原配对失效；用完可在扩展点「忘记配对」。和手动输入一样，已经填入的内容可被目标页面读取，锁库不会从网页撤回它。无法防御已控制设备或浏览器的恶意程序。扩展面板提供简体中文和英文；桌面设置沿用应用的八种语言。

**试用验收仍待人工完成：** 在未预装 VC++ 运行库的干净 Windows x64 上，用普通用户解压并启动到锁屏／创建页；在正式版 Chrome 和 Edge 各用独立配置和测试账号走一遍配对、填充、取消与确认更新、锁库后拒填。开发机与隔离 Chromium 的测试不能替代这三项。

## English

Extract the entire `account_manager-windows-x64-1.7.0-r1.zip` into a new directory, keep the DLLs and `data/` next to `account_manager.exe`, then run the EXE. This revision includes the app-local Microsoft x64 VC++ runtime. The original `1.7.0.zip` did not; managed-device policies may still restrict apps or unpacked extensions. Load the **new directory's** `browser_extension` as an unpacked extension in Chrome or Edge. Check version `0.1.1` and ID `glcgdojepbmoappobeecpjigbijfglcm`. In the unlocked Windows app, select **Security & backup → Browser connection**, enable it, and copy the session code into the extension on the HTTPS site. Never enter your master password in the extension or share the code.

- Scroll both login fields into view, choose a matching login and click **Fill selected login**. The extension checks the active top-level document and exact HTTPS origin. It never submits the form. If the form is ambiguous, cross-origin, nested, or not POST, use manual copy instead.
- **Change the password on the website first and verify the new password works.** Select the matching local login, choose **Update password**, enter the same new password in the extension and check the site and username before choosing **Replace local password**. The old password is not kept in item history. If the website rejected the change or the two inputs do not match, cancel. Do not rely on the rotating `.bak` for item history. For registration, choose **New login** instead. The extension does not read passwords from the page or browser password store or change the website password.
- A connection error after saving means the outcome is unknown: the write may have completed. Check the local record in the desktop app before retrying. An entry with no username may be listed but fail to fill; complete it in the app. Unusual addresses such as a hostname ending in a dot can invalidate pairing; return to the normal HTTPS address and re-pair, or use manual copy.
- The connection is off by default and uses only loopback and session-only pairing. Locking, disconnecting, exiting, or 15 minutes of elapsed time invalidates the code. There is no native host installation, cloud service, telemetry, or automatic sync.
- Manual acceptance is still pending on a clean Windows x64 machine without the VC++ runtime installed, and in stable Chrome and Edge separately (pair, fill, cancel and confirm updates, then lock and check that filling is refused).
