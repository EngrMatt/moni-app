import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moni_app/domain/format.dart';
import 'package:moni_app/main.dart';

void main() {
  test('金額加上千分位', () {
    expect(formatMoney(17680), '17,680');
    expect(formatMoney(65), '65');
    expect(goalProgressPercent(23400, 50000), 47);
    expect(goalProgressPercent(30000, 30000), 100);
  });

  testWidgets('可以在主要分頁與飲食規劃之間切換', (tester) async {
    await tester.pumpWidget(const MoniRoot());
    expect(find.text('早安，Matt'), findsOneWidget);
    expect(find.text('今天安心可花'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab-records')));
    await tester.pumpAndSettle();
    expect(find.text('當日支出'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab-coach')));
    await tester.pumpAndSettle();
    expect(find.text('問問 Moni...'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab-goals')));
    await tester.pumpAndSettle();
    expect(find.text('財務目標'), findsOneWidget);
    expect(find.text('日本旅行'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab-profile')));
    await tester.pumpAndSettle();
    expect(find.text('把錢花在真正重要的地方'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab-home')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('open-food')), 400);
    await tester.tap(find.byKey(const Key('open-food')));
    await tester.pumpAndSettle();
    expect(find.text('飲食助理'), findsOneWidget);
    expect(find.text('蛋餅＋無糖豆漿'), findsOneWidget);
  });
}
