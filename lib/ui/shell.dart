import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../theme/moni_theme.dart';
import 'coach_screen.dart';
import 'food_screen.dart';
import 'goals_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'records_screen.dart';
import 'report_screen.dart';
import '../domain/models.dart';

class MoniShell extends StatelessWidget {
  const MoniShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: switch (app.route) {
          MoniRoute.home => const HomeScreen(),
          MoniRoute.records => const RecordsScreen(),
          MoniRoute.coach => const CoachScreen(),
          MoniRoute.goals => const GoalsScreen(),
          MoniRoute.profile => const ProfileScreen(),
          MoniRoute.food => const FoodScreen(),
          MoniRoute.nearby => const NearbyScreen(),
          MoniRoute.report => const ReportScreen(),
        },
      ),
      bottomNavigationBar: app.showTabs
          ? MoniTabBar(active: app.route, onChanged: app.selectTab)
          : null,
    );
  }
}

class MoniTabBar extends StatelessWidget {
  const MoniTabBar({super.key, required this.active, required this.onChanged});

  final MoniRoute active;
  final ValueChanged<MoniRoute> onChanged;

  static const _tabs = <(MoniRoute, String, String)>[
    (MoniRoute.home, '⌂', '首頁'),
    (MoniRoute.records, '▤', '記帳'),
    (MoniRoute.coach, '✦', 'Moni'),
    (MoniRoute.goals, '◇', '目標'),
    (MoniRoute.profile, '○', '我的'),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: MoniColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 6),
          child: Row(
            children: [
              for (final tab in _tabs)
                Expanded(
                  child: GestureDetector(
                    key: Key('tab-${tab.$1.name}'),
                    onTap: () => onChanged(tab.$1),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          tab.$2,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: active == tab.$1
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: active == tab.$1
                                ? MoniColors.ink
                                : MoniColors.faint,
                          ),
                        ),
                        Text(
                          tab.$3,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: active == tab.$1
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: active == tab.$1
                                ? MoniColors.ink
                                : MoniColors.faint,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: active == tab.$1
                                ? MoniColors.ink
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
