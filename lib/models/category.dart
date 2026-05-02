class Category {
  final String id;
  final String name;
  final String? parentId; // for subcategories
  final String icon;
  final String color;
  final bool isIncome; // true = pemasukan, false = pengeluaran

  Category({
    required this.id,
    required this.name,
    this.parentId,
    required this.icon,
    required this.color,
    this.isIncome = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'parentId': parentId,
      'icon': icon,
      'color': color,
      'isIncome': isIncome ? 1 : 0,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      parentId: map['parentId'],
      icon: map['icon'],
      color: map['color'],
      isIncome: (map['isIncome'] ?? 0) == 1,
    );
  }
}
