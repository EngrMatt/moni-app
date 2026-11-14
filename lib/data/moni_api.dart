import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/format.dart';
import '../domain/models.dart';

/// API 位置。Android 模擬器要用 10.0.2.2 才連得到你這台電腦的 localhost。
/// 實體手機請改成電腦的區網 IP：
/// `flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8077`
const defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8077',
);

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;

  /// null 代表根本沒連上伺服器。
  final int? statusCode;

  @override
  String toString() => message;
}

typedef Tokens = ({String access, String refresh});

abstract class TokenStore {
  Future<Tokens?> read();
  Future<void> write(Tokens tokens);
  Future<void> clear();
}

class MemoryTokenStore implements TokenStore {
  Tokens? _tokens;

  @override
  Future<Tokens?> read() async => _tokens;

  @override
  Future<void> write(Tokens tokens) async => _tokens = tokens;

  @override
  Future<void> clear() async => _tokens = null;
}

/// 先用 SharedPreferences 存。正式版再換成加密儲存。
class PrefsTokenStore implements TokenStore {
  static const _accessKey = 'moni.access_token';
  static const _refreshKey = 'moni.refresh_token';

  @override
  Future<Tokens?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final access = prefs.getString(_accessKey);
    final refresh = prefs.getString(_refreshKey);
    if (access == null || refresh == null) return null;
    return (access: access, refresh: refresh);
  }

  @override
  Future<void> write(Tokens tokens) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessKey, tokens.access);
    await prefs.setString(_refreshKey, tokens.refresh);
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessKey);
    await prefs.remove(_refreshKey);
  }
}

class MoniApi {
  MoniApi({String? baseUrl, http.Client? client, TokenStore? tokenStore})
    : baseUrl = _trimSlash(baseUrl ?? defaultApiBaseUrl),
      _client = client ?? http.Client(),
      _store = tokenStore ?? PrefsTokenStore();

  final String baseUrl;
  final http.Client _client;
  final TokenStore _store;

  /// refresh token 也失效時呼叫，由上層帶回登入頁。
  void Function()? onSessionExpired;

  Tokens? _tokens;
  Future<bool>? _refreshing;

  static String _trimSlash(String value) =>
      value.endsWith('/') ? value.substring(0, value.length - 1) : value;

  // ── 登入狀態 ──────────────────────────────────────────

  Future<bool> restoreSession() async {
    _tokens = await _store.read();
    return _tokens != null;
  }

  Future<void> _saveTokens(Map<String, dynamic> body) async {
    final tokens = (
      access: body['access_token'] as String,
      refresh: body['refresh_token'] as String,
    );
    _tokens = tokens;
    await _store.write(tokens);
  }

  Future<void> _clearTokens() async {
    _tokens = null;
    await _store.clear();
  }

  Future<UserProfile> login(String email, String password) async {
    // API 走 OAuth2 password flow：表單欄位叫 username，內容放 email。
    final body = await _send(
      'POST',
      '/auth/login',
      form: {'username': email, 'password': password},
      auth: false,
    );
    await _saveTokens(body as Map<String, dynamic>);
    return me();
  }

  Future<UserProfile> register(
    String email,
    String password, {
    String? fullName,
  }) async {
    await _send(
      'POST',
      '/auth/register',
      json: {
        'email': email,
        'password': password,
        if (fullName != null && fullName.isNotEmpty) 'full_name': fullName,
      },
      auth: false,
    );
    return login(email, password);
  }

  Future<void> logout() async {
    final refresh = _tokens?.refresh;
    if (refresh != null) {
      try {
        await _send(
          'POST',
          '/auth/logout',
          json: {'refresh_token': refresh},
          auth: false,
        );
      } on ApiException {
        // 連不上伺服器也要能登出，本機 token 照清。
      }
    }
    await _clearTokens();
  }

  Future<UserProfile> me() async {
    final body = await _send('GET', '/auth/me');
    return UserProfile.fromJson(body as Map<String, dynamic>);
  }

  // ── 分類 ──────────────────────────────────────────────

  Future<List<LedgerCategory>> categories() async {
    final body = await _send('GET', '/categories/');
    return [
      for (final item in body as List<dynamic>)
        LedgerCategory.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<LedgerCategory> createCategory({
    required String name,
    required TxType type,
    required String icon,
  }) async {
    final body = await _send(
      'POST',
      '/categories/',
      json: {'name': name, 'type': type.categoryValue, 'icon_type': icon},
    );
    return LedgerCategory.fromJson(body as Map<String, dynamic>);
  }

  Future<void> deleteCategory(String id) async {
    await _send('DELETE', '/categories/$id');
  }

  // ── 首頁、記帳 ────────────────────────────────────────

  Future<HomeSummary> home() async {
    final body = await _send('GET', '/home');
    return HomeSummary.fromJson(body as Map<String, dynamic>);
  }

  Future<DayLedger> transactions(DateTime day, TxType type) async {
    final body = await _send(
      'GET',
      '/transactions',
      query: {'on': apiDate(day), 'type': type.txValue},
    );
    return DayLedger.fromJson(body as Map<String, dynamic>);
  }

  /// [amount] 直接送使用者輸入的字串，避免浮點數誤差。
  Future<LedgerEntry> createTransaction({
    required String categoryId,
    required TxType type,
    required String amount,
    required String title,
    required DateTime occurredAt,
  }) async {
    final body = await _send(
      'POST',
      '/transactions',
      json: {
        'category_id': categoryId,
        'type': type.txValue,
        'amount': amount,
        'title': title,
        'occurred_at': occurredAt.toUtc().toIso8601String(),
      },
    );
    return LedgerEntry.fromJson(body as Map<String, dynamic>);
  }

  Future<void> deleteTransaction(String id) async {
    await _send('DELETE', '/transactions/$id');
  }

  Future<void> setMonthlyBudget(String amount) async {
    await _send('PUT', '/budgets/current', json: {'amount': amount});
  }

  // ── 底層 ──────────────────────────────────────────────

  /// 帶 token 的請求。遇到 401 會先用 refresh token 換一張新的再重試一次。
  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
    Map<String, String>? query,
    bool auth = true,
  }) async {
    Future<http.Response> once() => _request(
      method,
      path,
      json: json,
      form: form,
      query: query,
      auth: auth,
    );

    var response = await once();
    if (auth && response.statusCode == 401 && _tokens != null) {
      if (await _refreshTokens()) {
        response = await once();
      } else {
        onSessionExpired?.call();
        throw ApiException('登入已過期，請重新登入', statusCode: 401);
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.bodyBytes.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    }
    throw ApiException(_errorMessage(response), statusCode: response.statusCode);
  }

  Future<http.Response> _request(
    String method,
    String path, {
    Map<String, dynamic>? json,
    Map<String, String>? form,
    Map<String, String>? query,
    required bool auth,
  }) async {
    final uri = Uri.parse(
      '$baseUrl$path',
    ).replace(queryParameters: query?.isEmpty ?? true ? null : query);
    final request = http.Request(method, uri);
    final token = _tokens?.access;
    if (auth && token != null) request.headers['Authorization'] = 'Bearer $token';
    if (form != null) {
      request.bodyFields = form;
    } else if (json != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(json);
    }
    try {
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 15));
      return await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException('伺服器沒有回應（$baseUrl）');
    } on SocketException {
      throw ApiException('無法連線到伺服器（$baseUrl）');
    } on http.ClientException {
      throw ApiException('無法連線到伺服器（$baseUrl）');
    }
  }

  /// 同時間多個請求都 401 時只換一次，因為 refresh token 用過就作廢。
  Future<bool> _refreshTokens() =>
      _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<bool> _doRefresh() async {
    final refresh = _tokens?.refresh;
    if (refresh == null) return false;
    final response = await _request(
      'POST',
      '/auth/refresh',
      json: {'refresh_token': refresh},
      auth: false,
    );
    if (response.statusCode == 200) {
      await _saveTokens(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );
      return true;
    }
    if (response.statusCode == 401) {
      await _clearTokens();
      return false;
    }
    throw ApiException(_errorMessage(response), statusCode: response.statusCode);
  }

  String _errorMessage(http.Response response) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final detail = body is Map<String, dynamic> ? body['detail'] : null;
      if (detail is String && detail.isNotEmpty) return detail;
      if (detail is List && detail.isNotEmpty && detail.first is Map) {
        final loc = (detail.first as Map)['loc'];
        final field = loc is List && loc.isNotEmpty ? '${loc.last}' : '';
        return switch (field) {
          'email' => '信箱格式不正確',
          'password' => '密碼格式不正確',
          'amount' => '金額不正確，需大於 0',
          'title' => '標題需為 1 到 80 個字',
          'name' => '分類名稱不正確',
          _ => '輸入內容不正確',
        };
      }
    } on FormatException {
      // 回的不是 JSON，用下面的通用訊息。
    }
    return '伺服器發生錯誤（${response.statusCode}）';
  }
}
