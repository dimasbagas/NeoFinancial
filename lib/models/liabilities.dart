class Liability {
  String id;
  String name;
  double amount;
  DateTime dueDate;
  String type; // e.g., 'loan', 'subscription'

  Liability({
    required this.id,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'dueDate': dueDate.toIso8601String(),
      'type': type,
    };
  }

  factory Liability.fromMap(Map<String, dynamic> map) {
    return Liability(
      id: map['id'],
      name: map['name'],
      amount: map['amount'],
      dueDate: DateTime.parse(map['dueDate']),
      type: map['type'],
    );
  }
}
