# 更新日志 · Changelog

> **读者**：终端用户 · 维护者  
> 产品名：**XRK Harness 手机版**。版本号与主仓 `@xrkseek/harness-cli` 同号。

## 0.8.29 · 2026-12-10

### 中文

- 品牌 Plan A 统一（光标 SVG / 圣诞标）+ guest 引擎重建
- 安全模式不再强制 `XRK_PLUGINS_DIR=/root/.xrk/plugins`，避免侧栏软关后仍启用的第三方 client（如 office）把救援 Web 启动页打崩；正常启动仍钉主库存

### English

- Brand Plan A unify (SVG cursor / Christmas mark) + guest engine rebuild
- Safe mode no longer pins `XRK_PLUGINS_DIR=/root/.xrk/plugins`, so a broken third-party client overlay (e.g. office left enabled after sidebar soft-disable) cannot brick the rescue Web splash; normal starts still pin the main inventory

## 0.8.28 · 2026-12-05

### 中文

- 本机听写：原生麦克风录音，guest SenseVoice + sherpa 转写
- 设置球恢复「语音输入」，直达 ASR；占麦时 toast 提示
- 快捷面板可滚动；深链失败时用 hash 回退

### English

- Local dictation: native mic → guest SenseVoice + sherpa
- Settings ball「Voice input」restored (opens ASR); busy-mic toast
- Scrollable quick panel; hash fallback when the Face bridge is late

## 0.8.21 · 2026-12-02

### 中文

- 壳与 guest 对齐主仓 `0.8.21`：短回复 / 子代理一行后 Chat 卡死（incomplete `message.source`）

### English

- App + guest align to harness-cli `0.8.21`: short-reply / subagent Chat freeze from incomplete `message.source`

## 0.8.2 · 2026-11-20

### 中文

- 产品主页系统返回与 WebViewPage 同契约：先关 Face 浮层 / better-sidebar / 概况，再 history，最后退应用
- 打开方式 / 分享经 `XrkAppCompose` 写入 Lexical；`__xrkAppCompose` 与 `__dshAppCompose` 双别名同步（修空输入框假成功）
- VIEW 打开可从 `intent.data` 取 `file:`；分享页仍拒裸 file URI
- 下载桥补 Office MIME（ppt/doc/xls），便于系统打开
- 机内 guest 对齐主仓 `@xrkseek/harness-cli@0.8.2`

### English

- Product-home system back matches WebViewPage: dismiss Face overlays / better-sidebar / Overview, then history, then leave
- Open-with / share land via `XrkAppCompose` into Lexical; `__xrkAppCompose` and `__dshAppCompose` stay in sync (fixes empty-composer false success)
- VIEW open-with may read `file:` from `intent.data`; share sheet still rejects bare file URIs
- Download bridge adds Office MIME (ppt/doc/xls) for system openers
- Guest engine aligns to `@xrkseek/harness-cli@0.8.2`

## 0.8.1 · 2026-11-20

### 中文

- 壳与 guest 对齐主仓 `0.8.1`（present 画廊 · 停止全部 · 展开保锚 · admit 复用）

### English

- App + guest align to harness-cli `0.8.1` (present gallery · Stop all · expand-anchor · admit reuse)

## 0.8.0 · 2026-11-19

### 中文

- 壳与 guest 对齐主仓 `0.8.0`；远程分享走 Face 附件；自签 HTTPS / 裸 host:port 升级等见主仓发行说明

### English

- App + guest align to harness-cli `0.8.0`; remote shares via Face attachments; self-signed HTTPS / bare host:port upgrades — see main-repo release notes

## 0.7.23 · 2026-11-16

### 中文

- 选机页不预启动本机 Host：选本机才起、选远程保持关闭；本机起来后再切远程可共存
- 停本机引擎：通知栏 / 引擎页 / 切换主机「停止本机引擎」
- 切换主机远程绿点表示可探测/已连接，切回本机不丢
- 远程 HTTP 手机桥：App「在线」与 Host Settings 对齐；配合 `@xrkseek/xrk-phone-bridge@0.7.23`

### English

- Entry pick does not pre-start the on-device Host; local only on local pick; remote stays off; local can keep running after switching to remote
- Stop local engine via notification / engine page / host switcher
- Remote green in the host switcher means reachable/connected and survives switching back to local
- Remote HTTP phone bridge online status aligns with Host Settings; pairs with `@xrkseek/xrk-phone-bridge@0.7.23`

## 0.7.19 · 2026-11-12

### 中文

- 机内 `@xrkseek/harness-cli@0.7.19`（概况打开位 · 手机侧栏互斥 · 插件/cwd 围栏）
- 壳版本对齐主仓同号；runtime `r17-xrk0.7.19-…`

### English

- On-device `@xrkseek/harness-cli@0.7.19` (Overview-open bit · phone sidebar exclusion · plugin/cwd fence)
- App version aligned with harness-cli; runtime `r17-xrk0.7.19-…`

## 0.7.18 · 2026-11-12

### 中文

- 机内 `@xrkseek/harness-cli@0.7.18`
- 设置球：壳层逃生口；Host 启动失败仍可进引擎状态 / App 设置；仅软键盘打开时隐藏
- 应用内更新：开启「安装未知应用」返回后自动继续；权限已开不再反复进设置

### English

- On-device `@xrkseek/harness-cli@0.7.18`
- Settings ball: native escape hatch; stays on Host start failure for engine status / App settings; hides only while the soft keyboard is open
- In-app update: continues after enabling “install unknown apps”; no Settings bounce when already allowed

## 0.7.17 · 2026-11-11

### 中文

- 机内 `@xrkseek/harness-cli@0.7.17`
- 覆盖安装：runtime 变更时重装并抬回 `/root`；同 runtime 壳 bump 只软愈合、不重解 rootfs
- 本机 Face：XRK 回环无 launch-token；权限走 Host `settings.describe` / `settings.mutate`（去掉 DSH cookie / catalog）
- 去掉设置「个性化 / 可视化回复」旧入口（会话走本机 `xrkh` Host）
- 去掉 App 原生「完全权限 / 权限档位」页与对话内切换；Host 档位只在 Web / CLI；「访问手机文件」挪到设置主页；设置「手机操控」页下线（悬浮球仍进操控屏）

### English

- On-device `@xrkseek/harness-cli@0.7.17`
- Overlay install: reinstall + `/root` carry when runtime changes; shell-only bumps soft-heal without rootfs re-extract
- Local Face: open loopback (no launch-token); permissions use Host `settings.describe` / `settings.mutate` (no DSH cookie / catalog)
- Removed Settings「Personalization / visual replies」leftover (sessions use on-device `xrkh` Host)
- Dropped native App permission-tier page and in-chat switches (Host tiers stay on Web / CLI); 「Phone files」moved to Settings hub; Settings「Phone control」page retired (ball still opens PhoneControlScreen)

## 0.7.16 · 2026-11-11（App 首发）

### 中文

**XRK Harness 手机版 0.7.16** 是本产品线的**第一个正式 App 版本**（包名 `com.xrkseek.harness`）。

本机 proot 内运行 `@xrkseek/harness-cli@0.7.16`（`xrkh`），也可连接电脑 / 服务器上的 Host。手机独属能力：

- **机内引擎**：Ubuntu + Node + `xrkh`（免 Root）；guest 含手机技能种子 `xrk-phone`（runtime merge）
- **对话**：与桌面同源 Web 壳；会话 / 工具 / Settings
- **手机操控**：授权后 `phone_*` 工具（看屏、点按、输入等）；可随时停
- **访问手机文件**：可选把共享存储挂到 guest `/sdcard`
- **应用内更新**：读 GitHub Releases 的 `update.json`（仓库须对客户端可读）

工程路径致敬 **DSH Go**（DeepSeek Harness 手机端一脉）；引擎与契约以 [XRK-Harness](https://github.com/xrkseek/XRK-harness) 为准。

前身 XRK Go / DSH Go 的旧版记录见 [changelog-legacy.md](./changelog-legacy.md)（归档，非本产品版本号）。

### English

**XRK Harness Mobile 0.7.16** is the **first formal App release** on this product line (application id `com.xrkseek.harness`).

Run `@xrkseek/harness-cli@0.7.16` (`xrkh`) on-device in proot, or connect to a Host on a computer / server. Phone-only surfaces include:

- **On-device engine**: Ubuntu + Node + `xrkh` (no Root); guest ships the `xrk-phone` skill seed (runtime merge)
- **Chat**: same Web shell family as desktop
- **Phone control**: `phone_*` tools after permission; stop anytime
- **Phone files**: optional bind of shared storage at guest `/sdcard`
- **In-app updates**: `update.json` from GitHub Releases (repo/feed must be readable by the client)

Built with respect to the **DSH Go** engineering path; engine contracts live in [XRK-Harness](https://github.com/xrkseek/XRK-harness).

Earlier XRK Go / DSH Go version notes are archived in [changelog-legacy.md](./changelog-legacy.md) (not this product's version numbers).
