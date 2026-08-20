import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 平台自适应对话框工具。
///
/// 在 iOS / macOS 上渲染为 Cupertino 风格弹窗（符合 Apple HIG 的 Alert 规范：
/// 标题居中、按钮堆叠、破坏性操作红色高亮）；在其他平台回退到 Material 弹窗。
class AdaptiveDialogs {
  AdaptiveDialogs._();

  static bool get _isApple =>
      !kIsWeb && (Platform.isIOS || Platform.isMacOS);

  /// 通用确认弹窗。返回 `true` 表示用户确认。
  ///
  /// [destructive] 为 true 时，确认按钮以破坏性样式呈现（红色文字），
  /// 并在弹出/确认时附带触觉反馈。
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    String? message,
    required String confirmLabel,
    required String cancelLabel,
    bool destructive = false,
  }) async {
    HapticFeedback.lightImpact();

    final bool? result = _isApple
        ? await showCupertinoDialog<bool>(
            context: context,
            builder: (ctx) => CupertinoAlertDialog(
              title: Text(title),
              content: message == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(message),
                    ),
              actions: [
                CupertinoDialogAction(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(cancelLabel),
                ),
                CupertinoDialogAction(
                  isDestructiveAction: destructive,
                  isDefaultAction: !destructive,
                  onPressed: () {
                    if (destructive) HapticFeedback.mediumImpact();
                    Navigator.pop(ctx, true);
                  },
                  child: Text(confirmLabel),
                ),
              ],
            ),
          )
        : await showDialog<bool>(
            context: context,
            builder: (ctx) {
              final scheme = Theme.of(ctx).colorScheme;
              return AlertDialog(
                title: Text(title),
                content: message == null ? null : Text(message),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(cancelLabel),
                  ),
                  FilledButton(
                    style: destructive
                        ? FilledButton.styleFrom(backgroundColor: scheme.error)
                        : null,
                    onPressed: () {
                      if (destructive) HapticFeedback.mediumImpact();
                      Navigator.pop(ctx, true);
                    },
                    child: Text(confirmLabel),
                  ),
                ],
              );
            },
          );

    return result ?? false;
  }
}
