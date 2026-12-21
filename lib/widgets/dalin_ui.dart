import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../logic.dart';
import '../main.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: DalinColors.textPrimary,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 14,
              color: DalinColors.textSecondary,
              fontFeatures: DalinFormat.tabular,
            ),
          ),
        ],
      ],
    );
  }
}

/// Minimalist divider-list row with leading lime icon, title/subtitle, and trailing text or widget.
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
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 4),
      child: Row(
        children: [
          Icon(icon, color: DalinColors.lime, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: DalinColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: DalinColors.textSecondary,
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
                color: accentTrailing
                    ? DalinColors.lime
                    : DalinColors.textPrimary,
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

/// Primary lime CTA button with optional quiet caption underneath.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: busy ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: DalinColors.lime,
            foregroundColor: DalinColors.onLime,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: DalinColors.onLime,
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
            style: const TextStyle(
              fontSize: 12,
              color: DalinColors.textMuted,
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
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: DalinColors.border,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}
