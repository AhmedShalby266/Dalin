// DALIN-HOME-V7: impeccable mobile focus screen — tabular timer, reset option, SafeArea & calm surfaces (2026-12-19).
// DALIN-HOME-V6: shipped with calm home design pack (2026-12-19).
/// Phase 7: focus timer with local tone (audioplayers) + wakelock.
/// Local asset only, no network streaming, no foreground service.
import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../main.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});
  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  static const _defaultSeconds = 25 * 60;
  static const _tabular = [FontFeature.tabularFigures()];

  final _player = AudioPlayer();
  Timer? _timer;
  int _secondsLeft = _defaultSeconds;
  bool _running = false;
  bool _busy = false;

  Future<void> _toggle() async {
    if (_busy) return;
    _busy = true;
    try {
      if (_running) {
        _timer?.cancel();
        _timer = null;
        try {
          await _player.pause();
        } finally {
          await WakelockPlus.disable();
        }
        if (mounted) setState(() => _running = false);
        return;
      }
      await WakelockPlus.enable();
      if (!mounted) {
        await WakelockPlus.disable();
        return;
      }
      try {
        await _player.setReleaseMode(ReleaseMode.loop);
        await _player.play(AssetSource('audio/focus_tone.wav'), volume: 0.25);
      } catch (_) {
        await WakelockPlus.disable();
        return;
      }
      if (!mounted) {
        await WakelockPlus.disable();
        return;
      }
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) {
          _timer?.cancel();
          return;
        }
        if (_secondsLeft <= 0) {
          _toggle();
          return;
        }
        setState(() => _secondsLeft--);
      });
      setState(() => _running = true);
    } finally {
      _busy = false;
    }
  }

  Future<void> _reset() async {
    if (_running) await _toggle();
    if (mounted) setState(() => _secondsLeft = _defaultSeconds);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _player.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final mm = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final ss = (_secondsLeft % 60).toString().padLeft(2, '0');
    final progress = 1.0 - (_secondsLeft / _defaultSeconds);

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(title: Text(ar ? 'تركيز' : 'Focus')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                decoration: BoxDecoration(
                  color: DalinColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: DalinColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      '$mm:$ss',
                      style: const TextStyle(
                        fontSize: 64,
                        height: 1.0,
                        fontWeight: FontWeight.w800,
                        color: DalinColors.textPrimary,
                        fontFeatures: _tabular,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: DalinColors.surfaceElevated,
                        valueColor:
                            const AlwaysStoppedAnimation(DalinColors.lime),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      ar
                          ? 'نغمة محلية هادئة، والشاشة تظل مضاءة أثناء التركيز فقط.'
                          : 'Local tone; screen stays awake only during focus.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: DalinColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _toggle,
                  icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                  label: Text(
                    _running
                        ? (ar ? 'إيقاف مؤقت' : 'Pause')
                        : (ar ? 'ابدأ الجلسة' : 'Start session'),
                  ),
                ),
              ),
              if (_secondsLeft != _defaultSeconds) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _reset,
                    child: Text(ar ? 'إعادة ضبط 25:00' : 'Reset to 25:00'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class FocusSection extends StatelessWidget {
  const FocusSection({super.key});
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DalinColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DalinColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ar ? 'التركيز' : 'Focus',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: DalinColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.timer_outlined, size: 18),
              label: Text(ar ? 'افتح مؤقت التركيز' : 'Open focus timer'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FocusScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
