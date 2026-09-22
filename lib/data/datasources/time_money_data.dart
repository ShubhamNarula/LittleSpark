class ShopItem {
  final String name;
  final String emoji;
  final int priceInr;

  const ShopItem({
    required this.name,
    required this.emoji,
    required this.priceInr,
  });
}

class InrCurrency {
  final String label;
  final int value;
  final bool isCoin;
  final String colorHex;

  const InrCurrency({
    required this.label,
    required this.value,
    required this.isCoin,
    required this.colorHex,
  });
}

class TimeMoneyData {
  static const List<InrCurrency> currencies = [
    InrCurrency(label: '₹1 Coin', value: 1, isCoin: true, colorHex: '0xFFB0BEC5'),
    InrCurrency(label: '₹2 Coin', value: 2, isCoin: true, colorHex: '0xFF90A4AE'),
    InrCurrency(label: '₹5 Coin', value: 5, isCoin: true, colorHex: '0xFFFFD54F'),
    InrCurrency(label: '₹10 Coin', value: 10, isCoin: true, colorHex: '0xFFFFB74D'),
    InrCurrency(label: '₹10 Note', value: 10, isCoin: false, colorHex: '0xFF8D6E63'),
    InrCurrency(label: '₹20 Note', value: 20, isCoin: false, colorHex: '0xFFFFB300'),
    InrCurrency(label: '₹50 Note', value: 50, isCoin: false, colorHex: '0xFF4DD0E1'),
    InrCurrency(label: '₹100 Note', value: 100, isCoin: false, colorHex: '0xFFBA68C8'),
  ];

  static const List<ShopItem> shopItems = [
    ShopItem(name: 'Fresh Red Apple', emoji: '🍎', priceInr: 4),
    ShopItem(name: 'Sweet Banana', emoji: '🍌', priceInr: 3),
    ShopItem(name: 'Carton of Milk', emoji: '🥛', priceInr: 5),
    ShopItem(name: 'Juicy Orange', emoji: '🍊', priceInr: 4),
    ShopItem(name: 'Tasty Cookie', emoji: '🍪', priceInr: 2),
    ShopItem(name: 'Toy Car', emoji: '🚗', priceInr: 8),
    ShopItem(name: 'Coloring Book', emoji: '📚', priceInr: 6),
  ];

  static const List<Map<String, dynamic>> clockTimes = [
    {'hour': 1, 'minute': 0, 'label': '1:00', 'words': 'One O’Clock'},
    {'hour': 3, 'minute': 0, 'label': '3:00', 'words': 'Three O’Clock'},
    {'hour': 6, 'minute': 30, 'label': '6:30', 'words': 'Half past Six'},
    {'hour': 9, 'minute': 15, 'label': '9:15', 'words': 'Quarter past Nine'},
    {'hour': 12, 'minute': 0, 'label': '12:00', 'words': 'Twelve O’Clock'},
    {'hour': 4, 'minute': 45, 'label': '4:45', 'words': 'Quarter to Five'},
  ];
}
