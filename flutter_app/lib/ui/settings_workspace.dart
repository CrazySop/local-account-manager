import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/language.dart';
import 'app_motion.dart';
import 'app_theme.dart';
import 'liquid_glass.dart';
import 'vault_tools.dart';
import 'ward_icons.dart';

/// Session status and three in-place drawers. Only the open drawer accepts input.
class SettingsWorkspace extends StatefulWidget {
  const SettingsWorkspace({
    super.key,
    required this.path,
    required this.onLock,
    required this.onPassword,
    required this.onTool,
    required this.onExport,
    required this.onImport,
    required this.onLicenses,
    this.onBrowser,
  });

  final String path;
  final VoidCallback? onBrowser;
  final VoidCallback onLock, onPassword, onExport, onImport, onLicenses;
  final ValueChanged<VaultTool> onTool;

  @override
  State<SettingsWorkspace> createState() => _SettingsWorkspaceState();
}

class _SettingsWorkspaceState extends State<SettingsWorkspace> {
  int? _open = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget drawer(int index, String title, Widget body) => _DrawerSection(
      number: '0${index + 1}',
      title: title,
      expanded: _open == index,
      onTap: () => setState(() => _open = _open == index ? null : index),
      body: body,
    );
    final tools = Column(
      children: [
        drawer(
          0,
          context.l10n.tools,
          Column(
            children: [
              _ActionRow(
                VaultTool.passwords.icon,
                context.l10n.audit,
                context.l10n.auditHint,
                () => widget.onTool(VaultTool.passwords),
              ),
              _ActionRow(
                Icons.restore_from_trash_outlined,
                context.l10n.trash,
                context.l10n.trashHint,
                () => widget.onTool(VaultTool.trash),
              ),
              _ActionRow(WardIcons.rekey, context.l10n.changeMaster, context.l10n.changeHint, widget.onPassword),
              if (widget.onBrowser case final action?)
                _ActionRow(Icons.web_outlined, context.l10n.browserLink, context.l10n.browserHint, action),
            ],
          ),
        ),
        drawer(
          1,
          context.l10n.encryptedBackup,
          Column(
            children: [
              _ActionRow(Icons.file_upload_outlined, context.l10n.exportBackup, context.l10n.exportHint, widget.onExport),
              _ActionRow(Icons.file_download_outlined, context.l10n.importBackup, context.l10n.importHint, widget.onImport),
            ],
          ),
        ),
        drawer(
          2,
          context.l10n.storage,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.fileOnDevice, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 5),
                    SelectableText(widget.path, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              _ActionRow(Icons.description_outlined, context.l10n.licenses, context.l10n.licenseHint, widget.onLicenses),
            ],
          ),
        ),
      ],
    );
    final session = _SessionCard(onLock: widget.onLock);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 956),
            child: LayoutBuilder(
              builder: (context, box) {
                if (box.maxWidth < 680 || MediaQuery.textScalerOf(context).scale(14) > 21) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [session, const SizedBox(height: 8), tools],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: (box.maxWidth * 0.32).clamp(238.0, 300.0), child: session),
                    const SizedBox(width: 12),
                    Expanded(child: tools),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.onLock});
  final VoidCallback onLock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    const ink = AppColors.vaultPaper;
    const mint = AppColors.vaultMint;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.brightness == Brightness.dark ? AppColors.vaultNight : AppColors.vaultInk,
            AppColors.vaultPine,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 5,
              children: [
                Text(context.l10n.session, style: text.titleSmall!.copyWith(color: ink)),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: mint.withValues(alpha: .42)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    child: Text(context.l10n.unlocked, style: text.labelMedium!.copyWith(color: mint)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '15',
                              style: text.displaySmall!.copyWith(
                                color: ink,
                                fontSize: 44,
                                height: 1.12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: -1.4,
                              ),
                            ),
                            TextSpan(
                              text: context.l10n.minutes,
                              style: text.bodyMedium!.copyWith(color: mint),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(context.l10n.idleLock, style: text.bodySmall!.copyWith(color: mint)),
                    ],
                  ),
                ),
                if (MediaQuery.textScalerOf(context).scale(14) <= 21) const _VaultDial(),
              ],
            ),
            const SizedBox(height: 8),
            Divider(color: mint.withValues(alpha: .24)),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: ink,
                  alignment: Alignment.centerLeft,
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: onLock,
                icon: const Icon(WardIcons.lock, size: 17),
                label: Text(context.l10n.lock),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A mechanical seal, not a live countdown or a security score.
class _VaultDial extends StatelessWidget {
  const _VaultDial();

  @override
  Widget build(BuildContext context) {
    Widget dial(double t) => CustomPaint(size: const Size.square(52), painter: _DialPainter(t));
    return ExcludeSemantics(
      child: AppMotion.reduced(context)
          ? dial(1)
          : TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 520),
              curve: AppMotion.unfold,
              tween: Tween(begin: 0, end: 1),
              builder: (_, t, _) => dial(t),
            ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 2;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, r, p..color = AppColors.vaultMint.withValues(alpha: .43));
    for (var i = 0; i < 32; i++) {
      final a = math.pi * i / 16;
      final v = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        center + v * (r - (i % 4 == 0 ? 6 : 3)),
        center + v * (r - 1),
        p..color = AppColors.vaultMint.withValues(alpha: i % 4 == 0 ? .82 : .38),
      );
    }
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate((t - 1) * 1.65);
    p
      ..color = AppColors.vaultMint
      ..strokeWidth = 1.6;
    canvas.drawCircle(Offset.zero, r * .62, p);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r * .72),
      -2.55,
      1.58,
      false,
      p..strokeWidth = 2.5,
    );
    canvas.drawLine(
      const Offset(-7, 7),
      const Offset(7, -7),
      p
        ..color = AppColors.vaultPaper
        ..strokeWidth = 4,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) => oldDelegate.t != t;
}

class _DrawerSection extends StatelessWidget {
  const _DrawerSection({
    required this.number,
    required this.title,
    required this.expanded,
    required this.onTap,
    required this.body,
  });
  final String number, title;
  final bool expanded;
  final VoidCallback onTap;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget header(double t) => Semantics(
      button: true,
      expanded: expanded,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            if (t > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: VaultLens(
                    base: Color.lerp(scheme.surface, scheme.primary, .13 * t)!,
                    glint: scheme.surface,
                    radius: 7 + t * 13,
                    pressure: t,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color.lerp(scheme.surfaceContainerHighest, scheme.primary, t),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        child: Text(
                          number,
                          style: theme.textTheme.labelMedium!.copyWith(
                            color: Color.lerp(scheme.onSurface, scheme.onPrimary, t),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
                  Transform.rotate(
                    angle: t * math.pi,
                    child: Icon(Icons.expand_more, color: scheme.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    // One retargetable value drives height, position, tint and chevron, even on reversal.
    Widget frame(double t, Widget? child) => Padding(
      padding: EdgeInsets.symmetric(vertical: 1.5 + 5.0 * t),
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(7 + 13 * t),
          side: BorderSide(color: Color.lerp(scheme.outline, scheme.primary, t * .48)!),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            header(t),
            if (t > 0)
              ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: t,
                  child: Transform.translate(
                    offset: Offset(0, -14 * (1 - t)),
                    child: Opacity(opacity: t, child: child),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    final content = ExcludeFocus(
      excluding: !expanded,
      child: ExcludeSemantics(
        excluding: !expanded,
        child: IgnorePointer(ignoring: !expanded, child: body),
      ),
    );
    final value = expanded ? 1.0 : 0.0;
    if (AppMotion.reduced(context)) return frame(value, content);
    return TweenAnimationBuilder<double>(
      duration: AppMotion.reveal,
      curve: AppMotion.unfold,
      tween: Tween(begin: value, end: value),
      child: content,
      builder: (_, t, child) => frame(t, child),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow(this.icon, this.title, this.detail, this.onTap);
  final IconData icon;
  final String title, detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: scheme.onSurface),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(detail, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Icon(Icons.chevron_right, size: 18, color: theme.listTileTheme.iconColor),
            ],
          ),
        ),
      ),
    );
  }
}
