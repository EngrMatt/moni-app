import 'package:flutter/material.dart';

import '../app/moni_controller.dart';
import '../domain/format.dart';
import '../theme/moni_theme.dart';
import 'widgets.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int view = 0;

  static const categories = <(String, String, Color)>[
    ('飲食', '26%', MoniColors.yellow),
    ('購物', '22%', MoniColors.pink),
    ('交通', '16%', MoniColors.blue),
    ('娛樂', '10%', MoniColors.peach),
    ('其他', '26%', MoniColors.ice),
  ];

  static const bars = [35, 54, 42, 72, 61, 87];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Column(
      children: [
        SubpageBar(title: '本月報表', onBack: app.backFromReport),
        Padding(
          padding: const EdgeInsets.all(16),
          child: MoniSegment(
            labels: const ['支出分析', '趨勢'],
            index: view,
            fontSize: 11,
            onChanged: (index) => setState(() => view = index),
          ),
        ),
        Expanded(
          child: ScreenScroll(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            children: [
              if (view == 0) ...[
                Row(
                  children: [
                    Container(
                      width: 177,
                      height: 177,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: MoniColors.blueSoft,
                        border: Border.all(color: MoniColors.violet, width: 24),
                      ),
                      child: Container(
                        width: 112,
                        height: 112,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '\$${formatMoney(16520)}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1,
                                color: MoniColors.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              '本月支出',
                              style: TextStyle(
                                fontSize: 10,
                                color: MoniColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        children: [
                          for (final item in categories)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 5.5,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: item.$3,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      item.$1,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: MoniColors.muted,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    item.$2,
                                    style: const TextStyle(
                                      fontSize: 11,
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
                  ],
                ),
                const SizedBox(height: 27),
                const _Insight(
                  label: 'MONI INSIGHT',
                  title: '餐飲支出較上月下降 12%',
                  body: '午餐維持在公司附近用餐，讓你本月保留了更多晚餐與旅行預算。',
                ),
              ] else
                const _Insight(
                  label: '趨勢展示',
                  title: '本月支出維持在預算內',
                  body: '此圖表以假資料展示，未來會接上實際交易資料。',
                ),
              const Padding(
                padding: EdgeInsets.only(top: 25, bottom: 14),
                child: Text(
                  '支出趨勢',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: MoniColors.ink,
                  ),
                ),
              ),
              SizedBox(
                height: 165,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < bars.length; i++)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 20,
                              height: 145 * bars[i] / 100,
                              decoration: BoxDecoration(
                                color: i == 5
                                    ? MoniColors.ink
                                    : const Color(0xFFDFE2E7),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${i + 6}月',
                              style: const TextStyle(
                                fontSize: 9,
                                color: MoniColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Insight extends StatelessWidget {
  const _Insight({
    required this.label,
    required this.title,
    required this.body,
  });
  final String label;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MoniColors.violetSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: MoniColors.violet,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: MoniColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontSize: 11,
              height: 1.55,
              color: MoniColors.violetText,
            ),
          ),
        ],
      ),
    );
  }
}
