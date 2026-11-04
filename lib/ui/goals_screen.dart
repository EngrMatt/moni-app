import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../domain/format.dart';
import '../domain/models.dart';
import '../theme/moni_theme.dart';
import 'flows/goal_sheet.dart';
import 'widgets.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  GoalStatus filter = GoalStatus.active;

  @override
  Widget build(BuildContext context) {
    final visible = mockGoals.where((goal) => goal.status == filter).toList();
    return ScreenScroll(
      children: [
        MoniHeader(
          subtitle: '為想要的生活前進',
          title: '財務目標',
          action: AddCircleButton(onPressed: () => showGoalSheet(context)),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: MoniColors.yellowSoft,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '所有目標已累積',
                style: TextStyle(color: MoniColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 7),
              Text(
                '\$${formatMoney(65400)}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: MoniColors.ink,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '距離下一個里程碑還差 \$${formatMoney(6600)}',
                style: const TextStyle(
                  color: MoniColors.yellowText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        MoniSegment(
          labels: const ['進行中', '已完成', '已暫停'],
          index: filter.index,
          fontSize: 11,
          onChanged: (index) =>
              setState(() => filter = GoalStatus.values[index]),
        ),
        const SizedBox(height: 16),
        for (final goal in visible) _GoalCard(goal: goal),
        if (visible.isEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 11),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: MoniColors.soft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Text(
                  '這個分類還沒有目標',
                  style: TextStyle(
                    color: MoniColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '你可以用上方＋或一句話建立新的目標。',
                  style: TextStyle(color: MoniColors.muted, fontSize: 11),
                ),
              ],
            ),
          ),
        GestureDetector(
          onTap: () => showGoalSheet(context),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFC8CBD0),
                style: BorderStyle.solid,
              ),
            ),
            child: const Column(
              children: [
                Text(
                  '✦ 用一句話建立目標',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: MoniColors.ink,
                  ),
                ),
                SizedBox(height: 3),
                Text('「9 到 12 月想存到 50,000」', style: kSmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal});
  final FinancialGoal goal;

  @override
  Widget build(BuildContext context) {
    final pct = goalProgressPercent(goal.currentAmount, goal.targetAmount);
    final tint = Color(goal.color).withValues(alpha: 0.094);
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: MoniColors.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(goal.icon, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: MoniColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(goal.rangeLabel, style: kSmall),
                  ],
                ),
              ),
              Text(
                '$pct%',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: MoniColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${formatMoney(goal.currentAmount)}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: MoniColors.ink,
                ),
              ),
              const Spacer(),
              Text('目標 \$${formatMoney(goal.targetAmount)}', style: kSmall),
            ],
          ),
          MoniProgress(pct: pct, color: Color(goal.color)),
        ],
      ),
    );
  }
}
