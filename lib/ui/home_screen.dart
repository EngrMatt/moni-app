import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../data/moni_api.dart';
import '../domain/format.dart';
import '../domain/models.dart';
import '../theme/moni_theme.dart';
import 'flows/manual_entry_page.dart';
import 'widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeSummary? data;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = AppScope.read(context).api;
    if (error != null) setState(() => error = null);
    try {
      final result = await api.home();
      if (!mounted) return;
      setState(() {
        data = result;
        error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => error = e.message);
    }
  }

  Future<void> _openEntry(DateTime day) async {
    await pushMoniPage(context, ManualEntryPage(day: day));
    if (mounted) _load();
  }

  Future<void> _editBudget(HomeSummary summary) async {
    final api = AppScope.read(context).api;
    final amount = await showDialog<String>(
      context: context,
      builder: (context) => _BudgetDialog(initial: summary.budgetAmount),
    );
    if (amount == null || !mounted) return;
    try {
      await api.setMonthlyBudget(amount);
      if (mounted) _load();
    } on ApiException catch (e) {
      if (mounted) showMoniInfo(context, '預算沒有儲存', e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = data;
    final now = DateTime.now();
    return ScreenScroll(
      onRefresh: _load,
      children: [
        if (summary == null) ...[
          const MoniHeader(subtitle: ' ', title: 'Moni'),
          LoadStatus(error: error, onRetry: _load),
        ] else ...[
          MoniHeader(
            subtitle: formatDay(parseApiDate(summary.today)),
            title: '${greetingFor(now)}，${summary.displayName}',
            action: _Avatar(letter: _initial(summary.displayName)),
          ),
          _Hero(summary: summary, onEditBudget: () => _editBudget(summary)),
          if (summary.categories.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 0; i < summary.categories.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: _QuickCard(category: summary.categories[i])),
                ],
              ],
            ),
          ],
          const SizedBox(height: 14),
          _EntryCta(
            onTap: () => _openEntry(parseApiDate(summary.today)),
          ),
          const SectionHead(title: '本月收支'),
          _MonthStats(summary: summary),
        ],
      ],
    );
  }

  static String _initial(String name) {
    final trimmed = name.trim();
    return trimmed.isEmpty ? 'M' : trimmed.characters.first.toUpperCase();
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.letter});
  final String letter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: MoniColors.yellowSoft,
        shape: BoxShape.circle,
      ),
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: MoniColors.ink,
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.summary, required this.onEditBudget});

  final HomeSummary summary;
  final VoidCallback onEditBudget;

  @override
  Widget build(BuildContext context) {
    final budget = summary.budgetAmount;
    final safe = summary.safeToSpendToday;
    final over = budget != null && summary.monthExpense >= budget;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: MoniColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '今天安心可花',
            style: TextStyle(
              color: MoniColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (budget == null || safe == null) ...[
            const Text(
              '尚未設定預算',
              key: Key('hero-no-budget'),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                color: MoniColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '設定本月預算後，Moni 會算出你今天可以花多少。',
              style: TextStyle(color: MoniColors.muted, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              key: const Key('hero-set-budget'),
              onTap: onEditBudget,
              behavior: HitTestBehavior.opaque,
              child: const Text(
                '設定本月預算　›',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: MoniColors.blue,
                ),
              ),
            ),
          ] else ...[
            Text(
              '\$ ${formatMoney(safe)}',
              key: const Key('hero-safe'),
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.w800,
                letterSpacing: -2,
                color: MoniColors.ink,
              ),
            ),
            Text(
              over
                  ? '本月預算已經用完了'
                  : '本月預算扣掉已花的，平均分給剩下的 ${summary.daysRemaining} 天',
              style: const TextStyle(
                color: MoniColors.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            MoniProgress(
              pct: (summary.budgetProgress ?? 0) * 100,
              color: over ? MoniColors.coral : MoniColors.mint,
              gap: 16,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '本月已用 \$${formatMoney(summary.monthExpense)}',
                  style: const TextStyle(color: MoniColors.muted, fontSize: 10),
                ),
                GestureDetector(
                  key: const Key('hero-edit-budget'),
                  onTap: onEditBudget,
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    '預算 \$${formatMoney(budget)}　調整',
                    style: const TextStyle(
                      color: MoniColors.muted,
                      fontSize: 10,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.category});
  final HomeCategory category;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 102),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tintFromHex(category.color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(moniIcon(category.icon), size: 18, color: MoniColors.ink),
          const SizedBox(height: 12),
          Text(
            '\$${formatMoney(category.amount)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: MoniColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${category.name} · 本月',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: MoniColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _EntryCta extends StatelessWidget {
  const _EntryCta({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('home-add-entry'),
      onTap: onTap,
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
                color: MoniColors.ink,
                borderRadius: BorderRadius.all(Radius.circular(13)),
              ),
              child: SizedBox(
                width: 38,
                height: 38,
                child: Center(
                  child: Text(
                    '＋',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '記一筆',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: MoniColors.ink,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text('選分類、輸入金額，記到今天', style: kSmall),
                ],
              ),
            ),
            Text('›', style: TextStyle(fontSize: 24, color: MoniColors.faint)),
          ],
        ),
      ),
    );
  }
}

class _MonthStats extends StatelessWidget {
  const _MonthStats({required this.summary});
  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 15),
      decoration: BoxDecoration(
        color: MoniColors.soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _Stat(label: '今日支出', amount: summary.todayExpense),
          _Stat(label: '本月支出', amount: summary.monthExpense),
          _Stat(label: '本月收入', amount: summary.monthIncome),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.amount});
  final String label;
  final num amount;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: kSmall),
          const SizedBox(height: 4),
          Text(
            '\$${formatMoney(amount)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: MoniColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({this.initial});
  final num? initial;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial == null ? '' : formatMoney(widget.initial!).replaceAll(',', ''),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? get _valid {
    final text = _controller.text.trim();
    final value = double.tryParse(text);
    if (value == null || value <= 0) return null;
    return text;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: const Text(
        '本月預算',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 18,
          color: MoniColors.ink,
        ),
      ),
      content: TextField(
        key: const Key('budget-field'),
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(prefixText: '\$ ', hintText: '例如 30000'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            '取消',
            style: TextStyle(color: MoniColors.muted, fontWeight: FontWeight.w700),
          ),
        ),
        TextButton(
          key: const Key('budget-save'),
          onPressed: _valid == null ? null : () => Navigator.pop(context, _valid),
          child: const Text(
            '儲存',
            style: TextStyle(color: MoniColors.ink, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
