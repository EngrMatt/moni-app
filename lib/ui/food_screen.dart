import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../data/catalog.dart';
import '../domain/format.dart';
import '../domain/models.dart';
import '../theme/moni_theme.dart';
import 'flows/meal_expense_page.dart';
import 'widgets.dart';

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  int tab = 0;
  int dayOffset = 0;
  bool saved = false;

  String get dateLabel {
    if (dayOffset == 0) return mockMealPlan.dateLabel;
    if (dayOffset < 0) return '11 月 4 日（今天）';
    return '11 月 6 日（後天）';
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final pct = (mockMealPlan.estimatedTotal / mockMealPlan.totalBudget * 100)
        .round();
    return Column(
      children: [
        SubpageBar(title: '飲食助理', onBack: app.backFromFood),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: MoniSegment(
            labels: const ['三餐規劃', '附近美食', '我的紀錄'],
            index: tab,
            fontSize: 11,
            onChanged: (index) {
              if (index == 1) {
                app.openNearby();
                return;
              }
              setState(() => tab = index);
            },
          ),
        ),
        Expanded(
          child: tab == 0
              ? ScreenScroll(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
                  children: [
                    Row(
                      children: [
                        _DateArrow(
                          label: '‹',
                          enabled: dayOffset > -1,
                          onTap: () => setState(() => dayOffset -= 1),
                        ),
                        Expanded(
                          child: Text(
                            dateLabel,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: MoniColors.ink,
                            ),
                          ),
                        ),
                        _DateArrow(
                          label: '›',
                          enabled: dayOffset < 1,
                          onTap: () => setState(() => dayOffset += 1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (app.selectedRestaurant != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: MoniColors.mintSoft,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Text(
                          '已將 ${app.selectedRestaurant!.name} 加入午餐候選（展示）',
                          style: const TextStyle(
                            fontSize: 10,
                            color: MoniColors.mintText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    for (final meal in mockMealPlan.meals)
                      GestureDetector(
                        onTap: () =>
                            pushMoniPage(context, MealExpensePage(meal: meal)),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 9),
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: MoniColors.line),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: MoniColors.yellowSoft,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  meal.imageEmoji,
                                  style: const TextStyle(fontSize: 30),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      meal.label,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: MoniColors.muted,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      meal.title,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: MoniColors.ink,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      meal.locationLabel ?? meal.restaurantName,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: MoniColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '\$${formatMoney(meal.estimatedAmount)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: MoniColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  const Text(
                                    '完成用餐 ›',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: MoniColors.blue,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    Container(
                      margin: const EdgeInsets.only(top: 7),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(21),
                        border: Border.all(color: MoniColors.line),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '預估總花費',
                            style: TextStyle(
                              fontSize: 12,
                              color: MoniColors.muted,
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\$${formatMoney(mockMealPlan.estimatedTotal)}',
                                style: const TextStyle(
                                  fontSize: 29,
                                  fontWeight: FontWeight.w800,
                                  color: MoniColors.ink,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '/ \$${formatMoney(mockMealPlan.totalBudget)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: MoniColors.muted,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          MoniProgress(pct: pct, color: MoniColors.mint),
                          const SizedBox(height: 12),
                          const Text(
                            '✓ 符合你的預算與飲食偏好',
                            style: TextStyle(
                              fontSize: 11,
                              color: MoniColors.mintText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 13),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in mockMealPlan.restrictions)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: MoniColors.violetSoft,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              item,
                              style: const TextStyle(
                                fontSize: 10,
                                color: MoniColors.violetText,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    MoniPrimaryButton(
                      label: saved ? '✓ 已儲存明日計畫' : '✓ 儲存計畫',
                      color: saved ? MoniColors.mint : MoniColors.ink,
                      onPressed: () => setState(() => saved = true),
                    ),
                  ],
                )
              : const _EmptyHistory(),
        ),
      ],
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: MoniColors.soft,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('◷', style: TextStyle(fontSize: 34, color: MoniColors.faint)),
            SizedBox(height: 10),
            Text(
              '還沒有餐飲紀錄',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: MoniColors.ink,
              ),
            ),
            SizedBox(height: 7),
            Text(
              '完成一餐後，Moni 會幫你記下實際花費。',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: MoniColors.muted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateArrow extends StatelessWidget {
  const _DateArrow({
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 27,
            color: enabled ? MoniColors.ink : MoniColors.line,
          ),
        ),
      ),
    );
  }
}

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  final _query = TextEditingController();
  int filter = 0;
  String? selectedId;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final keyword = _query.text.trim();
    final visible = mockRestaurants.where((item) {
      return keyword.isEmpty ||
          item.name.contains(keyword) ||
          item.cuisineLabel.contains(keyword);
    }).toList();
    return Column(
      children: [
        SubpageBar(title: '附近美食', onBack: app.backFromNearby),
        Container(
          height: 42,
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: MoniColors.soft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Text(
                '⌕',
                style: TextStyle(fontSize: 18, color: MoniColors.muted),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: TextField(
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 11, color: MoniColors.ink),
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: '搜尋餐廳或料理…',
                    hintStyle: TextStyle(color: MoniColors.faint, fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: GestureDetector(
                    onTap: () => setState(() => filter = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: filter == i
                            ? MoniColors.yellowSoft
                            : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: filter == i
                            ? null
                            : Border.all(color: MoniColors.line),
                      ),
                      child: Text(
                        const ['公司附近', '預算 ≤\$150', '不吃牛'][i],
                        style: TextStyle(
                          fontSize: 10,
                          color: MoniColors.ink,
                          fontWeight: filter == i
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(
          height: 205,
          margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: MoniColors.map,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(
            children: [
              const Positioned(
                top: 10,
                left: 12,
                child: Text(
                  'MAP PREVIEW · 假資料',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: MoniColors.mapLabel,
                  ),
                ),
              ),
              Positioned(
                top: 80,
                left: -40,
                child: Transform.rotate(
                  angle: -26 * math.pi / 180,
                  child: Container(
                    height: 38,
                    width: 520,
                    color: const Color(0xAAFFFFFF),
                  ),
                ),
              ),
              Positioned(
                top: 125,
                left: -28,
                child: Transform.rotate(
                  angle: 35 * math.pi / 180,
                  child: Container(
                    height: 27,
                    width: 480,
                    color: const Color(0xAAFFFFFF),
                  ),
                ),
              ),
              const Align(
                alignment: Alignment(0, -0.04),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0x444B8EFF),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: MoniColors.blue,
                          shape: BoxShape.circle,
                          border: Border.fromBorderSide(
                            BorderSide(color: Colors.white, width: 3),
                          ),
                        ),
                        child: SizedBox(width: 15, height: 15),
                      ),
                    ),
                  ),
                ),
              ),
              for (final restaurant in visible)
                Positioned(
                  left: restaurant.markerLeft,
                  top: restaurant.markerTop,
                  child: GestureDetector(
                    onTap: () => app.selectRestaurant(restaurant),
                    child: Container(
                      width: 31,
                      height: 31,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selectedId == restaurant.id
                            ? MoniColors.ink
                            : MoniColors.yellow,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Text('♜', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
            children: [
              for (final restaurant in visible)
                GestureDetector(
                  onTap: () => app.selectRestaurant(restaurant),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 75),
                    padding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selectedId == restaurant.id
                          ? MoniColors.yellowSoft
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: const Border(
                        bottom: BorderSide(color: MoniColors.line),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 55,
                          height: 55,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: MoniColors.yellowSoft,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Text(
                            restaurant.imageEmoji,
                            style: const TextStyle(fontSize: 30),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                restaurant.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: MoniColors.ink,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '★ ${restaurant.rating.toStringAsFixed(1)} (${restaurant.distanceLabel}) · ${restaurant.cuisineLabel}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: MoniColors.muted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                switch (restaurant.priceStatus) {
                                  PriceStatus.estimated => '價格為估計值',
                                  PriceStatus.unknown => '價格未知',
                                  PriceStatus.verified => '已驗證價格',
                                },
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: MoniColors.faint,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          restaurant.priceLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            color: MoniColors.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          '›',
                          style: TextStyle(
                            fontSize: 22,
                            color: MoniColors.faint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
