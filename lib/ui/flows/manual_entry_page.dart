import 'package:flutter/material.dart';

import '../../app/moni_controller.dart';
import '../../domain/models.dart';
import '../../theme/moni_theme.dart';
import '../widgets.dart';
import 'category_manager_page.dart';

class ManualEntryPage extends StatefulWidget {
  const ManualEntryPage({super.key, required this.dateLabel});

  final String dateLabel;

  @override
  State<ManualEntryPage> createState() => _ManualEntryPageState();
}

class _ManualEntryPageState extends State<ManualEntryPage> {
  TxType type = TxType.expense;
  String categoryId = 'food';
  String amount = '';
  final _note = TextEditingController();
  bool saved = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _press(String key) {
    setState(() {
      if (key == '⌫') {
        if (amount.isNotEmpty) amount = amount.substring(0, amount.length - 1);
      } else if (key == '.' && amount.contains('.')) {
        return;
      } else if (amount.length < 9) {
        amount += key;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final categories = app.categories
        .where((item) => item.type == type)
        .toList();
    final selected =
        categories.where((item) => item.id == categoryId).firstOrNull ??
        (categories.isEmpty ? null : categories.first);
    return MoniPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: saved
            ? _Saved(
                dateLabel: widget.dateLabel,
                category: selected?.label ?? '分類',
                amount: amount,
              )
            : ListView(
                children: [
                  CloseBar(
                    title: '手動記帳',
                    onClose: () => Navigator.pop(context),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: MoniColors.mintSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        '展示',
                        style: TextStyle(
                          fontSize: 10,
                          color: MoniColors.mintText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  MoniSegment(
                    labels: const ['支出', '收入'],
                    index: type == TxType.expense ? 0 : 1,
                    onChanged: (index) => setState(() {
                      type = index == 0 ? TxType.expense : TxType.income;
                      categoryId = type == TxType.expense ? 'food' : 'salary';
                    }),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '▣　${widget.dateLabel}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: MoniColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(child: Text('分類', style: kGroup)),
                      GestureDetector(
                        onTap: () =>
                            pushMoniPage(context, const CategoryManagerPage()),
                        child: const Text(
                          '管理分類',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: MoniColors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = (constraints.maxWidth - 16) / 3;
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final item in categories)
                            GestureDetector(
                              onTap: () => setState(() => categoryId = item.id),
                              child: Container(
                                width: width,
                                height: 68,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: categoryId == item.id
                                      ? MoniColors.yellowSoft
                                      : MoniColors.soft,
                                  borderRadius: BorderRadius.circular(16),
                                  border: categoryId == item.id
                                      ? Border.all(color: MoniColors.yellow)
                                      : null,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      moniIcon(item.icon),
                                      size: 20,
                                      color: MoniColors.ink,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.label,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: MoniColors.ink,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 21),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '\$',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: MoniColors.ink,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        amount.isEmpty ? '0' : amount,
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                          color: MoniColors.ink,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _note,
                    style: const TextStyle(fontSize: 12, color: MoniColors.ink),
                    decoration: InputDecoration(
                      hintText: '備註（例如：午餐拉麵）',
                      hintStyle: const TextStyle(
                        color: MoniColors.faint,
                        fontSize: 12,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                      ),
                      constraints: const BoxConstraints(minHeight: 46),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: MoniColors.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: MoniColors.ink),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const keys = [
                        '1',
                        '2',
                        '3',
                        '4',
                        '5',
                        '6',
                        '7',
                        '8',
                        '9',
                        '.',
                        '0',
                        '⌫',
                      ];
                      final width = (constraints.maxWidth - 24) / 4;
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final key in keys)
                            GestureDetector(
                              onTap: () => _press(key),
                              child: Container(
                                width: width,
                                height: 43,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: key == '⌫'
                                      ? MoniColors.violetSoft
                                      : MoniColors.soft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  key,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: MoniColors.ink,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 17),
                  MoniPrimaryButton(
                    label: '確認加入帳本',
                    onPressed: amount.isEmpty
                        ? null
                        : () {
                            if (selected != null) app.bumpUsage(selected.id);
                            setState(() => saved = true);
                          },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
      ),
    );
  }
}

class _Saved extends StatelessWidget {
  const _Saved({
    required this.dateLabel,
    required this.category,
    required this.amount,
  });
  final String dateLabel;
  final String category;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CloseBar(title: '手動記帳', onClose: () => Navigator.pop(context)),
        const Spacer(),
        const SuccessMark(),
        const SizedBox(height: 17),
        const Text(
          '已加入帳本',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: MoniColors.ink,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          '$dateLabel · $category · \$${amount.isEmpty ? '0' : amount}',
          style: const TextStyle(fontSize: 13, color: MoniColors.muted),
        ),
        const SizedBox(height: 18),
        MoniPrimaryButton(
          label: '回到帳本',
          onPressed: () => Navigator.pop(context),
        ),
        const Spacer(flex: 2),
      ],
    );
  }
}
