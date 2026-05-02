class Asset {
  String id;
  String name;
  double value;
  String type; // e.g., 'cash', 'property', 'investment'
  String description;

  Asset({
    required this.id,
    required this.name,
    required this.value,
    required this.type,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'value': value,
      'type': type,
      'description': description,
    };
  }

  factory Asset.fromMap(Map<String, dynamic> map) {
    return Asset(
      id: map['id'],
      name: map['name'],
      value: map['value'],
      type: map['type'],
      description: map['description'],
    );
  }
}
