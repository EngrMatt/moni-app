import 'package:flutter/material.dart';

import '../../domain/models.dart';
import '../../theme/moni_theme.dart';
import '../widgets.dart';

class MealExpensePage extends StatefulWidget {
  const MealExpensePage({super.key, required this.meal});

  final MealItem meal;

  @override
  State<MealExpensePage> createState() => _MealExpensePageState();
}

class _MealExpensePageState extends State<MealExpensePage> {
  late final TextEditingController amount = TextEditingController(
    text: '${widget.meal.estimatedAmount}',
  );
  bool saved = false;

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal;
    return MoniPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: saved ? _saved() : _form(meal),
      ),
    );
  }

  Widget _saved() {
    final value = amount.text.trim().isEmpty ? '0' : amount.text.trim();
    return Column(
      children: [
        CloseBar(title: '確認並記帳', onClose: () => Navigator.pop(context)),
        const Spacer(),
        const SuccessMark(),
        const SizedBox(height: 18),
        const Text(
          '已完成記帳',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: MoniColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '\$$value 已記入飲食支出，並更新今日餐費預算。',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: MoniColors.muted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        MoniPrimaryButton(
          label: '回到三餐計畫',
          onPressed: () => Navigator.pop(context),
        ),
        const Spacer(flex: 2),
      ],
    );
  }

  Widget _form(MealItem meal) {
    return ListView(
      children: [
        SubpageBar(title: '確認並記帳', onBack: () => Navigator.pop(context)),
        const SizedBox(height: 28),
        Row(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: MoniColors.yellowSoft,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Text(
                meal.imageEmoji,
                style: const TextStyle(fontSize: 38),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${meal.label} · ${meal.restaurantName}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: MoniColors.muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    meal.title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: MoniColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: MoniColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '實際金額',
                style: TextStyle(
                  fontSize: 11,
                  color: MoniColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                children: [
                  const Text(
                    '\$',
                    style: TextStyle(
                      fontSize: 30,
                      color: MoniColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: TextField(
                      controller: amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: MoniColors.ink,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: MoniColors.line),
          ),
          child: Column(
            children: [
              _row('類別', '♜  飲食'),
              _row('日期', '▣  2026/11/05（今天）'),
              _row(
                '預估費用',
                '\$${meal.estimatedAmount}',
                muted: true,
                last: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          '此筆會建立一筆餐飲支出，並更新你的飲食預算。',
          style: TextStyle(fontSize: 11, height: 1.55, color: MoniColors.muted),
        ),
        const SizedBox(height: 20),
        MoniPrimaryButton(
          label: '確認記帳',
          onPressed: () => setState(() => saved = true),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _row(
    String label,
    String value, {
    bool muted = false,
    bool last = false,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: MoniColors.line)),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: MoniColors.muted),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: muted ? MoniColors.muted : MoniColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
