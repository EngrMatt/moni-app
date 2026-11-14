import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../domain/models.dart';
import '../theme/moni_theme.dart';
import 'home_screen.dart';
import 'records_screen.dart';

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
        },
      ),
      bottomNavigationBar: MoniTabBar(
        active: app.route,
        onChanged: app.selectTab,
        // 暫時的做法：點「登出」就直接登出，之後再改成正式的帳號頁。
        onLogout: app.logout,
      ),
    );
  }
}

class MoniTabBar extends StatelessWidget {
  const MoniTabBar({
    super.key,
    required this.active,
    required this.onChanged,
    required this.onLogout,
  });

  final MoniRoute active;
  final ValueChanged<MoniRoute> onChanged;
  final VoidCallback onLogout;

  static const _tabs = <(MoniRoute, String, String)>[
    (MoniRoute.home, '⌂', '首頁'),
    (MoniRoute.records, '▤', '記帳'),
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
                  child: _TabItem(
                    key: Key('tab-${tab.$1.name}'),
                    selected: active == tab.$1,
                    label: tab.$3,
                    icon: Text(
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
                    onTap: () => onChanged(tab.$1),
                  ),
                ),
              Expanded(
                child: _TabItem(
                  key: const Key('tab-logout'),
                  selected: false,
                  label: '登出',
                  icon: const SizedBox(
                    height: 23,
                    child: Icon(
                      Icons.logout_rounded,
                      size: 18,
                      color: MoniColors.faint,
                    ),
                  ),
                  onTap: onLogout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    super.key,
    required this.selected,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? MoniColors.ink : MoniColors.faint,
            ),
          ),
          const SizedBox(height: 3),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: selected ? MoniColors.ink : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
