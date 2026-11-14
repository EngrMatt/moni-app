import 'package:flutter/widgets.dart';

import '../data/moni_api.dart';
import '../domain/models.dart';

enum AuthStatus { checking, signedOut, signedIn }

class MoniController extends ChangeNotifier {
  MoniController(this.api) {
    api.onSessionExpired = _handleSessionExpired;
  }

  final MoniApi api;

  AuthStatus status = AuthStatus.checking;
  UserProfile? user;

  /// 登入頁上方的提示，例如「登入已過期」。
  String? authMessage;

  MoniRoute route = MoniRoute.home;
  List<LedgerCategory> categories = const [];

  bool get showTabs => status == AuthStatus.signedIn;

  // ── 登入 ──────────────────────────────────────────────

  /// App 啟動時呼叫：有存 token 就嘗試接續上次的登入。
  Future<void> start() async {
    try {
      if (!await api.restoreSession()) {
        _signedOut();
        return;
      }
      user = await api.me();
      status = AuthStatus.signedIn;
      notifyListeners();
      await loadCategories();
    } on ApiException catch (e) {
      // token 過期時 onSessionExpired 已經處理過；剩下的（沒連上、伺服器錯誤）退回登入頁並顯示原因。
      if (status == AuthStatus.checking) _signedOut(message: e.message);
    }
  }

  Future<void> login(String email, String password) async {
    user = await api.login(email, password);
    await _enter();
  }

  Future<void> register(String email, String password, String fullName) async {
    user = await api.register(email, password, fullName: fullName.trim());
    await _enter();
  }

  Future<void> _enter() async {
    authMessage = null;
    route = MoniRoute.home;
    status = AuthStatus.signedIn;
    notifyListeners();
    await loadCategories();
  }

  Future<void> logout() async {
    await api.logout();
    _signedOut();
  }

  void _handleSessionExpired() {
    _signedOut(message: '登入已過期，請重新登入');
  }

  void _signedOut({String? message}) {
    user = null;
    categories = const [];
    route = MoniRoute.home;
    authMessage = message;
    status = AuthStatus.signedOut;
    notifyListeners();
  }

  // ── 分頁 ──────────────────────────────────────────────

  void selectTab(MoniRoute tab) {
    route = tab;
    notifyListeners();
  }

  // ── 分類 ──────────────────────────────────────────────

  Future<void> loadCategories() async {
    try {
      categories = await api.categories();
      notifyListeners();
    } on ApiException {
      // 先保留現有清單；進到分類頁或手動記帳時會再試一次。
    }
  }

  /// 主分類在前，子分類緊跟在所屬主分類後面。
  List<LedgerCategory> categoriesFor(TxType type) {
    final ofType = categories.where((item) => item.type == type).toList();
    final ids = {for (final item in ofType) item.id};
    final roots = ofType.where(
      (item) => item.parentId == null || !ids.contains(item.parentId),
    );
    return [
      for (final root in roots) ...[
        root,
        ...ofType.where((item) => item.parentId == root.id),
      ],
    ];
  }

  Future<void> addCategory(String name, String icon, TxType type) async {
    final created = await api.createCategory(name: name, type: type, icon: icon);
    categories = [...categories, created];
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    await api.deleteCategory(id);
    categories = categories.where((item) => item.id != id).toList();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<MoniController> {
  const AppScope({
    super.key,
    required MoniController controller,
    required super.child,
  }) : super(notifier: controller);

  /// 會跟著 controller 變動重建。
  static MoniController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 不在 widget 樹上');
    return scope!.notifier!;
  }

  /// 不訂閱變動，initState 裡也能用。
  static MoniController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 不在 widget 樹上');
    return scope!.notifier!;
  }
}
