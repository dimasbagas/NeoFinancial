class Transaction {
  final String id;
  final DateTime date;
  final double amount;
  final String category;
  final String description;
  final bool isIncome; // true for income, false for expense
  final String? receiptPath;

  Transaction({
    required this.id,
    required this.date,
    required this.amount,
    required this.category,
    required this.description,
    required this.isIncome,
    this.receiptPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'amount': amount,
      'category': category,
      'description': description,
      'isIncome': isIncome ? 1 : 0,
      'receiptPath': receiptPath,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      date: DateTime.parse(map['date']),
      amount: map['amount'],
      category: map['category'],
      description: map['description'],
      isIncome: map['isIncome'] == 1,
      receiptPath: map['receiptPath'],
    );
  }
}
