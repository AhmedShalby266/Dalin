// DALIN-HOME-V7: impeccable mobile lock screen — dark neutral surface, SafeArea & 48dp buttons (2026-12-19).
// DALIN-HOME-V6: shipped with calm home design pack (2026-12-19).
/// Phase 8: optional biometric lock (local_auth).
/// Off by default; never blocks access to data if biometrics fail
/// (fallback button always available). No MANAGE_EXTERNAL_STORAGE and
/// no READ_STEPS permission are declared — see PHASE8 docs.
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/dalin_ui.dart';

class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;
  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> {
  bool _locked = false;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final enabled = prefs.getBool('streak_lock') ?? false;
    if (!enabled) {
      setState(() => _checked = true);
      return;
    }
    setState(() {
      _locked = true;
      _checked = true;
    });
    await _unlock();
  }

  Future<void> _unlock() async {
    try {
      final auth = LocalAuthentication();
      final ok = await auth.authenticate(
        localizedReason: 'Unlock Dalin / افتح Dalin',
        options: const AuthenticationOptions(biometricOnly: false),
      );
      if (ok && mounted) setState(() => _locked = false);
    } catch (_) {
      // Stay locked with fallback button visible.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) return const SizedBox.shrink();
    if (!_locked) return widget.child;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: DalinColors.bg,
      ),
      home: Scaffold(
        backgroundColor: DalinColors.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: DalinColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: DalinColors.border),
                  ),
                  child: Icon(
                    Icons.lock_outline,
                    size: 32,
                    color: DalinColors.lime,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'DALIN',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: DalinColors.textPrimary,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _unlock,
                    style: FilledButton.styleFrom(
                      backgroundColor: DalinColors.lime,
                      foregroundColor: DalinColors.onLime,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Unlock / فتح',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => setState(() => _locked = false),
                    style: TextButton.styleFrom(
                      foregroundColor: DalinColors.textSecondary,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text(
                      'Continue without biometric / متابعة بدون بصمة',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LockSection extends StatefulWidget {
  const LockSection({super.key});
  @override
  State<LockSection> createState() => _LockSectionState();
}

class _LockSectionState extends State<LockSection> {
  bool _enabled = false;
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _enabled = p.getBool('streak_lock') ?? false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final t = AppTheme.tokens(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: t.border,
          width: t.isDark ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () async {
          final next = !_enabled;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('streak_lock', next);
          if (mounted) setState(() => _enabled = next);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              const DalinCircleIcon(
                icon: Icons.fingerprint_rounded,
                size: 48,
                iconSize: 24,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ar ? 'قفل التطبيق بالبصمة' : 'App lock',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: t.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      ar
                          ? 'طلب البصمة أو الوجه عند فتح التطبيق لحماية بياناتك'
                          : 'Require fingerprint or face unlock when opening Dalin',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              DalinPillSwitch(
                value: _enabled,
                onChanged: (v) async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('streak_lock', v);
                  if (mounted) setState(() => _enabled = v);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
