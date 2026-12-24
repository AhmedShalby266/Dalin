import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../logic.dart';
import '../theme/app_theme.dart';

/// Shared typography and formatting helpers used across Dalin screens.
class DalinFormat {
  static const tabular = [FontFeature.tabularFigures()];

  static const arMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const enMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String time12(int hour, int minute, {required bool ar}) {
    final period = hour >= 12 ? (ar ? 'م' : 'PM') : (ar ? 'ص' : 'AM');
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  static String relativeDateTime(DateTime dt, {required bool ar}) {
    final t = time12(dt.hour, dt.minute, ar: ar);
    final isToday = dateKey(dt) == dateKey(DateTime.now());
    return isToday ? (ar ? 'النهارده $t' : 'Today $t') : '${dateKey(dt)} · $t';
  }
}

/// Consistent page title + subtle subtitle header matching the Dalin layout.
class DalinPageHeader extends StatelessWidget {
  const DalinPageHeader({
    super.key,
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.tokens(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: t.textPrimary,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 14,
              color: t.textSecondary,
              fontFeatures: DalinFormat.tabular,
            ),
          ),
        ],
      ],
    );
  }
}

/// Minimalist divider-list row with leading accent icon, title/subtitle, and trailing text or widget.
class DalinListRow extends StatelessWidget {
  const DalinListRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailingText,
    this.trailing,
    this.accentTrailing = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailingText;
  final Widget? trailing;
  final bool accentTrailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.tokens(context);
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 4),
      child: Row(
        children: [
          Icon(icon, color: t.primary, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: t.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: t.textSecondary,
                    fontFeatures: DalinFormat.tabular,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ] else if (trailingText != null) ...[
            const SizedBox(width: 12),
            Text(
              trailingText!,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: accentTrailing ? t.primary : t.textPrimary,
                fontFeatures: DalinFormat.tabular,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: content,
    );
  }
}

/// Primary CTA button with optional quiet caption underneath.
class DalinPrimaryAction extends StatelessWidget {
  const DalinPrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.caption,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? caption;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.tokens(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: busy ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: t.primary,
            foregroundColor: t.onPrimary,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: busy
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: t.onPrimary,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
        ),
        if (caption != null && caption!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            caption!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: t.textMuted,
              fontFeatures: DalinFormat.tabular,
            ),
          ),
        ],
      ],
    );
  }
}

/// Standard modal bottom-sheet drag handle.
class DalinSheetHandle extends StatelessWidget {
  const DalinSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.tokens(context);
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: t.border,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}

/// Circular icon badge styled after the Deep Teal Settings design (#10292F dark / #ECFDF5 light).
class DalinCircleIcon extends StatelessWidget {
  const DalinCircleIcon({
    super.key,
    required this.icon,
    this.size = 48,
    this.iconSize = 22,
    this.iconColor,
    this.backgroundColor,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color? iconColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.tokens(context);
    final bg = backgroundColor ??
        (t.isDark ? AppPalette.darkSurfaceElevated : AppPalette.emeraldSoftLight);
    final fg = iconColor ??
        (t.isDark ? AppPalette.darkTextPrimary : AppPalette.emeraldLight);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: fg, size: iconSize),
    );
  }
}

/// Smooth pill toggle matching the Deep Teal reference (#7CC84A on, #0D2A31 + #4D6A70 off).
class DalinPillSwitch extends StatelessWidget {
  const DalinPillSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.tokens(context);
    final trackOn = t.emerald;
    final trackOff =
        t.isDark ? AppPalette.darkToggleOffTrack : AppPalette.lightInputFill;
    final borderOff =
        t.isDark ? AppPalette.darkToggleOffBorder : AppPalette.lightInputBorder;
    final knobOff =
        t.isDark ? AppPalette.darkToggleKnobOff : AppPalette.lightTextMuted;

    return Semantics(
      toggled: value,
      button: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: 56,
            height: 34,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: value ? trackOn : trackOff,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: value ? trackOn : borderOff,
                width: 2.0,
              ),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: value ? Colors.white : knobOff,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Connected green indicator dot with a soft halo (#7CC84A in dark / #047857 in light).
class DalinStatusDot extends StatelessWidget {
  const DalinStatusDot({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.tokens(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: t.emerald,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: t.emerald.withValues(alpha: 0.25),
                spreadRadius: 3.5,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: t.emerald,
          ),
        ),
      ],
    );
  }
}

