import 'package:flutter/material.dart';
import '../ui/theme/shapes.dart';

import '../l10n/l10n.dart';

/// Destinations offered by the settings-ball quick panel.
///
/// [refresh] reloads the current Face (local WebView or remote HTTP).
/// [hostSettings] opens Host settings in the live WebView; omitted when Host
/// is not ready (no engine-status fallback tile).
/// [switchHost] opens the device sheet (本机 / HTTP / SSH / relay).
/// [leaveSafeMode] is offered only while the local engine is in safe mode so
/// the person can leave without digging into Settings → 引擎.
/// [engineStatus] remains for callers that open the engine screen directly.
enum ShellQuickAction {
  /// Always first in the panel — local or remote Face reload / reconnect.
  refresh,
  leaveSafeMode,
  phoneControl,
  appSettings,
  hostSettings,
  /// Host Settings → Plugins (ASR / SenseVoice prepare).
  voiceSettings,
  engineStatus,
  switchHost,
}

/// Host settings tile when Face is ready; otherwise null (hide the row).
ShellQuickAction? shellQuickHostSettingsAction({required bool hostReady}) =>
    hostReady ? ShellQuickAction.hostSettings : null;

/// Bottom sheet opened by the settings ball. Returns null if dismissed.
Future<ShellQuickAction?> showShellQuickPanel(
  BuildContext context, {
  required bool hostReady,
  String? activeHostLabel,
  bool inSafeMode = false,
}) {
  final l10n = context.l10n;
  final hostTile = shellQuickHostSettingsAction(hostReady: hostReady);
  return showModalBottomSheet<ShellQuickAction>(
    context: context,
    backgroundColor: const Color(0xFF161618),
    // Material 3 draws its own drag handle; we paint one — keep a single bar.
    showDragHandle: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppShape.xl)),
    ),
    builder: (ctx) {
      final bottom = MediaQuery.paddingOf(ctx).bottom;
      Widget tile({
        required IconData icon,
        required String title,
        required String subtitle,
        required ShellQuickAction value,
        Color? iconColor,
      }) {
        final leading = iconColor ?? const Color(0xFFE8E8E6);
        return ListTile(
          leading: Icon(icon, color: leading),
          title: Text(title, style: const TextStyle(color: Color(0xFFE8E8E6), fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle, style: const TextStyle(color: Color(0xFFB8B8B4), fontSize: 12)),
          onTap: () => Navigator.pop(ctx, value),
        );
      }

      // Small phones + safe-mode/extra tiles: keep the sheet scrollable so
      // 「语音输入」is never clipped below the fold.
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: bottom > 0 ? 0 : 8),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A3A3E),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.shellQuickPanel,
                      style: const TextStyle(color: Color(0xFFE8E8E6), fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                tile(
                  icon: Icons.refresh,
                  title: l10n.webRefresh,
                  subtitle: '重新加载当前页面；连不上则重试连接',
                  value: ShellQuickAction.refresh,
                ),
                if (inSafeMode)
                  tile(
                    icon: Icons.shield_outlined,
                    iconColor: const Color(0xFFF0B429),
                    title: l10n.phoneSafeLeave,
                    subtitle: l10n.phoneSafeNormalSettingsHint,
                    value: ShellQuickAction.leaveSafeMode,
                  ),
                tile(
                  icon: Icons.devices_other_outlined,
                  title: l10n.remoteSwitchHost,
                  subtitle: activeHostLabel ?? l10n.commonThisPhone,
                  value: ShellQuickAction.switchHost,
                ),
                tile(
                  icon: Icons.accessibility_new,
                  title: l10n.phoneControlTitle,
                  subtitle: '开关 · 无障碍 · Root · 自检',
                  value: ShellQuickAction.phoneControl,
                ),
                tile(
                  icon: Icons.settings_outlined,
                  title: l10n.commonSettings,
                  subtitle: '引擎 · 保活 · 外观 · 关于 · 更新',
                  value: ShellQuickAction.appSettings,
                ),
                if (hostTile == ShellQuickAction.hostSettings) ...[
                  tile(
                    icon: Icons.mic_none_outlined,
                    title: l10n.voiceSettingsTitle,
                    subtitle: '本机听写 · SenseVoice 准备 · 试一句',
                    value: ShellQuickAction.voiceSettings,
                  ),
                  tile(
                    icon: Icons.tune_outlined,
                    title: 'Host 设置',
                    subtitle: '模型 · 权限 · 插件 · Host 面板',
                    value: ShellQuickAction.hostSettings,
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      );
    },
  );
}
