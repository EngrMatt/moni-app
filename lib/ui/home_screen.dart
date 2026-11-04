import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../data/catalog.dart';
import '../domain/format.dart';
import '../domain/models.dart';
import '../theme/moni_theme.dart';
import 'flows/add_entry_page.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final goal = mockGoals.first;
    final pct = goalProgressPercent(goal.currentAmount, goal.targetAmount);
    return ScreenScroll(
      children: [
        const MoniHeader(
          subtitle: '11 月 4 日 · 週三',
          title: '早安，Matt',
          action: _Avatar(letter: 'M'),
        ),
        const _Hero(),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(child: _QuickCard(itemIndex: 0)),
            SizedBox(width: 10),
            Expanded(child: _QuickCard(itemIndex: 1)),
            SizedBox(width: 10),
            Expanded(child: _QuickCard(itemIndex: 2)),
          ],
        ),
        const SizedBox(height: 14),
        _AiCta(onTap: () => pushMoniPage(context, const AddEntryPage())),
        SectionHead(
          title: '目標進度',
          link: '查看全部',
          onLink: () => app.selectTab(MoniRoute.goals),
        ),
        _GoalSpotlight(pct: pct, goal: goal),
        const SectionHead(title: '生活入口'),
        _FoodCard(onTap: app.openFood),
      ],
    );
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
  const _Hero();

  @override
  Widget build(BuildContext context) {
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
          const Row(
            children: [
              Expanded(
                child: Text(
                  '今天安心可花',
                  style: TextStyle(
                    color: MoniColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: MoniColors.mintSoft,
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: MoniColors.mint,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(width: 6, height: 6),
                      ),
                      SizedBox(width: 6),
                      Text(
                        '節奏很好',
                        style: TextStyle(
                          color: MoniColors.mintText,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '\$ ${formatMoney(17680)}',
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w800,
              letterSpacing: -2,
              color: MoniColors.ink,
            ),
          ),
          const Text(
            '扣除固定支出與目標存款後，今天可以放心使用',
            style: TextStyle(
              color: MoniColors.muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const MoniProgress(pct: 59, color: MoniColors.mint, gap: 16),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '本月已用 \$${formatMoney(12320)}',
                style: const TextStyle(color: MoniColors.muted, fontSize: 10),
              ),
              Text(
                '預算 \$${formatMoney(30000)}',
                style: const TextStyle(color: MoniColors.muted, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.itemIndex});
  final int itemIndex;

  @override
  Widget build(BuildContext context) {
    final item = todayCategories[itemIndex];
    return Container(
      constraints: const BoxConstraints(minHeight: 102),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color(item.tint),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.icon, style: const TextStyle(fontSize: 17)),
          const SizedBox(height: 12),
          Text(
            item.amountLabel,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: MoniColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: const TextStyle(color: MoniColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _AiCta extends StatelessWidget {
  const _AiCta({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
                    '一句話就能記帳',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: MoniColors.ink,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text('例如「午餐吃漢堡和飲料 180」', style: kSmall),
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

class _GoalSpotlight extends StatelessWidget {
  const _GoalSpotlight({required this.pct, required this.goal});
  final int pct;
  final FinancialGoal goal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: MoniColors.soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: MoniColors.blueSoft,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(goal.icon, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(goal.title, style: kItemTitle)),
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: MoniColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${formatMoney(goal.currentAmount)} / \$${formatMoney(goal.targetAmount)} · 12 月達成',
                  style: kSmall,
                ),
                MoniProgress(pct: pct, color: MoniColors.blue),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodCard extends StatelessWidget {
  const _FoodCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('open-food'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: MoniColors.line),
        ),
        child: const Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              child: Image(
                image: AssetImage('assets/images/moni_icon.png'),
                width: 38,
                height: 38,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TODAY',
                    style: TextStyle(
                      fontSize: 9,
                      color: MoniColors.violet,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    '今天吃什麼？讓 Moni 依照你的預算規劃三餐。',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: MoniColors.ink,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    '規劃明日三餐　›',
                    style: TextStyle(
                      fontSize: 11,
                      color: MoniColors.blue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
