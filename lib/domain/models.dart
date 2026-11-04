enum TxType { expense, income }

enum GoalStatus { active, completed, paused }

enum MoniRoute { home, records, coach, goals, profile, food, nearby, report }

enum MealKind { breakfast, lunch, dinner }

enum PriceStatus { estimated, unknown, verified }

class LedgerCategory {
  const LedgerCategory({
    required this.id,
    required this.type,
    required this.label,
    required this.icon,
    required this.isDefault,
    required this.usageCount,
  });

  final String id;
  final TxType type;
  final String label;
  final String icon;
  final bool isDefault;
  final int usageCount;

  LedgerCategory copyWith({int? usageCount}) {
    return LedgerCategory(
      id: id,
      type: type,
      label: label,
      icon: icon,
      isDefault: isDefault,
      usageCount: usageCount ?? this.usageCount,
    );
  }
}

class Transaction {
  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
  });

  final String id;
  final TxType type;
  final int amount;
  final String title;
  final String subtitle;
  final String icon;
  final int tint;
}

class FinancialGoal {
  const FinancialGoal({
    required this.id,
    required this.title,
    required this.rangeLabel,
    required this.currentAmount,
    required this.targetAmount,
    required this.icon,
    required this.color,
    required this.status,
  });

  final String id;
  final String title;
  final String rangeLabel;
  final int currentAmount;
  final int targetAmount;
  final String icon;
  final int color;
  final GoalStatus status;
}

class TodayCategory {
  const TodayCategory({
    required this.icon,
    required this.label,
    required this.amountLabel,
    required this.tint,
  });

  final String icon;
  final String label;
  final String amountLabel;
  final int tint;
}

class DayEntry {
  const DayEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.tint,
  });

  final String icon;
  final String title;
  final String subtitle;
  final int amount;
  final int tint;
}

class MealItem {
  const MealItem({
    required this.id,
    required this.kind,
    required this.label,
    required this.title,
    required this.restaurantName,
    required this.estimatedAmount,
    required this.imageEmoji,
    this.locationLabel,
  });

  final String id;
  final MealKind kind;
  final String label;
  final String title;
  final String restaurantName;
  final int estimatedAmount;
  final String imageEmoji;
  final String? locationLabel;
}

class MealPlan {
  const MealPlan({
    required this.dateLabel,
    required this.totalBudget,
    required this.estimatedTotal,
    required this.meals,
    required this.restrictions,
  });

  final String dateLabel;
  final int totalBudget;
  final int estimatedTotal;
  final List<MealItem> meals;
  final List<String> restrictions;
}

class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.rating,
    required this.distanceLabel,
    required this.cuisineLabel,
    required this.priceLabel,
    required this.priceStatus,
    required this.imageEmoji,
    required this.markerLeft,
    required this.markerTop,
  });

  final String id;
  final String name;
  final double rating;
  final String distanceLabel;
  final String cuisineLabel;
  final String priceLabel;
  final PriceStatus priceStatus;
  final String imageEmoji;
  final double markerLeft;
  final double markerTop;
}

class SettingRow {
  const SettingRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final String icon;
  final String label;
  final String value;
}

sealed class ChatMessage {
  const ChatMessage(this.id);
  final String id;
}

class UserChat extends ChatMessage {
  const UserChat(super.id, this.text);
  final String text;
}

class BotChat extends ChatMessage {
  const BotChat(
    super.id,
    this.texts, {
    this.cardTitle,
    this.cardDetail,
    this.cardPct,
    this.savedNote,
  });

  final List<String> texts;
  final String? cardTitle;
  final String? cardDetail;
  final int? cardPct;
  final String? savedNote;
}
