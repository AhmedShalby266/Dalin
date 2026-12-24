import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../main.dart';
import '../state/app_state.dart';
import '../widgets/dalin_ui.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String? _draftLang;

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
    final state = AppStateScope.of(context);
    final selectedLang = _draftLang ?? state.language;
    final ar = selectedLang == 'ar';
    final monthIndex = DateTime.now().month - 1;
    final monthSample =
        ar ? DalinFormat.arMonths[monthIndex] : DalinFormat.enMonths[monthIndex];

    Widget pillOption(String code, String label) {
      final active = selectedLang == code;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _draftLang = code),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? DalinColors.lime : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: active ? DalinColors.onLime : DalinColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(backgroundColor: DalinColors.bg, elevation: 0),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DalinPageHeader(
                title: 'اللغة · Language',
                subtitle: ar ? 'واجهة التطبيق كاملة' : 'Entire app interface',
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: DalinColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: DalinColors.border),
                ),
                child: Row(
                  children: [
                    pillOption('ar', 'العربية'),
                    pillOption('en', 'English'),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    DalinListRow(
                      icon: Icons.translate,
                      title: ar ? 'اتجاه الواجهة' : 'Layout direction',
                      subtitle: ar
                          ? 'يمين لليسار مع العربية'
                          : 'Left-to-right for English',
                      trailingText: ar ? 'RTL' : 'LTR',
                    ),
                    Divider(color: DalinColors.border, height: 1),
                    DalinListRow(
                      icon: Icons.language,
                      title: ar ? 'الأرقام والوحدات' : 'Numbers & units',
                      subtitle: ar ? 'كيلو وسعرة' : 'Kilograms & calories',
                      trailingText: ar ? 'متري' : 'Metric',
                    ),
                    Divider(color: DalinColors.border, height: 1),
                    DalinListRow(
                      icon: LucideIcons.calendarCheck,
                      title: ar ? 'التاريخ' : 'Dates',
                      subtitle: ar ? 'أسماء عربية' : 'English month names',
                      trailingText: monthSample,
                    ),
                    Divider(color: DalinColors.border, height: 1),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              DalinPrimaryAction(
                label: ar ? 'احفظ اللغة' : 'Save language',
                caption: ar ? 'تتطبق على كل الشاشات' : 'Applies across all screens',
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
