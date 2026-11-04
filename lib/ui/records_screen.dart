import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../domain/format.dart';
import '../domain/models.dart';
import '../theme/moni_theme.dart';
import 'flows/add_entry_page.dart';
import 'flows/category_manager_page.dart';
import 'flows/manual_entry_page.dart';
import 'widgets.dart';
import '../app/moni_controller.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  TxType type = TxType.expense;
  int day = 1;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final entries = type == TxType.expense
        ? expenseByDay[day]
        : const [incomeEntry];
    final total = entries.fold<int>(0, (sum, item) => sum + item.amount);
    return ScreenScroll(
      children: [
        MoniHeader(
          subtitle: 'MANUAL LEDGER · 假資料',
          title: '記帳',
          action: AddCircleButton(
            onPressed: () => pushMoniPage(
              context,
              ManualEntryPage(dateLabel: ledgerDates[day]),
            ),
          ),
        ),
        MoniSegment(
          labels: const ['支出', '收入'],
          index: type == TxType.expense ? 0 : 1,
          onChanged: (index) => setState(
            () => type = index == 0 ? TxType.expense : TxType.income,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _Arrow(
              label: '‹',
              enabled: day > 0,
              onTap: () => setState(() => day -= 1),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    ledgerDates[day],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: MoniColors.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    '點選＋可新增至此日期',
                    style: TextStyle(fontSize: 9, color: MoniColors.faint),
                  ),
                ],
              ),
            ),
            _Arrow(
              label: '›',
              enabled: day < 2,
              onTap: () => setState(() => day += 1),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: MoniColors.yellowSoft,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                type == TxType.expense ? '當日支出' : '當日收入',
                style: const TextStyle(
                  fontSize: 11,
                  color: MoniColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '\$${formatMoney(total)}',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: MoniColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '共 ${entries.length} 筆 · 本地展示帳本',
                style: const TextStyle(fontSize: 10, color: MoniColors.muted),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 23, bottom: 10),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  '當日明細',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: MoniColors.ink,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => pushMoniPage(context, const CategoryManagerPage()),
                child: const Text(
                  '管理分類',
                  style: TextStyle(
                    fontSize: 11,
                    color: MoniColors.muted,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              GestureDetector(
                onTap: () => pushMoniPage(
                  context,
                  ManualEntryPage(dateLabel: ledgerDates[day]),
                ),
                child: const Text(
                  '＋ 手動新增',
                  style: TextStyle(
                    fontSize: 11,
                    color: MoniColors.blue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: MoniColors.line),
          ),
          child: Column(
            children: [
              for (var i = 0; i < entries.length; i++)
                _EntryRow(
                  entry: entries[i],
                  type: type,
                  divider: i < entries.length - 1,
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () => pushMoniPage(context, const AddEntryPage()),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: MoniColors.line),
            ),
            child: const Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: MoniColors.violetSoft,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: SizedBox(
                    width: 35,
                    height: 35,
                    child: Center(child: Text('✦')),
                  ),
                ),
                SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '想用一句話記帳？',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: MoniColors.ink,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        '打字、說話或傳照片，讓 Moni 整理',
                        style: TextStyle(fontSize: 10, color: MoniColors.muted),
                      ),
                    ],
                  ),
                ),
                Text(
                  '›',
                  style: TextStyle(fontSize: 24, color: MoniColors.faint),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: app.openReport,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MoniColors.soft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Text(
                  '本月支出 \$${formatMoney(16520)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: MoniColors.ink,
                  ),
                ),
                const Spacer(),
                const Text(
                  '查看完整報表　›',
                  style: TextStyle(
                    fontSize: 11,
                    color: MoniColors.blue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 24, bottom: 8),
          child: Text(
            '其他交易（假資料）',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: MoniColors.faint,
            ),
          ),
        ),
        for (final item in mockTransactions.take(2))
          Container(
            height: 42,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: MoniColors.line)),
            ),
            child: Row(
              children: [
                Text(item.icon),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 11,
                      color: MoniColors.muted,
                    ),
                  ),
                ),
                Text(
                  '-\$${formatMoney(item.amount)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: MoniColors.ink,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.label,
    required this.enabled,
    required this.onTap,
  });
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 32,
            height: 1,
            color: enabled ? MoniColors.ink : MoniColors.line,
          ),
        ),
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.entry,
    required this.type,
    required this.divider,
  });
  final DayEntry entry;
  final TxType type;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final sign = type == TxType.expense ? '-' : '+';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: divider
            ? const Border(bottom: BorderSide(color: MoniColors.line))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Color(entry.tint),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(entry.icon),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: MoniColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  entry.subtitle,
                  style: const TextStyle(fontSize: 10, color: MoniColors.muted),
                ),
              ],
            ),
          ),
          Text(
            '$sign\$${formatMoney(entry.amount)}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: MoniColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
