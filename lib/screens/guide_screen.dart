import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/seed_data.dart';
import '../main.dart';
import '../state/app_state.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  String _filter = 'all';

  IconData _iconFor(String category) {
    switch (category) {
      case 'protein':
        return LucideIcons.egg;
      case 'carb':
        return LucideIcons.wheat;
      default:
        return LucideIcons.droplets;
    }
  }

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
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: _filter == value,
          showCheckmark: false,
          onSelected: (_) => setState(() => _filter = value),
        ),
      );
    }

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(title: Text(s.t('guide'))),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
        children: [
          Text(
            s.t('guideTitle'),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: DalinColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            s.t('guideSubtitle'),
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: DalinColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                filterChip('all', s.t('all')),
                filterChip('protein', s.t('protein')),
                filterChip('carb', s.t('naturalCarb')),
                filterChip('fat', s.t('naturalFat')),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DalinColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: DalinColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _iconFor(item.category),
                        size: 18,
                        color: DalinColors.lime,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.text(item.title, lang),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: DalinColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: DalinColors.limeSoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          item.text(item.priceTag, lang),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: DalinColors.lime,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${s.t('portion')}: ${item.text(item.portion, lang)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: DalinColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.text(item.value, lang),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: DalinColors.lime,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.text(item.tip, lang),
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: DalinColors.body,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
