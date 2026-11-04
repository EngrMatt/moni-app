import '../domain/models.dart';

const mint = 0xFF27C99A;
const mintSoft = 0xFFE1F8F0;
const blue = 0xFF4B8EFF;
const blueSoft = 0xFFEAF1FF;
const yellowSoft = 0xFFFFF7D2;
const coral = 0xFFFF785F;
const coralSoft = 0xFFFFF0EC;
const violet = 0xFF8F6CF6;
const violetSoft = 0xFFF1ECFF;

const mockGoals = <FinancialGoal>[
  FinancialGoal(
    id: 'goal_jp',
    title: '日本旅行',
    rangeLabel: '2026 年 9 月－12 月',
    currentAmount: 23400,
    targetAmount: 50000,
    icon: '✈',
    color: blue,
    status: GoalStatus.active,
  ),
  FinancialGoal(
    id: 'goal_rent',
    title: '租屋預備金',
    rangeLabel: '2026 年 9 月－2027 年 2 月',
    currentAmount: 12000,
    targetAmount: 80000,
    icon: '⌂',
    color: coral,
    status: GoalStatus.active,
  ),
  FinancialGoal(
    id: 'goal_emergency',
    title: '緊急預備金',
    rangeLabel: '持續累積',
    currentAmount: 30000,
    targetAmount: 30000,
    icon: '▱',
    color: mint,
    status: GoalStatus.completed,
  ),
];

const mockTransactions = <Transaction>[
  Transaction(
    id: 'txn_1',
    type: TxType.expense,
    amount: 75,
    title: '晨間咖啡',
    subtitle: '今天 09:12 · 早餐',
    icon: '☕',
    tint: yellowSoft,
  ),
  Transaction(
    id: 'txn_2',
    type: TxType.expense,
    amount: 145,
    title: '午餐便當',
    subtitle: '今天 12:36 · 餐飲',
    icon: '▰',
    tint: coralSoft,
  ),
  Transaction(
    id: 'txn_3',
    type: TxType.expense,
    amount: 500,
    title: '捷運加值',
    subtitle: '昨天 18:20 · 交通',
    icon: '↗',
    tint: blueSoft,
  ),
  Transaction(
    id: 'txn_4',
    type: TxType.income,
    amount: 48000,
    title: '九月薪資',
    subtitle: '9 月 5 日 · 收入',
    icon: '＋',
    tint: mintSoft,
  ),
];

const todayCategories = <TodayCategory>[
  TodayCategory(
    icon: '♜',
    label: '飲食',
    amountLabel: r'$4,320',
    tint: yellowSoft,
  ),
  TodayCategory(icon: '▰', label: '交通', amountLabel: r'$1,200', tint: blueSoft),
  TodayCategory(icon: '⌁', label: '娛樂', amountLabel: r'$980', tint: violetSoft),
];

const ledgerDates = ['11 月 3 日（週二）', '11 月 4 日（今天）', '11 月 5 日（週四）'];

const expenseByDay = <List<DayEntry>>[
  [
    DayEntry(
      icon: '🍜',
      title: '午餐・拉麵',
      subtitle: '12:35 · 現金',
      amount: 135,
      tint: yellowSoft,
    ),
    DayEntry(
      icon: '🚇',
      title: '捷運加值',
      subtitle: '09:10 · 悠遊卡',
      amount: 100,
      tint: blueSoft,
    ),
  ],
  [
    DayEntry(
      icon: '☕',
      title: '早餐・美式咖啡',
      subtitle: '08:20 · 現金',
      amount: 65,
      tint: yellowSoft,
    ),
    DayEntry(
      icon: '🛍',
      title: '日用品',
      subtitle: '18:30 · 現金',
      amount: 180,
      tint: violetSoft,
    ),
  ],
  [
    DayEntry(
      icon: '🍱',
      title: '午餐・便當',
      subtitle: '預計 12:20 · 現金',
      amount: 120,
      tint: mintSoft,
    ),
  ],
];

const incomeEntry = DayEntry(
  icon: '💼',
  title: '薪資收入',
  subtitle: '09:00 · 銀行轉帳',
  amount: 45000,
  tint: mintSoft,
);

const mockChat = <ChatMessage>[
  UserChat('m1', '幫我安排明天三餐，350 元以內，不吃牛，午餐要在公司附近。'),
  BotChat(
    'm2',
    [
      '好的！以下是為你規劃的明日三餐（預估 \$330 / \$350），並已考慮不吃牛與公司位置。',
      '午餐想換成麵、晚餐想吃好一點，都可以直接告訴我。',
    ],
    cardTitle: '明日三餐計畫 · \$330',
    cardDetail: '早餐 \$65 · 午餐 \$120 · 晚餐 \$145',
    cardPct: 94,
  ),
  UserChat('m3', '午餐換成麵，晚餐可以吃好一點。'),
  BotChat('m4', ['沒問題，我會保留早餐與晚餐，替你把午餐調整為公司附近的麵食選項。'], savedNote: '✓ 已更新三餐計畫草稿'),
];

const mockChatSuggestions = ['午餐換成麵', '找公司附近晚餐'];

const preferencePrompt = '「不吃牛。早餐可以省一點，晚餐不能省；午餐希望在公司附近，喜歡麵食。」';
const preferenceTags = ['不吃牛', '晚餐優先', '公司附近'];

const financeSettings = <SettingRow>[
  SettingRow(icon: '◎', label: '每月預算', value: r'$30,000'),
  SettingRow(icon: '♜', label: '飲食預算', value: r'$6,000'),
  SettingRow(icon: '⌖', label: '常用位置', value: '公司、住家'),
  SettingRow(icon: '◇', label: '目標偏好', value: '穩定型'),
  SettingRow(icon: '◷', label: '提醒通知', value: '已開啟'),
];

const accountSettings = <SettingRow>[
  SettingRow(icon: '○', label: '個人資料', value: ''),
  SettingRow(icon: '⇄', label: '資料匯入與匯出', value: ''),
  SettingRow(icon: '⌘', label: '幣別與語言', value: 'TWD'),
  SettingRow(icon: '?', label: '幫助與意見回饋', value: ''),
];

const mockGoalDraftPreview = <(String, String)>[
  ('目標', '日本旅行'),
  ('期間', '2026/09－2026/12'),
  ('目標金額', r'$50,000'),
];

const mockMealPlan = MealPlan(
  dateLabel: '11 月 5 日（明天）',
  totalBudget: 350,
  estimatedTotal: 330,
  restrictions: ['不吃牛', '午餐公司附近'],
  meals: [
    MealItem(
      id: 'meal_1',
      kind: MealKind.breakfast,
      label: '早餐',
      title: '蛋餅＋無糖豆漿',
      restaurantName: '巷口早餐店',
      estimatedAmount: 65,
      imageEmoji: '🍳',
    ),
    MealItem(
      id: 'meal_2',
      kind: MealKind.lunch,
      label: '午餐',
      title: '雞肉便當',
      restaurantName: '好味便當',
      estimatedAmount: 120,
      imageEmoji: '🍱',
      locationLabel: '公司附近 · 350 m',
    ),
    MealItem(
      id: 'meal_3',
      kind: MealKind.dinner,
      label: '晚餐',
      title: '日式烏龍麵',
      restaurantName: '丸龜烏龍麵',
      estimatedAmount: 145,
      imageEmoji: '🍜',
    ),
  ],
);

const mockRestaurants = <Restaurant>[
  Restaurant(
    id: 'rest_1',
    name: '阿城麵館',
    rating: 4.6,
    distanceLabel: '420 m',
    cuisineLabel: '拉麵 · 麵食',
    priceLabel: r'$140',
    priceStatus: PriceStatus.estimated,
    imageEmoji: '🍜',
    markerLeft: 62,
    markerTop: 86,
  ),
  Restaurant(
    id: 'rest_2',
    name: '好味便當',
    rating: 4.6,
    distanceLabel: '350 m',
    cuisineLabel: '便當 · 家常菜',
    priceLabel: r'$120',
    priceStatus: PriceStatus.estimated,
    imageEmoji: '🍱',
    markerLeft: 215,
    markerTop: 63,
  ),
  Restaurant(
    id: 'rest_3',
    name: '小樹飯盒',
    rating: 4.8,
    distanceLabel: '500 m',
    cuisineLabel: '健康餐 · 低脂',
    priceLabel: r'$110',
    priceStatus: PriceStatus.estimated,
    imageEmoji: '🥗',
    markerLeft: 245,
    markerTop: 143,
  ),
];

const categoryIconChoices = [
  'restaurant',
  'coffee',
  'apple',
  'train',
  'shopping',
  'game',
  'home',
  'gift',
  'wallet',
  'movie',
  'tag',
  'grid',
];

List<LedgerCategory> createDefaultCategories() => const [
  LedgerCategory(
    id: 'food',
    type: TxType.expense,
    label: '餐飲',
    icon: 'restaurant',
    isDefault: true,
    usageCount: 5,
  ),
  LedgerCategory(
    id: 'transport',
    type: TxType.expense,
    label: '交通',
    icon: 'train',
    isDefault: true,
    usageCount: 2,
  ),
  LedgerCategory(
    id: 'shopping',
    type: TxType.expense,
    label: '購物',
    icon: 'shopping',
    isDefault: true,
    usageCount: 1,
  ),
  LedgerCategory(
    id: 'entertainment',
    type: TxType.expense,
    label: '娛樂',
    icon: 'game',
    isDefault: true,
    usageCount: 0,
  ),
  LedgerCategory(
    id: 'home',
    type: TxType.expense,
    label: '居家',
    icon: 'home',
    isDefault: true,
    usageCount: 0,
  ),
  LedgerCategory(
    id: 'other-expense',
    type: TxType.expense,
    label: '其他',
    icon: 'grid',
    isDefault: true,
    usageCount: 0,
  ),
  LedgerCategory(
    id: 'salary',
    type: TxType.income,
    label: '薪資',
    icon: 'work',
    isDefault: true,
    usageCount: 2,
  ),
  LedgerCategory(
    id: 'bonus',
    type: TxType.income,
    label: '獎金',
    icon: 'gift',
    isDefault: true,
    usageCount: 0,
  ),
  LedgerCategory(
    id: 'refund',
    type: TxType.income,
    label: '退款',
    icon: 'refund',
    isDefault: true,
    usageCount: 0,
  ),
  LedgerCategory(
    id: 'other-income',
    type: TxType.income,
    label: '其他',
    icon: 'grid',
    isDefault: true,
    usageCount: 0,
  ),
];
