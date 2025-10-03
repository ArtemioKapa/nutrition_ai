import 'product.dart';

class MealItem {
  final Product product;
  final double amount; // в граммах
  final String? notes;

  MealItem({
    required this.product,
    required this.amount,
    this.notes,
  });

  NutritionInfo get nutrition => product.getNutritionForAmount(amount);

  factory MealItem.fromJson(Map<String, dynamic> json) {
    return MealItem(
      product: Product.fromJson(json['product']),
      amount: json['amount']?.toDouble() ?? 0.0,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'amount': amount,
      'notes': notes,
    };
  }
}

class Meal {
  final String id;
  final String name;
  final MealType type;
  final List<MealItem> items;
  final DateTime? plannedTime;
  final String? instructions;

  Meal({
    required this.id,
    required this.name,
    required this.type,
    required this.items,
    this.plannedTime,
    this.instructions,
  });

  NutritionInfo get totalNutrition {
    return items.fold(
      NutritionInfo(calories: 0, protein: 0, fats: 0, carbs: 0),
      (total, item) => total + item.nutrition,
    );
  }

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'],
      name: json['name'],
      type: MealType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => MealType.other,
      ),
      items: (json['items'] as List)
          .map((item) => MealItem.fromJson(item))
          .toList(),
      plannedTime: json['planned_time'] != null 
          ? DateTime.parse(json['planned_time'])
          : null,
      instructions: json['instructions'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.toString().split('.').last,
      'items': items.map((item) => item.toJson()).toList(),
      'planned_time': plannedTime?.toIso8601String(),
      'instructions': instructions,
    };
  }
}

enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
  other,
}

extension MealTypeExtension on MealType {
  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return 'Завтрак';
      case MealType.lunch:
        return 'Обед';
      case MealType.dinner:
        return 'Ужин';
      case MealType.snack:
        return 'Перекус';
      case MealType.other:
        return 'Другое';
    }
  }

  String get emoji {
    switch (this) {
      case MealType.breakfast:
        return '🌅';
      case MealType.lunch:
        return '🌞';
      case MealType.dinner:
        return '🌙';
      case MealType.snack:
        return '🍎';
      case MealType.other:
        return '🍽️';
    }
  }
}