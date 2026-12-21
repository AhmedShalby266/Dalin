// DALIN-V12: dedicated Language settings sub-screen with segmented Arabic/English pill and RTL/unit details.
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../main.dart';
import '../state/app_state.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String? _draftLang;

  static const _arMonths = [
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

  static const _enMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final selectedLang = _draftLang ?? state.language;
    final ar = selectedLang == 'ar';
    final nowMonth = DateTime.now().month - 1;
    final monthSample = ar ? _arMonths[nowMonth] : _enMonths[nowMonth];

    Widget infoRow({
      required IconData icon,
      required String title,
      required String subtitle,
      required String value,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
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
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: DalinColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(
        backgroundColor: DalinColors.bg,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'اللغة · Language',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ar ? 'واجهة التطبيق كاملة' : 'Entire app interface',
                style: const TextStyle(
                  fontSize: 14,
                  color: DalinColors.textSecondary,
                ),
              ),
              const SizedBox(height: 22),

              // Segmented pill toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: DalinColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: DalinColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _draftLang = 'ar'),
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selectedLang == 'ar'
                                ? DalinColors.lime
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'العربية',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: selectedLang == 'ar'
                                  ? DalinColors.onLime
                                  : DalinColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _draftLang = 'en'),
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selectedLang == 'en'
                                ? DalinColors.lime
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'English',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: selectedLang == 'en'
                                  ? DalinColors.onLime
                                  : DalinColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    infoRow(
                      icon: Icons.translate,
                      title: ar ? 'اتجاه الواجهة' : 'Layout direction',
                      subtitle: ar
                          ? 'يمين لليسار مع العربية'
                          : 'Left-to-right for English',
                      value: ar ? 'RTL' : 'LTR',
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    infoRow(
                      icon: Icons.language,
                      title: ar ? 'الأرقام والوحدات' : 'Numbers & units',
                      subtitle: ar ? 'كيلو وسعرة' : 'Kilograms & calories',
                      value: ar ? 'متري' : 'Metric',
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    infoRow(
                      icon: LucideIcons.calendarCheck,
                      title: ar ? 'التاريخ' : 'Dates',
                      subtitle: ar ? 'أسماء عربية' : 'English month names',
                      value: monthSample,
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  await state.setLanguage(selectedLang);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          selectedLang == 'ar'
                              ? 'تم حفظ اللغة العربية'
                              : 'Language set to English',
                        ),
                      ),
                    );
                    Navigator.of(context).pop();
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: DalinColors.lime,
                  foregroundColor: DalinColors.onLime,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  ar ? 'احفظ اللغة' : 'Save language',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ar ? 'تتطبق على كل الشاشات' : 'Applies across all screens',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: DalinColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
