// DALIN-V12: persistent weekly Shopping List screen with strikethrough checkmarks, add-item bottom sheet, and live count.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../main.dart';
import '../state/app_state.dart';

class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key});

  static const _tabular = [FontFeature.tabularFigures()];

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

  Future<void> _showAddItemSheet(BuildContext context) async {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: DalinColors.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  ar ? 'أضف صنف جديد' : 'Add shopping item',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: DalinColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: ar ? 'اسم الصنف' : 'Item name',
                    hintText: ar ? 'مثال: جبن قريش' : 'e.g. Cottage cheese',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyCtrl,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: ar ? 'الكمية (اختياري)' : 'Quantity (optional)',
                    hintText: ar ? 'مثال: 500 جم' : 'e.g. 500 g',
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    await state.addShoppingItem(
                      name: nameCtrl.text,
                      quantity: qtyCtrl.text,
                    );
                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  },
                  child: Text(ar ? 'إضافة للقائمة' : 'Add to list'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    qtyCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final items = state.shoppingList;
    final checkedCount = items.where((e) => e.checked).length;
    final now = DateTime.now();
    final weekLabel = ar
        ? 'أسبوع ${now.day} ${_arMonths[now.month - 1]}'
        : 'Week of ${_enMonths[now.month - 1]} ${now.day}';

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(
        backgroundColor: DalinColors.bg,
        elevation: 0,
        actions: [
          if (checkedCount > 0)
            TextButton(
              onPressed: () => state.clearCheckedShoppingItems(),
              child: Text(
                ar ? 'مسح اللي اتجاب' : 'Clear done',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ar ? 'قائمة التسوق' : 'Shopping list',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                weekLabel,
                style: const TextStyle(
                  fontSize: 14,
                  color: DalinColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          ar
                              ? 'القائمة فاضية — أضف أول صنف تحت'
                              : 'Your list is empty — add your first item below',
                          style: const TextStyle(
                            fontSize: 14,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(
                          color: DalinColors.border,
                          height: 1,
                        ),
                        itemBuilder: (context, i) {
                          final item = items[i];
                          return Dismissible(
                            key: ValueKey(item.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: AlignmentDirectional.centerEnd,
                              padding:
                                  const EdgeInsetsDirectional.only(end: 16),
                              color: DalinColors.dangerSoft,
                              child: const Icon(
                                LucideIcons.trash2,
                                color: DalinColors.danger,
                                size: 20,
                              ),
                            ),
                            onDismissed: (_) =>
                                state.deleteShoppingItem(item.id),
                            child: InkWell(
                              onTap: () => state.toggleShoppingItem(item.id),
                              borderRadius: BorderRadius.circular(14),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 4,
                                ),
                                child: Row(
                                  children: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 160),
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: item.checked
                                            ? DalinColors.lime
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: item.checked
                                              ? DalinColors.lime
                                              : DalinColors.border,
                                          width: 1.6,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: item.checked
                                          ? const Icon(
                                              LucideIcons.check,
                                              size: 16,
                                              color: DalinColors.onLime,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: item.checked
                                                  ? DalinColors.textMuted
                                                  : DalinColors.textPrimary,
                                              decoration: item.checked
                                                  ? TextDecoration.lineThrough
                                                  : TextDecoration.none,
                                            ),
                                          ),
                                          if (item.quantity.isNotEmpty) ...[
                                            const SizedBox(height: 3),
                                            Text(
                                              item.quantity,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color:
                                                    DalinColors.textSecondary,
                                                fontFeatures: _tabular,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: ar ? 'حذف' : 'Delete',
                                      onPressed: () =>
                                          state.deleteShoppingItem(item.id),
                                      icon: const Icon(
                                        LucideIcons.trash2,
                                        size: 17,
                                        color: DalinColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => _showAddItemSheet(context),
                style: FilledButton.styleFrom(
                  backgroundColor: DalinColors.lime,
                  foregroundColor: DalinColors.onLime,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  ar ? 'أضف صنف جديد' : 'Add new item',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ar
                    ? '$checkedCount من ${items.length} اتجابوا'
                    : '$checkedCount of ${items.length} bought',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: DalinColors.textMuted,
                  fontFeatures: _tabular,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
