import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../logic.dart';
import '../main.dart';
import '../models.dart';
import '../state/app_state.dart';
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
    final ar = state.language == 'ar';

    return Scaffold(
      backgroundColor: DalinColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(22, 16, 22, 22),
          child: _step == 0
              ? _buildIntroStep(state, ar)
              : _buildQuickSetupStep(context, state, ar),
        ),
      ),
    );
  }

  Widget _buildIntroStep(AppState state, bool ar) {
    return Column(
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
          onPressed: () => setState(() => _step = 1),
        ),
      ],
    );
  }

  Widget _buildQuickSetupStep(BuildContext context, AppState state, bool ar) {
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
                color: DalinColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => _finish(state),
              child: Text(
                ar ? 'تخطي الآن' : 'Skip for now',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: DalinColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DalinPageHeader(
          title: ar ? 'اضبط أرقامك في 20 ثانية' : 'Quick 20-second setup',
          subtitle: ar
              ? 'عشان نحسبلك السعرات والبروتين ومدة النزول على مقاسك'
              : 'So calories, protein, and timeline match your body',
        ),
        const SizedBox(height: 22),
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
        DalinPrimaryAction(
          label: ar ? 'احفظ وابدأ' : 'Save & start',
          caption: ar
              ? 'تقدر تعدّل أي رقم لاحقاً من الإعدادات أو الحاسبة'
              : 'You can edit any number later in Settings or Calculator',
          onPressed: () => _saveQuickSetup(context),
        ),
      ],
    );
  }
}
