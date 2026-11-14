import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../data/moni_api.dart';
import '../domain/format.dart';
import '../domain/models.dart';
import '../theme/moni_theme.dart';
import 'flows/category_manager_page.dart';
import 'flows/manual_entry_page.dart';
import 'widgets.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  TxType type = TxType.expense;
  DateTime day = dateOnly(DateTime.now());
  DayLedger? data;
  String? error;

  /// 快速切換日期時，只採用最後一次請求的結果。
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = AppScope.read(context).api;
    final id = ++_requestId;
    if (error != null) setState(() => error = null);
    try {
      final result = await api.transactions(day, type);
      if (!mounted || id != _requestId) return;
      setState(() {
        data = result;
        error = null;
      });
    } on ApiException catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() => error = e.message);
    }
  }

  /// 換日期或收支類型：先清掉舊資料，避免畫面短暫顯示別天的金額。
  void _change({DateTime? newDay, TxType? newType}) {
    setState(() {
      if (newDay != null) day = dateOnly(newDay);
      if (newType != null) type = newType;
      data = null;
      error = null;
    });
    _load();
  }

  Future<void> _pickDay() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: day.isAfter(today) ? today : day,
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (picked != null) _change(newDay: picked);
  }

  Future<void> _openEntry() async {
    await pushMoniPage(context, ManualEntryPage(day: day));
    if (mounted) _load();
  }

  Future<void> _openCategories() async {
    await pushMoniPage(context, const CategoryManagerPage());
    if (mounted) _load();
  }

  Future<void> _confirmDelete(LedgerEntry entry) async {
    final api = AppScope.read(context).api;
    final ok = await showMoniConfirm(
      context,
      title: '刪除這筆帳？',
      message:
          '${entry.title}　\$${formatMoney(entry.amount)}\n刪除後就不會再算進今天和本月的合計。',
      confirmLabel: '刪除',
    );
    if (!ok || !mounted) return;
    try {
      await api.deleteTransaction(entry.id);
      if (mounted) _load();
    } on ApiException catch (e) {
      if (mounted) showMoniInfo(context, '沒有刪除成功', e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ledger = data;
    final today = dateOnly(DateTime.now());
    final isExpense = type == TxType.expense;
    return ScreenScroll(
      onRefresh: _load,
      children: [
        MoniHeader(
          subtitle: '我的帳本',
          title: '記帳',
          action: AddCircleButton(onPressed: _openEntry),
        ),
        MoniSegment(
          labels: const ['支出', '收入'],
          index: isExpense ? 0 : 1,
          onChanged: (index) =>
              _change(newType: index == 0 ? TxType.expense : TxType.income),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _Arrow(
              key: const Key('day-prev'),
              label: '‹',
              enabled: true,
              onTap: () => _change(newDay: day.subtract(const Duration(days: 1))),
            ),
            Expanded(
              child: GestureDetector(
                key: const Key('day-pick'),
                onTap: _pickDay,
                behavior: HitTestBehavior.opaque,
                child: Column(
                  children: [
                    Text(
                      formatDayWithHint(day, today),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: MoniColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      '點日期可以選其他天，點＋會記在這一天',
                      style: TextStyle(fontSize: 9, color: MoniColors.faint),
                    ),
                  ],
                ),
              ),
            ),
            _Arrow(
              key: const Key('day-next'),
              label: '›',
              enabled: day.isBefore(today),
              onTap: () => _change(newDay: day.add(const Duration(days: 1))),
            ),
          ],
        ),
        const SizedBox(height: 15),
        if (ledger == null)
          LoadStatus(error: error, onRetry: _load)
        else ...[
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
                  isExpense ? '當日支出' : '當日收入',
                  style: const TextStyle(
                    fontSize: 11,
                    color: MoniColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '\$${formatMoney(ledger.dayTotal)}',
                  key: const Key('day-total'),
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: MoniColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '共 ${ledger.items.length} 筆',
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
                  key: const Key('open-categories'),
                  onTap: _openCategories,
                  behavior: HitTestBehavior.opaque,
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
                  key: const Key('records-add'),
                  onTap: _openEntry,
                  behavior: HitTestBehavior.opaque,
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
            child: ledger.items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text(
                        '這天還沒有記帳',
                        key: Key('records-empty'),
                        style: TextStyle(fontSize: 12, color: MoniColors.muted),
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < ledger.items.length; i++)
                        _EntryRow(
                          entry: ledger.items[i],
                          divider: i < ledger.items.length - 1,
                          onLongPress: () => _confirmDelete(ledger.items[i]),
                        ),
                    ],
                  ),
          ),
          if (ledger.items.isNotEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                '長按一筆可以刪除',
                style: TextStyle(fontSize: 10, color: MoniColors.faint),
              ),
            ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MoniColors.soft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Text(
                  '${day.month} 月${isExpense ? '支出' : '收入'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: MoniColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '\$${formatMoney(ledger.monthTotal)}',
                  key: const Key('month-total'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: MoniColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    super.key,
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
    required this.divider,
    required this.onLongPress,
  });
  final LedgerEntry entry;
  final bool divider;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final sign = entry.type == TxType.expense ? '-' : '+';
    return GestureDetector(
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: Container(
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
                color: tintFromHex(entry.categoryColor),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                moniIcon(entry.categoryIcon),
                size: 20,
                color: MoniColors.ink,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: MoniColors.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${formatTime(entry.occurredAt)} · ${entry.categoryName} · ${entry.accountName}',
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
      ),
    );
  }
}
