import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../data/catalog.dart';
import '../domain/models.dart';
import '../theme/moni_theme.dart';
import 'widgets.dart';

class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final _draft = TextEditingController();
  String? _sent;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _send() {
    final text = _draft.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _sent = text;
      _draft.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final canSend = _draft.text.trim().isNotEmpty;
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 15),
          child: Row(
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
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Moni',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: MoniColors.ink,
                    ),
                  ),
                  Text(
                    '● 隨時都在',
                    style: TextStyle(
                      fontSize: 9,
                      color: MoniColors.mint,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: MoniColors.line),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
            children: [
              const Text(
                '今天 09:41',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: MoniColors.faint),
              ),
              const SizedBox(height: 18),
              for (final message in mockChat)
                if (message is UserChat)
                  _UserBubble(text: message.text)
                else if (message is BotChat)
                  _BotBubble(message: message, onOpenFood: app.openFood),
              if (_sent != null) ...[
                _UserBubble(text: _sent!),
                const _PlainBot(
                  text: '這是展示版回覆：我已理解你的需求，正式串接 Food Agent 後會依預算、位置與偏好重新規劃。',
                ),
              ],
              Padding(
                padding: const EdgeInsets.only(left: 36),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final suggestion in mockChatSuggestions)
                      GestureDetector(
                        onTap: () => setState(() => _draft.text = suggestion),
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: MoniColors.line),
                          ),
                          child: Text(
                            suggestion,
                            style: const TextStyle(
                              fontSize: 10,
                              color: MoniColors.ink,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 52,
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.only(left: 16, right: 6),
          decoration: BoxDecoration(
            color: MoniColors.soft,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _draft,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 14, color: MoniColors.ink),
                  decoration: const InputDecoration(
                    hintText: '問問 Moni...',
                    hintStyle: TextStyle(color: MoniColors.faint),
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
              GestureDetector(
                onTap: canSend ? _send : null,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: canSend ? MoniColors.ink : MoniColors.faint,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '↑',
                    style: TextStyle(color: Colors.white, fontSize: 19),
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

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(13),
        decoration: const BoxDecoration(
          color: MoniColors.ink,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(6),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}

class _BotBubble extends StatelessWidget {
  const _BotBubble({required this.message, required this.onOpenFood});
  final BotChat message;
  final VoidCallback onOpenFood;

  @override
  Widget build(BuildContext context) {
    final first = message.texts.isEmpty ? null : message.texts.first;
    final rest = message.texts.length <= 1
        ? const <String>[]
        : message.texts.sublist(1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(9)),
            child: Image(
              image: AssetImage('assets/images/moni_icon.png'),
              width: 28,
              height: 28,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: MoniColors.soft,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (first != null)
                    Text(
                      first,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: MoniColors.ink,
                      ),
                    ),
                  if (message.cardTitle != null)
                    GestureDetector(
                      onTap: onOpenFood,
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(message.cardTitle!, style: kItemTitle),
                            if (message.cardDetail != null) ...[
                              const SizedBox(height: 4),
                              Text(message.cardDetail!, style: kSmall),
                            ],
                            MoniProgress(
                              pct: message.cardPct ?? 0,
                              color: MoniColors.blue,
                            ),
                            const SizedBox(height: 9),
                            const Text(
                              '查看三餐計畫　›',
                              style: TextStyle(
                                fontSize: 10,
                                color: MoniColors.blue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  for (final line in rest)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        line,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: MoniColors.ink,
                        ),
                      ),
                    ),
                  if (message.savedNote != null)
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: MoniColors.mintSoft,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        message.savedNote!,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: MoniColors.mintText,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlainBot extends StatelessWidget {
  const _PlainBot({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return _BotBubble(message: BotChat('sent', [text]), onOpenFood: () {});
  }
}
