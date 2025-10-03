import 'package:flutter/material.dart'; // Добавляем импорт для Color
import 'product.dart';

class FoodEntry {
  final String id;
  final Product product;
  final double amount; // в граммах
  final DateTime timestamp;
  final MealType mealType;
  final String? notes;
  final String userId;

  FoodEntry({
    required this.id,
    required this.product,
    required this.amount,
    required this.timestamp,
    required this.mealType,
    this.notes,
    required this.userId,
  });

  NutritionInfo get nutrition => product.getNutritionForAmount(amount);

  factory FoodEntry.fromJson(Map<String, dynamic> json) {
    return FoodEntry(
      id: json['id'],
      product: Product.fromJson(json['product']),
      amount: json['amount']?.toDouble() ?? 0.0,
      timestamp: DateTime.parse(json['timestamp']),
      mealType: MealType.values.firstWhere(
        (e) => e.toString().split('.').last == json['meal_type'],
        orElse: () => MealType.other,
      ),
      notes: json['notes'],
      userId: json['user_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product.toJson(),
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
      'meal_type': mealType.toString().split('.').last,
      'notes': notes,
      'user_id': userId,
    };
  }

  FoodEntry copyWith({
    String? id,
    Product? product,
    double? amount,
    DateTime? timestamp,
    MealType? mealType,
    String? notes,
    String? userId,
  }) {
    return FoodEntry(
      id: id ?? this.id,
      product: product ?? this.product,
      amount: amount ?? this.amount,
      timestamp: timestamp ?? this.timestamp,
      mealType: mealType ?? this.mealType,
      notes: notes ?? this.notes,
      userId: userId ?? this.userId,
    );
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

  Color get color {
    switch (this) {
      case MealType.breakfast:
        return Colors.orange;
      case MealType.lunch:
        return Colors.blue;
      case MealType.dinner:
        return Colors.purple;
      case MealType.snack:
        return Colors.green;
      case MealType.other:
        return Colors.grey;
    }
  }
}