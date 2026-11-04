import 'package:flutter/widgets.dart';

import '../data/catalog.dart';
import '../domain/models.dart';

class MoniController extends ChangeNotifier {
  MoniRoute route = MoniRoute.home;
  MoniRoute foodBack = MoniRoute.home;
  Restaurant? selectedRestaurant;
  List<LedgerCategory> categories = createDefaultCategories();

  bool get showTabs => route.index <= MoniRoute.profile.index;

  void selectTab(MoniRoute tab) {
    route = tab;
    notifyListeners();
  }

  void openFood() {
    if (showTabs) foodBack = route;
    route = MoniRoute.food;
    notifyListeners();
  }

  void backFromFood() {
    route = foodBack;
    notifyListeners();
  }

  void openNearby() {
    route = MoniRoute.nearby;
    notifyListeners();
  }

  void backFromNearby() {
    route = MoniRoute.food;
    notifyListeners();
  }

  void selectRestaurant(Restaurant restaurant) {
    selectedRestaurant = restaurant;
    route = MoniRoute.food;
    notifyListeners();
  }

  void openReport() {
    route = MoniRoute.report;
    notifyListeners();
  }

  void backFromReport() {
    route = MoniRoute.records;
    notifyListeners();
  }

  void addCategory(String label, String icon, TxType type) {
    categories = [
      ...categories,
      LedgerCategory(
        id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
        type: type,
        label: label,
        icon: icon,
        isDefault: false,
        usageCount: 0,
      ),
    ];
    notifyListeners();
  }

  void deleteCategory(String id) {
    categories = categories.where((item) => item.id != id).toList();
    notifyListeners();
  }

  void bumpUsage(String id) {
    categories = [
      for (final item in categories)
        if (item.id == id)
          item.copyWith(usageCount: item.usageCount + 1)
        else
          item,
    ];
    notifyListeners();
  }

  void restoreDefaultCategories() {
    final kept = categories.where(
      (item) => !item.isDefault && item.usageCount > 0,
    );
    categories = [...createDefaultCategories(), ...kept];
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<MoniController> {
  const AppScope({
    super.key,
    required MoniController controller,
    required super.child,
  }) : super(notifier: controller);

  static MoniController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 不在 widget 樹上');
    return scope!.notifier!;
  }
}
