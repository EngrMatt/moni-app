/// 支出 / 收入。交易用小寫（expense），分類用大寫（EXPENSE），兩邊各有對應值。
enum TxType {
  expense('expense', 'EXPENSE'),
  income('income', 'INCOME');

  const TxType(this.txValue, this.categoryValue);

  final String txValue;
  final String categoryValue;

  static TxType fromCategoryValue(String value) =>
      value.toUpperCase() == 'INCOME' ? income : expense;

  static TxType fromTxValue(String value) =>
      value.toLowerCase() == 'income' ? income : expense;
}

enum MoniRoute { home, records }

/// API 的金額是字串（"120.00"），這裡統一轉成 num。
num parseAmount(Object? value) {
  if (value is num) return value;
  return num.tryParse('$value') ?? 0;
}

class UserProfile {
  const UserProfile({required this.id, required this.email, this.fullName});

  final String id;
  final String email;
  final String? fullName;

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'] as String,
    email: json['email'] as String,
    fullName: json['full_name'] as String?,
  );
}

class LedgerCategory {
  const LedgerCategory({
    required this.id,
    required this.type,
    required this.name,
    required this.icon,
    this.color,
    this.parentId,
  });

  final String id;
  final TxType type;
  final String name;

  /// API 的 icon_type。預設分類用 Utensils、Bus 這類名稱，App 自建的用 restaurant、train。
  final String icon;
  final String? color;
  final String? parentId;

  factory LedgerCategory.fromJson(Map<String, dynamic> json) => LedgerCategory(
    id: json['id'] as String,
    type: TxType.fromCategoryValue(json['type'] as String),
    name: json['name'] as String,
    icon: (json['icon_type'] as String?) ?? '',
    color: json['color'] as String?,
    parentId: json['parent_id'] as String?,
  );
}

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.title,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.accountName,
    required this.occurredAt,
  });

  final String id;
  final TxType type;
  final num amount;
  final String title;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String? categoryColor;
  final String accountName;
  final DateTime occurredAt;

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    final categoryName = (json['category_name'] as String?) ?? '';
    final title = (json['title'] as String?)?.trim();
    return LedgerEntry(
      id: json['id'] as String,
      type: TxType.fromTxValue(json['type'] as String),
      amount: parseAmount(json['amount']),
      title: (title == null || title.isEmpty) ? categoryName : title,
      categoryId: json['category_id'] as String,
      categoryName: categoryName,
      categoryIcon: (json['category_icon'] as String?) ?? '',
      categoryColor: json['category_color'] as String?,
      accountName: (json['account_name'] as String?) ?? '現金',
      occurredAt: DateTime.parse(json['occurred_at'] as String).toLocal(),
    );
  }
}

class DayLedger {
  const DayLedger({
    required this.date,
    required this.type,
    required this.dayTotal,
    required this.monthTotal,
    required this.items,
  });

  final String date;
  final TxType type;
  final num dayTotal;
  final num monthTotal;
  final List<LedgerEntry> items;

  factory DayLedger.fromJson(Map<String, dynamic> json) => DayLedger(
    date: json['date'] as String,
    type: TxType.fromTxValue(json['type'] as String),
    dayTotal: parseAmount(json['day_total']),
    monthTotal: parseAmount(json['month_total']),
    items: [
      for (final item in json['items'] as List<dynamic>)
        LedgerEntry.fromJson(item as Map<String, dynamic>),
    ],
  );
}

class HomeCategory {
  const HomeCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.amount,
  });

  final String id;
  final String name;
  final String icon;
  final String? color;
  final num amount;

  factory HomeCategory.fromJson(Map<String, dynamic> json) => HomeCategory(
    id: json['id'] as String,
    name: json['name'] as String,
    icon: (json['icon_type'] as String?) ?? '',
    color: json['color'] as String?,
    amount: parseAmount(json['amount']),
  );
}

class HomeSummary {
  const HomeSummary({
    required this.displayName,
    required this.today,
    required this.monthExpense,
    required this.monthIncome,
    required this.todayExpense,
    required this.budgetAmount,
    required this.safeToSpendToday,
    required this.daysRemaining,
    required this.budgetProgress,
    required this.categories,
  });

  final String displayName;

  /// 台北時間的今天，格式 yyyy-MM-dd。
  final String today;
  final num monthExpense;
  final num monthIncome;
  final num todayExpense;
  final num? budgetAmount;
  final num? safeToSpendToday;
  final int daysRemaining;
  final double? budgetProgress;
  final List<HomeCategory> categories;

  factory HomeSummary.fromJson(Map<String, dynamic> json) => HomeSummary(
    displayName: json['display_name'] as String,
    today: json['today'] as String,
    monthExpense: parseAmount(json['month_expense']),
    monthIncome: parseAmount(json['month_income']),
    todayExpense: parseAmount(json['today_expense']),
    budgetAmount: json['budget_amount'] == null
        ? null
        : parseAmount(json['budget_amount']),
    safeToSpendToday: json['safe_to_spend_today'] == null
        ? null
        : parseAmount(json['safe_to_spend_today']),
    daysRemaining: (json['days_remaining'] as num).toInt(),
    budgetProgress: (json['budget_progress'] as num?)?.toDouble(),
    categories: [
      for (final item in json['categories'] as List<dynamic>)
        HomeCategory.fromJson(item as Map<String, dynamic>),
    ],
  );
}
