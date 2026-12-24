import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../logic.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../streak/theme_prefs.dart';
import '../theme/app_theme.dart';
import '../widgets/dalin_ui.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _step = 0; // 0 = Welcome, 1 = Quick 20-second profile setup
  bool _initialized = false;

  final _nameCtrl = TextEditingController();
  final _currentWeightCtrl = TextEditingController();
  final _targetWeightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final state = AppStateScope.of(context);
    final j = state.currentJourney;
    _nameCtrl.text = j.name;
    _currentWeightCtrl.text = formatWeight(j.currentWeight);
    _targetWeightCtrl.text = formatWeight(j.targetWeight);
    _heightCtrl.text = formatWeight(state.calculatorProfile.heightCm);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _currentWeightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish(AppState state) async {
    if (widget.onFinished != null) {
      widget.onFinished!();
    } else {
      await state.completeOnboarding();
    }
  }

  Future<void> _saveQuickSetup(BuildContext context) async {
    final state = AppStateScope.of(context);
    final j = state.currentJourney;
    final name = _nameCtrl.text.trim();
    final curW = double.tryParse(_currentWeightCtrl.text.trim());
    final targetW = double.tryParse(_targetWeightCtrl.text.trim());
    final height = double.tryParse(_heightCtrl.text.trim());

    await state.updateJourneySettings(
      journeyId: j.id,
      name: name.isEmpty ? j.name : name,
      targetWeight:
          (targetW != null && targetW >= 35 && targetW <= 250) ? targetW : null,
    );
    if (curW != null &&
        curW >= 35 &&
        curW <= 250 &&
        (curW - j.currentWeight).abs() >= 0.05) {
      await state.addWeightEntry(
        j.id,
        WeightEntry(
          date: dateKey(DateTime.now()),
          weight: curW,
          energy: 'excellent',
        ),
      );
    }
    if (height != null && height >= 110 && height <= 230) {
      await state.updateCalculatorProfile(heightCm: height);
    }
    await _finish(state);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final t = AppTheme.tokens(context);
    final ar = state.language == 'ar';

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(22, 14, 22, 22),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _step == 0
                ? KeyedSubtree(
                    key: const ValueKey('welcome_intro'),
                    child: _buildIntroStep(context, state, t, ar),
                  )
                : KeyedSubtree(
                    key: const ValueKey('welcome_setup'),
                    child: _buildQuickSetupStep(context, state, t, ar),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroStep(
    BuildContext context,
    AppState state,
    DalinThemeTokens t,
    bool ar,
  ) {
    final themePrefs = context.watch<ThemePrefs>();
    final isDark = themePrefs.themeMode == ThemeMode.dark;

    Widget featureRow({
      required IconData icon,
      required Color iconColor,
      required Color iconBg,
      required String title,
      required String subtitle,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: iconColor, size: 21),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: t.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: t.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: t.primary,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: t.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  child: Image.asset(
                    'assets/images/dalin_logo.jpg',
                    width: 38,
                    height: 38,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      DalinIcons.calories,
                      color: t.onPrimary,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  ar ? 'دالين · Dalin' : 'Dalin',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: t.textPrimary,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () => themePrefs.toggleThemeMode(),
                  tooltip: ar
                      ? (isDark ? 'فاتح دافئ' : 'داكن Deep Teal')
                      : (isDark ? 'Warm Light' : 'Deep Teal Dark'),
                  style: IconButton.styleFrom(
                    backgroundColor: t.surface,
                    minimumSize: const Size(40, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: t.border),
                    ),
                  ),
                  icon: Icon(
                    isDark ? DalinIcons.lightMode : DalinIcons.darkMode,
                    size: 18,
                    color: t.primary,
                  ),
                ),
                const SizedBox(width: 6),
                TextButton(
                  onPressed: () => state.toggleLanguage(),
                  style: TextButton.styleFrom(
                    foregroundColor: t.primary,
                    minimumSize: const Size(44, 40),
                  ),
                  child: Text(
                    ar ? 'EN' : 'عربي',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: t.heroGradient,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: t.primary.withValues(alpha: 0.24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: t.emeraldSoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          ar
                              ? 'تغذية اقتصادية · بدون حساب إجباري'
                              : 'Smart nutrition · No forced login',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: t.emerald,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        ar
                            ? 'رحلتك محفوظة،\nخطوة بخطوة.'
                            : 'Your journey saved,\nstep by step.',
                        style: TextStyle(
                          fontSize: 32,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        ar
                            ? 'سعراتك، وجباتك المصرية بالجرام، الماء، الخطوات والصيام المتقطع في مكان واحد هادي، ومحفوظ على جهازك.'
                            : 'Calories, Egyptian foods by the gram, water, steps, and fasting in one calm local-first app.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                featureRow(
                  icon: DalinIcons.foodDb,
                  iconColor: t.primary,
                  iconBg: t.primarySoft,
                  title: ar
                      ? 'قاعدة أطعمة مصرية بالجرام'
                      : 'Egyptian foods by the gram',
                  subtitle: ar
                      ? '59 صنف مصري بدون إنترنت مع حساب السعرات والماكروز'
                      : '59 offline Egyptian foods with exact gram macros',
                ),
                Divider(color: t.border, height: 1),
                featureRow(
                  icon: DalinIcons.checkCircle,
                  iconColor: t.emerald,
                  iconBg: t.emeraldSoft,
                  title: ar ? 'خصوصية كاملة على جهازك' : 'Complete privacy',
                  subtitle: ar
                      ? 'ابدأ فوراً بدون حساب، مع نسخ احتياطي JSON وقت ما تحب'
                      : 'Start right away without an account, with JSON backup',
                ),
                Divider(color: t.border, height: 1),
                featureRow(
                  icon: DalinIcons.trendDown,
                  iconColor: t.amber,
                  iconBg: t.amberSoft,
                  title: ar ? 'رحلة وهدف واضح' : 'Clear journey & goal',
                  subtitle: ar
                      ? 'حلقة سعرات يومية، خطوات Health Connect، وصيام متقطع'
                      : 'Daily calorie ring, Health Connect steps & fasting',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => setState(() => _step = 1),
          style: FilledButton.styleFrom(
            backgroundColor: t.primary,
            foregroundColor: t.onPrimary,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Text(
            ar ? 'ابدأ رحلتك النهارده' : 'Start your journey today',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ar
              ? 'إعداد سريع في 20 ثانية · بدون تسجيل دخول'
              : 'Quick 20-second setup · No sign-in required',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: t.textMuted),
        ),
      ],
    );
  }

  Widget _buildQuickSetupStep(
    BuildContext context,
    AppState state,
    DalinThemeTokens t,
    bool ar,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => setState(() => _step = 0),
              icon: Icon(
                ar ? LucideIcons.arrowRight : LucideIcons.arrowLeft,
                color: t.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => _finish(state),
              child: Text(
                ar ? 'تخطي الآن' : 'Skip for now',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: t.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          ar ? 'اضبط أرقامك في 20 ثانية' : 'Quick 20-second setup',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: t.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          ar
              ? 'عشان نحسبلك السعرات والبروتين ومدة النزول على مقاسك'
              : 'So calories, protein, and timeline match your body',
          style: TextStyle(fontSize: 13, color: t.textSecondary),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: [
              TextField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: ar ? 'اسمك' : 'Your name',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _currentWeightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                        fontFeatures: DalinFormat.tabular,
                      ),
                      decoration: InputDecoration(
                        labelText: ar ? 'وزنك الحالي (كجم)' : 'Current (kg)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _targetWeightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                        fontFeatures: DalinFormat.tabular,
                      ),
                      decoration: InputDecoration(
                        labelText: ar ? 'الهدف (كجم)' : 'Target (kg)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _heightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontFeatures: DalinFormat.tabular),
                decoration: InputDecoration(
                  labelText: ar ? 'طولك (سم)' : 'Height (cm)',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => _saveQuickSetup(context),
          style: FilledButton.styleFrom(
            backgroundColor: t.primary,
            foregroundColor: t.onPrimary,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Text(
            ar ? 'احفظ وابدأ' : 'Save & start',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ar
              ? 'تقدر تعدّل أي رقم لاحقاً من الإعدادات أو الحاسبة'
              : 'You can edit any number later in Settings or Calculator',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: t.textMuted),
        ),
      ],
    );
  }
}
