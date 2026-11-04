import 'package:flutter/material.dart';

import '../../theme/moni_theme.dart';
import '../widgets.dart';

class AddEntryPage extends StatefulWidget {
  const AddEntryPage({super.key});

  @override
  State<AddEntryPage> createState() => _AddEntryPageState();
}

class _AddEntryPageState extends State<AddEntryPage> {
  final _draft = TextEditingController(text: '漢堡＋飲料 180');
  String sourceNote = '';
  bool confirm = false;
  bool saved = false;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _close() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    return MoniPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: saved
            ? _saved()
            : confirm
            ? _confirm()
            : _compose(),
      ),
    );
  }

  Widget _saved() {
    return Column(
      children: [
        CloseBar(title: '快速記帳', onClose: _close),
        const Spacer(),
        const SuccessMark(),
        const SizedBox(height: 15),
        const Text(
          '已完成記帳',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: MoniColors.ink,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          '\$180 已新增到今天的早餐支出。',
          style: TextStyle(fontSize: 12, color: MoniColors.muted),
        ),
        const SizedBox(height: 18),
        MoniPrimaryButton(label: '回到首頁', onPressed: _close),
        const Spacer(flex: 2),
      ],
    );
  }

  Widget _compose() {
    return ListView(
      children: [
        CloseBar(title: '快速記帳', onClose: _close),
        const SizedBox(height: 36),
        const Center(
          child: ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            child: Image(
              image: AssetImage('assets/images/moni_icon.png'),
              width: 62,
              height: 62,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          '剛剛花了什麼？',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: MoniColors.ink,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          '自然地說就好，其他交給 Moni 整理',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: MoniColors.muted),
        ),
        const SizedBox(height: 28),
        Container(
          constraints: const BoxConstraints(minHeight: 160),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: MoniColors.soft,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _draft,
                maxLines: null,
                style: const TextStyle(
                  fontSize: 20,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                  color: MoniColors.ink,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _Tool(
                    label: '▧ 加照片',
                    onTap: () => setState(() {
                      sourceNote = '已附加收據照片（展示）';
                      _draft.text = '收據照片：漢堡＋飲料 180';
                    }),
                  ),
                  const SizedBox(width: 8),
                  _Tool(
                    label: '◉ 說話',
                    onTap: () => setState(() {
                      sourceNote = '已填入語音範例';
                      _draft.text = '午餐拉麵 135';
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (sourceNote.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              sourceNote,
              style: const TextStyle(
                fontSize: 10,
                color: MoniColors.mintText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 24, 18, 9),
          child: Text('你也可以這樣說', style: kGroup),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            '「昨天晚餐燒肉 1,200」\n「捷運加值 500」\n「每個月 Netflix 390」',
            style: TextStyle(
              fontSize: 11,
              color: MoniColors.muted,
              height: 2.1,
            ),
          ),
        ),
        const SizedBox(height: 16),
        MoniPrimaryButton(
          label: '讓 Moni 整理',
          onPressed: () => setState(() => confirm = true),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _confirm() {
    return ListView(
      children: [
        CloseBar(title: '快速記帳', onClose: _close),
        const SizedBox(height: 36),
        const Center(child: SuccessMark(size: 62)),
        const SizedBox(height: 15),
        const Text(
          '幫你整理好了',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: MoniColors.ink,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          '確認一下，正確就能完成記帳',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: MoniColors.muted),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: MoniColors.soft,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            children: [
              const Text(
                '\$180',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: MoniColors.ink,
                ),
              ),
              const Text(
                '漢堡＋飲料',
                style: TextStyle(fontSize: 13, color: MoniColors.muted),
              ),
              const SizedBox(height: 20),
              Table(
                border: TableBorder.all(color: MoniColors.line, width: 0.5),
                children: const [
                  TableRow(children: [_Cell('分類', '餐飲'), _Cell('餐別', '早餐')]),
                  TableRow(
                    children: [_Cell('時間', '今天 09:41'), _Cell('付款', '現金')],
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: MoniColors.violetSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  '✦ 根據現在時間與內容，Moni 判斷這是早餐',
                  style: TextStyle(fontSize: 10, color: MoniColors.violetText),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        MoniPrimaryButton(
          label: '確認記帳',
          onPressed: () => setState(() => saved = true),
        ),
        GestureDetector(
          onTap: () => setState(() => confirm = false),
          child: const SizedBox(
            height: 50,
            child: Center(
              child: Text(
                '編輯內容',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: MoniColors.ink,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: MoniColors.ink,
          ),
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: MoniColors.faint),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: MoniColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
