import 'package:flutter/material.dart';

import '../../data/catalog.dart';
import '../../theme/moni_theme.dart';
import '../widgets.dart';

Future<void> showGoalSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const GoalCreateSheet(),
  );
}

class GoalCreateSheet extends StatefulWidget {
  const GoalCreateSheet({super.key});

  @override
  State<GoalCreateSheet> createState() => _GoalCreateSheetState();
}

class _GoalCreateSheetState extends State<GoalCreateSheet> {
  final _prompt = TextEditingController(text: '9～12 月要存到 50,000 去日本旅行');
  bool created = false;

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 34),
          child: created ? _success() : _form(),
        ),
      ),
    );
  }

  Widget _form() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 44,
            height: 5,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFD8DADD),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        Row(
          children: [
            const Expanded(
              child: Text(
                '建立財務目標',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: MoniColors.ink,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Text(
                '×',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w300,
                  color: MoniColors.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          '用自然語言告訴 Moni',
          style: TextStyle(
            fontSize: 11,
            color: MoniColors.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MoniColors.soft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            controller: _prompt,
            maxLines: null,
            style: const TextStyle(color: MoniColors.ink, fontSize: 14),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: MoniColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'MONI 已整理',
                style: TextStyle(
                  fontSize: 9,
                  color: MoniColors.violet,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              for (final row in mockGoalDraftPreview)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Text(
                        row.$1,
                        style: const TextStyle(
                          color: MoniColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        row.$2,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: MoniColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        MoniPrimaryButton(
          label: '確認建立',
          onPressed: () => setState(() => created = true),
        ),
      ],
    );
  }

  Widget _success() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 28),
        const SuccessMark(size: 64),
        const SizedBox(height: 15),
        const Text(
          '已建立目標草稿',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: MoniColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '日本旅行已加入進行中目標；正式版會同步保存至你的帳號。',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: MoniColors.muted, height: 1.5),
        ),
        const SizedBox(height: 18),
        MoniPrimaryButton(label: '完成', onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}
