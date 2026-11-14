import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:moni_app/data/moni_api.dart';
import 'package:moni_app/domain/format.dart';
import 'package:moni_app/main.dart';

const _lunchId = '58af452e-e837-4957-a5c2-e07902e3a629';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// 假的 Moni API，記下收到的請求，方便測試檢查。
class FakeServer {
  final requests = <http.Request>[];
  final entries = <Map<String, dynamic>>[];
  bool loginOk = true;
  bool emailTaken = false;
  bool accessExpired = false;
  int refreshCalls = 0;

  late final client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    final method = request.method;

    if (path == '/auth/login') {
      if (!loginOk) return _json({'detail': '信箱或密碼錯誤'}, 401);
      return _json({
        'access_token': 'access-1',
        'refresh_token': 'refresh-1',
        'token_type': 'bearer',
        'expires_in': 900,
      });
    }
    if (path == '/auth/register') {
      if (emailTaken) return _json({'detail': 'Email 已被註冊'}, 400);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      return _json({
        'id': 'u1',
        'email': body['email'],
        'full_name': body['full_name'],
        'is_active': true,
        'is_superuser': false,
      });
    }
    if (path == '/auth/refresh') {
      refreshCalls++;
      accessExpired = false;
      return _json({
        'access_token': 'access-2',
        'refresh_token': 'refresh-2',
        'token_type': 'bearer',
        'expires_in': 900,
      });
    }
    if (path == '/auth/logout') return _json({'message': 'Logged out'});

    // 以下都要登入。
    final auth = request.headers['Authorization'];
    if (auth == null || (accessExpired && auth == 'Bearer access-1')) {
      return _json({'detail': 'Could not validate credentials'}, 401);
    }

    if (path == '/auth/me') {
      return _json({
        'id': 'u1',
        'email': 'matt@example.com',
        'full_name': 'Matt',
        'is_active': true,
        'is_superuser': false,
      });
    }
    if (path == '/categories/') {
      return _json([
        {
          'id': 'cat-food',
          'name': '飲食',
          'type': 'EXPENSE',
          'icon_type': 'Utensils',
          'color': '#5B9BD5',
          'is_active': true,
          'parent_id': null,
          'user_id': 'u1',
        },
        {
          'id': _lunchId,
          'name': '午餐',
          'type': 'EXPENSE',
          'icon_type': 'Utensils',
          'color': '#5B9BD5',
          'is_active': true,
          'parent_id': 'cat-food',
          'user_id': 'u1',
        },
        {
          'id': 'cat-salary',
          'name': '薪資',
          'type': 'INCOME',
          'icon_type': 'Wallet',
          'color': '#4CAF50',
          'is_active': true,
          'parent_id': null,
          'user_id': 'u1',
        },
      ]);
    }
    if (path == '/home') {
      final total = entries.fold<num>(
        0,
        (sum, e) => sum + num.parse(e['amount']),
      );
      return _json({
        'display_name': 'Matt',
        'email': 'matt@example.com',
        'today': '2026-11-14',
        'month_expense': total.toStringAsFixed(2),
        'month_income': '0.00',
        'today_expense': total.toStringAsFixed(2),
        'budget_amount': '30000.00',
        'safe_to_spend_today': '1757.65',
        'days_remaining': 17,
        'budget_progress': total / 30000,
        'categories': [
          {
            'id': 'cat-food',
            'name': '飲食',
            'icon_type': 'Utensils',
            'color': '#5B9BD5',
            'amount': total.toStringAsFixed(2),
          },
        ],
      });
    }
    if (path == '/transactions' && method == 'GET') {
      final total = entries.fold<num>(
        0,
        (sum, e) => sum + num.parse(e['amount']),
      );
      return _json({
        'date': request.url.queryParameters['on'],
        'type': request.url.queryParameters['type'],
        'day_total': total.toStringAsFixed(2),
        'month_total': total.toStringAsFixed(2),
        'items': entries,
      });
    }
    if (path == '/transactions' && method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final entry = {
        'id': 'tx-${entries.length + 1}',
        'category_id': body['category_id'],
        'category_name': '午餐',
        'category_icon': 'Utensils',
        'category_color': '#5B9BD5',
        'account_id': 'acc-1',
        'account_name': '現金',
        'type': body['type'],
        'amount': num.parse(body['amount'] as String).toStringAsFixed(2),
        'currency': 'TWD',
        'title': body['title'],
        'note': null,
        'occurred_at': body['occurred_at'],
      };
      entries.add(entry);
      return _json(entry);
    }
    if (path.startsWith('/transactions/') && method == 'DELETE') {
      entries.removeWhere((e) => path.endsWith(e['id'] as String));
      return _json({'message': '已刪除'});
    }
    return _json({'detail': 'Not Found'}, 404);
  });

  Iterable<http.Request> hits(String path, [String? method]) => requests.where(
    (r) => r.url.path == path && (method == null || r.method == method),
  );
}

Future<void> _pumpApp(
  WidgetTester tester,
  FakeServer server, {
  MemoryTokenStore? store,
}) async {
  await tester.pumpWidget(
    MoniRoot(
      api: MoniApi(
        baseUrl: 'http://test',
        client: server.client,
        tokenStore: store ?? MemoryTokenStore(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _login(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('login-email')),
    'matt@example.com',
  );
  await tester.enterText(find.byKey(const Key('login-password')), 'secret-123');
  await tester.pump();
  await tester.tap(find.byKey(const Key('login-submit')));
  await tester.pumpAndSettle();
}

Future<void> _openRegister(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('login-toggle')));
  await tester.tap(find.byKey(const Key('login-toggle')));
  await tester.pumpAndSettle();
}

Future<void> _fillRegister(
  WidgetTester tester, {
  String password = 'secret-123',
  String? confirm,
}) async {
  await tester.enterText(
    find.byKey(const Key('register-email')),
    'matt@example.com',
  );
  await tester.enterText(find.byKey(const Key('register-name')), ' Matt ');
  await tester.enterText(find.byKey(const Key('register-password')), password);
  await tester.enterText(
    find.byKey(const Key('register-confirm')),
    confirm ?? password,
  );
  await tester.ensureVisible(find.byKey(const Key('register-submit')));
  await tester.tap(find.byKey(const Key('register-submit')));
  await tester.pumpAndSettle();
}

void main() {
  test('金額加上千分位，有角分才顯示小數', () {
    expect(formatMoney(17680), '17,680');
    expect(formatMoney(65), '65');
    expect(formatMoney(1757.65), '1,757.65');
    expect(formatMoney(12.5), '12.50');
    expect(formatMoney(0), '0');
  });

  test('問候語依時段變化', () {
    expect(greetingFor(DateTime(2026, 11, 14, 8)), '早安');
    expect(greetingFor(DateTime(2026, 11, 14, 14)), '午安');
    expect(greetingFor(DateTime(2026, 11, 14, 20)), '晚安');
  });

  test('日期顯示', () {
    final today = DateTime(2026, 11, 14);
    expect(formatDayWithHint(today, today), '11 月 14 日（今天）');
    expect(formatDayWithHint(DateTime(2026, 11, 13), today), '11 月 13 日（昨天）');
    expect(formatDay(DateTime(2026, 11, 4)), '11 月 4 日 · 週三');
  });

  testWidgets('沒登入時顯示登入頁，密碼錯誤會顯示原因', (tester) async {
    final server = FakeServer()..loginOk = false;
    await _pumpApp(tester, server);

    expect(find.text('記帳・規劃・達成目標'), findsOneWidget);
    expect(find.byKey(const Key('tab-home')), findsNothing);

    await _login(tester);
    expect(find.text('信箱或密碼錯誤'), findsOneWidget);
    expect(find.text('記帳・規劃・達成目標'), findsOneWidget);
  });

  testWidgets('登入頁沒有第三方登入，點「立即註冊」開註冊頁，可以返回', (tester) async {
    final server = FakeServer();
    await _pumpApp(tester, server);

    expect(find.textContaining('Google'), findsNothing);
    expect(find.textContaining('Apple'), findsNothing);

    await _openRegister(tester);
    expect(find.text('建立你的 Moni 帳號'), findsOneWidget);
    expect(find.text('密碼（至少 8 碼）'), findsOneWidget);
    expect(find.text('確認密碼'), findsOneWidget);

    await tester.tap(find.byKey(const Key('auth-back')));
    await tester.pumpAndSettle();
    expect(find.text('建立你的 Moni 帳號'), findsNothing);
    expect(find.byKey(const Key('login-submit')), findsOneWidget);

    await _openRegister(tester);
    await tester.ensureVisible(find.byKey(const Key('register-toggle')));
    await tester.tap(find.byKey(const Key('register-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-submit')), findsOneWidget);
  });

  testWidgets('註冊時密碼太短或兩次不一樣，不會送出', (tester) async {
    final server = FakeServer();
    await _pumpApp(tester, server);
    await _openRegister(tester);

    await _fillRegister(tester, password: 'short-1');
    expect(find.text('密碼至少要 8 碼'), findsOneWidget);

    await _fillRegister(tester, confirm: 'secret-124');
    expect(find.text('兩次輸入的密碼不一樣'), findsOneWidget);

    expect(server.hits('/auth/register'), isEmpty);
  });

  testWidgets('註冊成功後回登入頁，預填信箱並提示登入，不會自動登入', (tester) async {
    final server = FakeServer();
    final store = MemoryTokenStore();
    await _pumpApp(tester, server, store: store);
    await _openRegister(tester);
    await _fillRegister(tester);

    final register = server.hits('/auth/register').single;
    expect(jsonDecode(register.body), {
      'email': 'matt@example.com',
      'password': 'secret-123',
      'full_name': 'Matt',
    });
    // 還沒登入：沒有打登入 API、沒有存 token、還在登入頁。
    expect(server.hits('/auth/login'), isEmpty);
    expect(await store.read(), isNull);
    expect(find.text('建立你的 Moni 帳號'), findsNothing);
    expect(find.byKey(const Key('tab-home')), findsNothing);
    expect(find.text('註冊成功，請登入'), findsOneWidget);

    // 信箱已經填好，密碼是空的。
    TextField field(String key) => tester.widget<TextField>(find.byKey(Key(key)));
    expect(field('login-email').controller!.text, 'matt@example.com');
    expect(field('login-password').controller!.text, isEmpty);

    // 只要再輸入密碼就能登入。
    await tester.enterText(find.byKey(const Key('login-password')), 'secret-123');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('今天安心可花'), findsOneWidget);
    expect(await store.read(), isNotNull);
  });

  testWidgets('信箱已被註冊時留在註冊頁並顯示原因', (tester) async {
    final server = FakeServer()..emailTaken = true;
    await _pumpApp(tester, server);
    await _openRegister(tester);
    await _fillRegister(tester);

    expect(find.text('Email 已被註冊'), findsOneWidget);
    expect(find.text('建立你的 Moni 帳號'), findsOneWidget);
    expect(server.hits('/auth/login'), isEmpty);
  });

  testWidgets('登入後進首頁，用表單格式送出 email，並載入分類', (tester) async {
    final server = FakeServer();
    await _pumpApp(tester, server);
    await _login(tester);

    final login = server.hits('/auth/login').single;
    expect(
      login.headers['content-type'],
      contains('application/x-www-form-urlencoded'),
    );
    expect(login.bodyFields, {
      'username': 'matt@example.com',
      'password': 'secret-123',
    });

    // 問候語會隨時間變（早安、午安、晚安），只確認有叫到名字。
    expect(find.textContaining('，Matt'), findsOneWidget);
    expect(find.text('今天安心可花'), findsOneWidget);
    expect(find.byKey(const Key('hero-safe')), findsOneWidget);
    expect(find.text('\$ 1,757.65'), findsOneWidget);
    expect(server.hits('/categories/'), isNotEmpty);
  });

  testWidgets('記一筆、在記帳頁看到、刪除', (tester) async {
    final server = FakeServer();
    await _pumpApp(tester, server);
    await _login(tester);

    await tester.tap(find.byKey(const Key('tab-records')));
    await tester.pumpAndSettle();
    expect(find.text('當日支出'), findsOneWidget);
    expect(find.byKey(const Key('records-empty')), findsOneWidget);

    await tester.tap(find.byKey(const Key('records-add')));
    await tester.pumpAndSettle();
    expect(find.text('手動記帳'), findsOneWidget);

    // 預設選第一個分類（飲食）；改選午餐，輸入 12.5。
    await tester.tap(find.byKey(const Key('category-$_lunchId')));
    for (final key in ['1', '2', '.', '5']) {
      await tester.tap(find.byKey(Key('key-$key')));
    }
    await tester.pump();
    expect(find.text('12.5'), findsOneWidget);

    await tester.tap(find.byKey(const Key('entry-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('entry-saved')), findsOneWidget);

    final post = server.hits('/transactions', 'POST').single;
    final body = jsonDecode(post.body) as Map<String, dynamic>;
    expect(body['category_id'], _lunchId);
    expect(body['type'], 'expense');
    expect(body['amount'], '12.5');
    expect(body['title'], '午餐'); // 沒填備註就用分類名稱
    expect(post.headers['Authorization'], 'Bearer access-1');

    await tester.tap(find.text('回到帳本'));
    await tester.pumpAndSettle();
    expect(find.text('-\$12.50'), findsOneWidget);
    expect(find.text('\$12.50'), findsWidgets);

    await tester.longPress(find.text('-\$12.50'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-yes')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('records-empty')), findsOneWidget);
    expect(server.hits('/transactions/tx-1', 'DELETE'), hasLength(1));
  });

  testWidgets('金額是 0 或沒輸入時不能儲存', (tester) async {
    final server = FakeServer();
    await _pumpApp(tester, server);
    await _login(tester);

    await tester.tap(find.byKey(const Key('home-add-entry')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('entry-save')));
    await tester.pumpAndSettle();
    expect(server.hits('/transactions', 'POST'), isEmpty);

    await tester.tap(find.byKey(const Key('key-0')));
    await tester.tap(find.byKey(const Key('key-0')));
    await tester.pump();
    expect(find.text('0'), findsWidgets);
    await tester.tap(find.byKey(const Key('entry-save')));
    await tester.pumpAndSettle();
    expect(server.hits('/transactions', 'POST'), isEmpty);
  });

  testWidgets('access token 過期時自動用 refresh token 換新，使用者無感', (tester) async {
    final server = FakeServer();
    final store = MemoryTokenStore();
    await _pumpApp(tester, server, store: store);
    await _login(tester);

    server.accessExpired = true;
    await tester.tap(find.byKey(const Key('tab-records')));
    await tester.pumpAndSettle();

    expect(server.refreshCalls, 1);
    expect(find.text('當日支出'), findsOneWidget);
    expect((await store.read())?.refresh, 'refresh-2');
  });

  testWidgets('點底部「登出」會回到登入頁並清掉 token', (tester) async {
    final server = FakeServer();
    final store = MemoryTokenStore();
    await _pumpApp(tester, server, store: store);
    await _login(tester);
    expect(await store.read(), isNotNull);

    await tester.tap(find.byKey(const Key('tab-logout')));
    await tester.pumpAndSettle();

    expect(find.text('記帳・規劃・達成目標'), findsOneWidget);
    expect(server.hits('/auth/logout'), hasLength(1));
    expect(await store.read(), isNull);
  });

  testWidgets('重開 App 時用存起來的 token 直接進首頁', (tester) async {
    final server = FakeServer();
    final store = MemoryTokenStore();
    await store.write((access: 'access-1', refresh: 'refresh-1'));
    await _pumpApp(tester, server, store: store);

    expect(find.text('記帳・規劃・達成目標'), findsNothing);
    expect(find.text('今天安心可花'), findsOneWidget);
    expect(server.hits('/auth/login'), isEmpty);
  });
}
