import 'package:flutter/material.dart';

import '../../app/moni_controller.dart';
import '../../data/moni_api.dart';
import '../../domain/format.dart';
import '../../domain/models.dart';
import '../../theme/moni_theme.dart';
import '../widgets.dart';
import 'category_manager_page.dart';

class ManualEntryPage extends StatefulWidget {
  const ManualEntryPage({super.key, required this.day});

  /// 這筆帳記在哪一天。
  final DateTime day;

  @override
  State<ManualEntryPage> createState() => _ManualEntryPageState();
}

class _ManualEntryPageState extends State<ManualEntryPage> {
  TxType type = TxType.expense;
  String? categoryId;
  String amount = '';
  final _title = TextEditingController();
  bool busy = false;
  LedgerEntry? saved;

  @override
  void initState() {
    super.initState();
    final app = AppScope.read(context);
    if (app.categories.isEmpty) app.loadCategories();
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _press(String key) {
    setState(() {
      if (key == '⌫') {
        if (amount.isNotEmpty) amount = amount.substring(0, amount.length - 1);
        return;
      }
      if (key == '.') {
        if (amount.contains('.')) return;
        amount = amount.isEmpty ? '0.' : '$amount.';
        return;
      }
      final dot = amount.indexOf('.');
      if (dot >= 0 && amount.length - dot > 2) return; // 最多兩位小數
      if (amount.length >= 9) return;
      // 避免 007 這種開頭。
      amount = amount == '0' ? key : '$amount$key';
    });
  }

  double? get _amountValue => double.tryParse(amount);

  bool get _canSave {
    final value = _amountValue;
    return !busy && value != null && value > 0;
  }

  Future<void> _save(LedgerCategory category) async {
    final app = AppScope.read(context);
    setState(() => busy = true);
    final now = DateTime.now();
    final day = widget.day;
    final typed = _title.text.trim();
    try {
      final entry = await app.api.createTransaction(
        categoryId: category.id,
        type: type,
        amount: amount.endsWith('.') ? amount.substring(0, amount.length - 1) : amount,
        // 沒填標題就用分類名稱，API 要求標題不能空白。
        title: typed.isEmpty ? category.name : typed,
        occurredAt: DateTime(
          day.year,
          day.month,
          day.day,
          now.hour,
          now.minute,
          now.second,
        ),
      );
      if (!mounted) return;
      setState(() {
        busy = false;
        saved = entry;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      showMoniInfo(context, '沒有記成功', e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final categories = app.categoriesFor(type);
    final selected =
        categories.where((item) => item.id == categoryId).firstOrNull ??
        categories.firstOrNull;
    final dateLabel = formatDayWithHint(widget.day, DateTime.now());
    final done = saved;
    return MoniPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: done != null
            ? _Saved(entry: done, dateLabel: dateLabel)
            : ListView(
                children: [
                  CloseBar(
                    title: '手動記帳',
                    onClose: () => Navigator.pop(context),
                  ),
                  const SizedBox(height: 14),
                  MoniSegment(
                    labels: const ['支出', '收入'],
                    index: type == TxType.expense ? 0 : 1,
                    onChanged: (index) => setState(() {
                      type = index == 0 ? TxType.expense : TxType.income;
                      categoryId = null;
                    }),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '▣　$dateLabel',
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
                        behavior: HitTestBehavior.opaque,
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
                  if (categories.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: Text(
                        '還沒有分類，先到「管理分類」新增一個。',
                        key: Key('entry-no-categories'),
                        style: TextStyle(fontSize: 12, color: MoniColors.muted),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = (constraints.maxWidth - 16) / 3;
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final item in categories)
                              GestureDetector(
                                key: Key('category-${item.id}'),
                                onTap: () => setState(() => categoryId = item.id),
                                child: Container(
                                  width: width,
                                  height: 68,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected?.id == item.id
                                        ? MoniColors.yellowSoft
                                        : MoniColors.soft,
                                    borderRadius: BorderRadius.circular(16),
                                    border: selected?.id == item.id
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
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        child: Text(
                                          item.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: MoniColors.ink,
                                            fontWeight: FontWeight.w700,
                                          ),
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
                        key: const Key('entry-amount'),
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
                    key: const Key('entry-title'),
                    controller: _title,
                    maxLength: 80,
                    style: const TextStyle(fontSize: 12, color: MoniColors.ink),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '備註（選填，例如：午餐拉麵）',
                      hintStyle: const TextStyle(
                        color: MoniColors.faint,
                        fontSize: 12,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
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
                              key: Key('key-$key'),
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
                    key: const Key('entry-save'),
                    label: busy ? '儲存中…' : '確認加入帳本',
                    onPressed: _canSave && selected != null
                        ? () => _save(selected)
                        : null,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
      ),
    );
  }
}

class _Saved extends StatelessWidget {
  const _Saved({required this.entry, required this.dateLabel});
  final LedgerEntry entry;
  final String dateLabel;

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
          key: Key('entry-saved'),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: MoniColors.ink,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          '$dateLabel · ${entry.categoryName} · \$${formatMoney(entry.amount)}',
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
