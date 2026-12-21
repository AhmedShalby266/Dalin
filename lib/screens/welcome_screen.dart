import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../main.dart';
import '../state/app_state.dart';
import '../widgets/dalin_ui.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';

    return Scaffold(
      backgroundColor: DalinColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(22, 16, 22, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ar
                        ? 'Dalin · رفيق رحلة الوزن'
                        : 'Dalin · Weight Journey Companion',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: DalinColors.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: () => state.toggleLanguage(),
                    style: TextButton.styleFrom(
                      foregroundColor: DalinColors.lime,
                      minimumSize: const Size(48, 40),
                    ),
                    child: Text(
                      ar ? 'English' : 'العربية',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ar
                            ? 'رحلتك محفوظة،\nخطوة بخطوة.'
                            : 'Your journey saved,\nstep by step.',
                        style: const TextStyle(
                          fontSize: 34,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          color: DalinColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        ar
                            ? 'وجبات وماء ووزن والتزام في شاشة واحدة هادية، بالعربي والإنجليزي، وبياناتك محفوظة على جهازك.'
                            : 'Meals, water, weight, and adherence in one calm app — in Arabic and English, saved locally on your device.',
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: DalinColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      DalinListRow(
                        icon: Icons.verified_user_outlined,
                        title: ar ? 'خصوصية كاملة' : 'Complete privacy',
                        subtitle: ar
                            ? 'بياناتك على جهازك، وتقدر تبدأ من غير حساب'
                            : 'Your data stays on your device — start without an account',
                      ),
                      const Divider(color: DalinColors.border, height: 1),
                      DalinListRow(
                        icon: Icons.translate,
                        title: ar ? 'عربي وإنجليزي' : 'Arabic & English',
                        subtitle: ar
                            ? 'تبديل فوري للواجهة واتجاه RTL كامل'
                            : 'Instant interface switching with full RTL support',
                      ),
                      const Divider(color: DalinColors.border, height: 1),
                      DalinListRow(
                        icon: LucideIcons.trendingDown,
                        title: ar ? 'رحلة واضحة' : 'Clear journey',
                        subtitle: ar
                            ? 'هدف أسبوعي محسوب ومتابعة يومية هادية'
                            : 'Calculated weekly progress and calm daily tracking',
                      ),
                      const Divider(color: DalinColors.border, height: 1),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DalinPrimaryAction(
                label: ar ? 'ابدأ رحلتك النهارده' : 'Start your journey today',
                caption: ar
                    ? 'من غير حساب إجباري، في أقل من دقيقة'
                    : 'No account required — ready in under a minute',
                onPressed: () async {
                  if (onFinished != null) {
                    onFinished!();
                  } else {
                    await state.completeOnboarding();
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
