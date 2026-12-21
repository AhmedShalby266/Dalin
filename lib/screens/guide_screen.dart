// DALIN-CALC-V3: calculator + ported code fixes on Ahmed current lib (2026-12-18).
import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../state/app_state.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.strings;
    final lang = state.language;

    final items = guideItems
        .where((item) => _filter == 'all' || item.category == _filter)
        .toList();

    Widget filterChip(String value, String label) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: 6),
        child: ChoiceChip(
          label: Text(label),
          selected: _filter == value,
          onSelected: (_) => setState(() => _filter = value),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.t('guide'))),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '💡 ${s.t('guideTitle')}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.t('guideSubtitle'),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                filterChip('all', s.t('all')),
                filterChip('protein', '🥩 ${s.t('protein')}'),
                filterChip('carb', '🥔 ${s.t('naturalCarb')}'),
                filterChip('fat', '🧈 ${s.t('naturalFat')}'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...items.map((item) {
            final icon = switch (item.category) {
              'protein' => '🥩',
              'carb' => '🥔',
              _ => '🧈',
            };
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$icon ${item.text(item.title, lang)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Chip(
                          label: Text(
                            item.text(item.priceTag, lang),
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${s.t('portion')}: ${item.text(item.portion, lang)}',
                    ),
                    Text(
                      item.text(item.value, lang),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '💡 ${item.text(item.tip, lang)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
