class FoodItem {
  final int? id;
  final String name;
  final double cost;

  const FoodItem({this.id, required this.name, required this.cost});

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'cost': cost,
      };

  factory FoodItem.fromMap(Map<String, Object?> map) => FoodItem(
        id: map['id'] as int,
        name: map['name'] as String,
        cost: (map['cost'] as num).toDouble(),
      );
}
