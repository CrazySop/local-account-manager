import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../l10n/schema_labels.dart';
import '../core/passwords.dart';
import 'app_motion.dart';

/// 实时密码强度条：监听输入框内容，显示彩色进度条和强度文字。
/// 纯本地启发式估算，只作提示。
class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.controller});

  final TextEditingController controller;

  static const _colors = <Color>[
    Color(0xFFD64545),
    Color(0xFFE8862E),
    Color(0xFFD9B32C),
    Color(0xFF58A85C),
    Color(0xFF2E8B57),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      alignment: Alignment.topLeft,
      duration: AppMotion.duration(context, AppMotion.feedback),
      curve: AppMotion.settle,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final text = controller.text;
          if (text.isEmpty) {
            return Padding(padding: const EdgeInsets.only(top: 6),
              child: ExcludeSemantics(child: Text(' ', style: Theme.of(context).textTheme.labelSmall)));
          }
          final strength = estimatePasswordStrength(text);
          final color = _colors[strength.score];
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: MotionMeter(
                      value: (strength.score + 1) / 5,
                      builder: (value) => LinearProgressIndicator(
                        value: value,
                        minHeight: 5,
                        backgroundColor: color.withValues(alpha: 0.18),
                        color: color,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  schemaLabel(context.l10n, strength.label),
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: color, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
