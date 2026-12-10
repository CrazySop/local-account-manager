import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../core/totp.dart';
import 'app_motion.dart';
import 'copy_feedback_button.dart';
import 'ward_icons.dart';

/// 详情页中的二次验证码卡片：大号动态码 + 周期倒计时 + 一键复制。
/// 每秒刷新；验证码通过敏感剪贴板复制，90 秒后尝试清除。
class TotpCodeCard extends StatefulWidget {
  const TotpCodeCard({super.key, required this.secretText, this.now = DateTime.now});

  final String secretText;
  final DateTime Function() now;

  @override
  State<TotpCodeCard> createState() => _TotpCodeCardState();
}

class _TotpCodeCardState extends State<TotpCodeCard> {
  Timer? _timer;
  TotpParameters? _params;
  bool _visible = false;
  String _code = '';
  int? _step;
  int _remaining = 0;

  @override
  void initState() {
    super.initState();
    _configure();
  }

  @override
  void didUpdateWidget(TotpCodeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.secretText != oldWidget.secretText) _configure();
  }

  void _configure() {
    _timer?.cancel();
    _params?.destroy();
    _visible = false;
    _code = '';
    _step = null;
    _params = parseTotp(widget.secretText);
    if (_params != null) {
      _refresh();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(_refresh));
    }
  }

  void _refresh() {
    final now = widget.now();
    final params = _params!;
    _remaining = params.secondsRemaining(now);
    final step = now.millisecondsSinceEpoch ~/ 1000 ~/ params.period;
    if (_visible && step != _step) {
      _code = params.codeAt(now);
    }
    _step = step;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _params?.destroy();
    super.dispose();
  }

  String get _groupedCode {
    if (!_visible) return '••• •••';
    final code = _code;
    final half = code.length ~/ 2;
    return '${code.substring(0, half)} ${code.substring(half)}';
  }

  @override
  Widget build(BuildContext context) {
    final params = _params;
    if (params == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(context.l10n.totpInvalid),
      );
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = params.period > 0 ? _remaining / params.period : 0.0;
    final urgent = _remaining <= 5;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.primary.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                  Row(children: [
                    Icon(WardIcons.otp, size: 18, color: scheme.primary),
                    const SizedBox(width: 6),
                    Flexible(child: Text(context.l10n.totp, style: theme.textTheme.labelLarge)),
                  ]),
                  Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12, children: [
                  FittedBox(fit: BoxFit.scaleDown, child: Text(
                    _groupedCode,
                    maxLines: 1, softWrap: false,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
            Row(mainAxisSize: MainAxisSize.min, children: [
            WardButton(
              tooltip: _visible ? context.l10n.hideCode : context.l10n.showCode,
              icon: StatusGlyph(_visible ? WardIcons.conceal : WardIcons.reveal),
              onPressed: () => setState(() {
                _visible = !_visible;
                _step = null;
                _code = '';
                _refresh();
              }),
            ),
            SizedBox(
              width: 40,
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  MotionMeter(key: ValueKey(_step), value: progress, builder: (value) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 3,
                    color: urgent ? scheme.error : scheme.primary,
                    backgroundColor: scheme.outline.withValues(alpha: 0.3),
                  )),
                  Text(
                    '$_remaining',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: urgent ? scheme.error : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            CopyFeedbackButton(
              tooltip: context.l10n.copyCode,
              sensitive: true,
              readValue: () => params.codeAt(widget.now()),
            ),
            ]),
                  ]),
          ],
        ),
      ),
    );
  }
}
