import '../utils/formatters.dart';
import 'food_item.dart';

class PlanItem { //one item saved inside a given plan
  final int? foodItemId;
  final String name;
  final double cost;

  const PlanItem({this.foodItemId, required this.name, required this.cost});

  factory PlanItem.fromFoodItem(FoodItem item) => //copies amenu item into a plan item
      PlanItem(foodItemId: item.id, name: item.name, cost: item.cost);

  Map<String, Object?> toMap(int planId) => {
        'plan_id': planId,
        'food_item_id': foodItemId,
        'food_name': name,
        'food_cost': cost,
      };

  factory PlanItem.fromMap(Map<String, Object?> map) => PlanItem(
        foodItemId: map['food_item_id'] as int?,
        name: map['food_name'] as String,
        cost: (map['food_cost'] as num).toDouble(),
      );
}

class OrderPlan {
  final int? id;
  final DateTime date;
  final double targetCost;
  final List<PlanItem> items;

  const OrderPlan({
    this.id,
    required this.date,
    required this.targetCost,
    required this.items,
  });

  double get totalCost => items.fold(0.0, (sum, item) => sum + item.cost); //sum of item costs

  Map<String, Object?> toMap() => { //AI assisted, converts a database row
        if (id != null) 'id': id,
        'plan_date': toStorageDate(date),
        'target_cost': targetCost,
      };

  factory OrderPlan.fromMap(Map<String, Object?> map, List<PlanItem> items) => // builds a plan from the database row and its respective items
      OrderPlan(
        id: map['id'] as int,
        date: fromStorageDate(map['plan_date'] as String),
        targetCost: (map['target_cost'] as num).toDouble(),
        items: items,
      );
}
