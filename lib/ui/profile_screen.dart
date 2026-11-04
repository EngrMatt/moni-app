import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../domain/models.dart';
import '../theme/moni_theme.dart';
import 'widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool editing = false;
  late final TextEditingController prompt = TextEditingController(
    text: preferencePrompt,
  );

  @override
  void dispose() {
    prompt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenScroll(
      children: [
        const MoniHeader(subtitle: '帳號與偏好', title: '我的'),
        GestureDetector(
          onTap: () => showMoniInfo(context, '個人資料（展示）', '正式版可在這裡編輯顯示名稱與頭像。'),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MoniColors.soft,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: MoniColors.yellowSoft,
                    borderRadius: BorderRadius.all(Radius.circular(19)),
                  ),
                  child: SizedBox(
                    width: 54,
                    height: 54,
                    child: Center(
                      child: Text(
                        'M',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: MoniColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Matt',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: MoniColors.ink,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text('把錢花在真正重要的地方', style: kSmall),
                    ],
                  ),
                ),
                Text(
                  '›',
                  style: TextStyle(fontSize: 24, color: MoniColors.faint),
                ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 24, bottom: 9),
          child: Text('MONI 怎麼理解你', style: kGroup),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: MoniColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('個人化財務提示', style: kItemTitle),
                        SizedBox(height: 4),
                        Text('Moni 提供建議時會遵守', style: kSmall),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => editing = !editing),
                    child: Text(
                      editing ? '取消' : '編輯',
                      style: const TextStyle(
                        color: MoniColors.blue,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: MoniColors.yellowSoft,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: editing
                    ? TextField(
                        controller: prompt,
                        maxLines: null,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.6,
                          color: MoniColors.ink,
                        ),
                        decoration: const InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: '輸入希望 Moni 遵守的提示',
                        ),
                      )
                    : Text(
                        prompt.text,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.6,
                          color: MoniColors.ink,
                        ),
                      ),
              ),
              if (editing)
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => setState(() => editing = false),
                    child: Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: MoniColors.ink,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        '套用展示提示',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final tag in preferenceTags)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: MoniColors.soft,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          fontSize: 10,
                          color: MoniColors.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const _SettingsBlock(title: '財務設定', rows: financeSettings),
        const _SettingsBlock(title: '帳號與資料', rows: accountSettings),
        const SizedBox(height: 30),
        const Opacity(
          opacity: 0.35,
          child: Image(
            image: AssetImage('assets/images/moni_wordmark.png'),
            width: 74,
            height: 28,
            fit: BoxFit.contain,
          ),
        ),
        const Text(
          '展示版本 · 所有資料皆為模擬',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 9, color: MoniColors.faint),
        ),
      ],
    );
  }
}

class _SettingsBlock extends StatelessWidget {
  const _SettingsBlock({required this.title, required this.rows});
  final String title;
  final List<SettingRow> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 9),
          child: Text(title, style: kGroup),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: MoniColors.line),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                GestureDetector(
                  onTap: () {
                    final row = rows[i];
                    final message = row.value.isEmpty
                        ? '此設定將在正式版串接帳號與資料服務。'
                        : '目前設定：${row.value}';
                    showMoniInfo(context, '${row.label}（展示）', message);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 54),
                    decoration: BoxDecoration(
                      border: i < rows.length - 1
                          ? const Border(
                              bottom: BorderSide(color: MoniColors.line),
                            )
                          : null,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 30,
                          child: Text(
                            rows[i].icon,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            rows[i].label,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: MoniColors.ink,
                            ),
                          ),
                        ),
                        Text(
                          rows[i].value.isEmpty ? '›' : '${rows[i].value}　›',
                          style: const TextStyle(
                            fontSize: 11,
                            color: MoniColors.muted,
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
