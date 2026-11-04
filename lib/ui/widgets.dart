import 'package:flutter/material.dart';

import '../theme/moni_theme.dart';

IconData moniIcon(String key) {
  return switch (key) {
    'restaurant' => Icons.restaurant,
    'coffee' => Icons.coffee_outlined,
    'apple' => Icons.eco_outlined,
    'train' => Icons.train,
    'shopping' => Icons.shopping_bag_outlined,
    'game' => Icons.sports_esports_outlined,
    'home' => Icons.home_outlined,
    'gift' => Icons.card_giftcard_outlined,
    'wallet' => Icons.account_balance_wallet_outlined,
    'movie' => Icons.movie_outlined,
    'tag' => Icons.label_outline,
    'grid' => Icons.grid_view_rounded,
    'work' => Icons.work_outline,
    'refund' => Icons.replay,
    _ => Icons.circle_outlined,
  };
}

class NoGlowScrollBehavior extends ScrollBehavior {
  const NoGlowScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

Future<void> pushMoniPage(BuildContext context, Widget page) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondary) => page,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      transitionsBuilder: (context, animation, secondary, child) {
        final offset =
            Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );
        return SlideTransition(position: offset, child: child);
      },
    ),
  );
}

Future<void> showMoniInfo(BuildContext context, String title, String message) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 18,
          color: MoniColors.ink,
        ),
      ),
      content: Text(
        message,
        style: const TextStyle(
          color: MoniColors.muted,
          height: 1.45,
          fontSize: 14,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            '好',
            style: TextStyle(
              color: MoniColors.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

class MoniPage extends StatelessWidget {
  const MoniPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: child),
    );
  }
}

class ScreenScroll extends StatelessWidget {
  const ScreenScroll({super.key, required this.children, this.padding});

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: padding ?? const EdgeInsets.fromLTRB(20, 0, 20, 30),
      children: children,
    );
  }
}

class MoniHeader extends StatelessWidget {
  const MoniHeader({
    super.key,
    required this.subtitle,
    required this.title,
    this.action,
  });

  final String subtitle;
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subtitle, style: kEyebrow),
                const SizedBox(height: 4),
                Text(title, style: kPageTitle),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class SectionHead extends StatelessWidget {
  const SectionHead({super.key, required this.title, this.link, this.onLink});

  final String title;
  final String? link;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 23, bottom: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: MoniColors.ink,
              ),
            ),
          ),
          if (link != null && onLink != null)
            GestureDetector(
              onTap: onLink,
              behavior: HitTestBehavior.opaque,
              child: Text(
                link!,
                style: const TextStyle(
                  fontSize: 12,
                  color: MoniColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MoniProgress extends StatelessWidget {
  const MoniProgress({
    super.key,
    required this.pct,
    required this.color,
    this.gap = 11,
  });

  final num pct;
  final Color color;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final value = (pct / 100).clamp(0, 1).toDouble();
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: value,
          minHeight: 5,
          backgroundColor: MoniColors.track,
          color: color,
        ),
      ),
    );
  }
}

class MoniSegment extends StatelessWidget {
  const MoniSegment({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.fontSize = 12,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: MoniColors.soft,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                behavior: HitTestBehavior.opaque,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i == index ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: i == index
                            ? FontWeight.w800
                            : FontWeight.w700,
                        color: i == index ? MoniColors.ink : MoniColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AddCircleButton extends StatelessWidget {
  const AddCircleButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: MoniColors.ink,
          shape: BoxShape.circle,
        ),
        child: const Text(
          '＋',
          style: TextStyle(color: Colors.white, fontSize: 22, height: 1),
        ),
      ),
    );
  }
}

class MoniPrimaryButton extends StatelessWidget {
  const MoniPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = MoniColors.ink,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? color : MoniColors.faint,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class SubpageBar extends StatelessWidget {
  const SubpageBar({
    super.key,
    required this.title,
    required this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: MoniColors.line)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Text(
                '‹',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w300,
                  height: 1,
                  color: MoniColors.ink,
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: MoniColors.ink,
              ),
            ),
          ),
          SizedBox(width: 32, child: trailing),
        ],
      ),
    );
  }
}

class CloseBar extends StatelessWidget {
  const CloseBar({
    super.key,
    required this.title,
    required this.onClose,
    this.trailing,
  });

  final String title;
  final VoidCallback onClose;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: MoniColors.ink,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: onClose,
              behavior: HitTestBehavior.opaque,
              child: const Text(
                '×',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w300,
                  color: MoniColors.ink,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: trailing ?? const SizedBox(width: 28),
          ),
        ],
      ),
    );
  }
}

class SuccessMark extends StatelessWidget {
  const SuccessMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: MoniColors.mintSoft,
        borderRadius: BorderRadius.circular(size * 0.33),
      ),
      child: Text(
        '✓',
        style: TextStyle(
          color: MoniColors.mint,
          fontSize: size * 0.44,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
