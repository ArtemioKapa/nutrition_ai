import 'package:flutter/material.dart';
import 'meal.dart';
import 'product.dart';

class MealPlan {
  final String id;
  final DateTime date;
  final List<Meal> meals;
  final NutritionTargets targets;
  final String? aiRecommendations;
  final List<ShoppingListItem> shoppingList;

  MealPlan({
    required this.id,
    required this.date,
    required this.meals,
    required this.targets,
    this.aiRecommendations,
    this.shoppingList = const [],
  });

  NutritionInfo get totalNutrition {
    return meals.fold(
      NutritionInfo(calories: 0, protein: 0, fats: 0, carbs: 0),
      (total, meal) => total + meal.totalNutrition,
    );
  }

  double get caloriesProgress => totalNutrition.calories / targets.calories;
  double get proteinProgress => totalNutrition.protein / targets.protein;
  double get fatsProgress => totalNutrition.fats / targets.fats;
  double get carbsProgress => totalNutrition.carbs / targets.carbs;

  factory MealPlan.fromJson(Map<String, dynamic> json) {
    return MealPlan(
      id: json['id'],
      date: DateTime.parse(json['date']),
      meals: (json['meals'] as List)
          .map((meal) => Meal.fromJson(meal))
          .toList(),
      targets: NutritionTargets.fromJson(json['targets']),
      aiRecommendations: json['ai_recommendations'],
      shoppingList: (json['shopping_list'] as List? ?? [])
          .map((item) => ShoppingListItem.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'meals': meals.map((meal) => meal.toJson()).toList(),
      'targets': targets.toJson(),
      'ai_recommendations': aiRecommendations,
      'shopping_list': shoppingList.map((item) => item.toJson()).toList(),
    };
  }
}

class NutritionTargets {
  final double calories;
  final double protein;
  final double fats;
  final double carbs;

  NutritionTargets({
    required this.calories,
    required this.protein,
    required this.fats,
    required this.carbs,
  });

  factory NutritionTargets.fromJson(Map<String, dynamic> json) {
    return NutritionTargets(
      calories: json['calories']?.toDouble() ?? 0.0,
      protein: json['protein']?.toDouble() ?? 0.0,
      fats: json['fats']?.toDouble() ?? 0.0,
      carbs: json['carbs']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'protein': protein,
      'fats': fats,
      'carbs': carbs,
    };
  }
}

class ShoppingListItem {
  final Product product;
  final double amount;
  final String unit;
  final List<Store> availableStores;
  final bool isCompleted;

  ShoppingListItem({
    required this.product,
    required this.amount,
    required this.unit,
    this.availableStores = const [],
    this.isCompleted = false,
  });

  factory ShoppingListItem.fromJson(Map<String, dynamic> json) {
    return ShoppingListItem(
      product: Product.fromJson(json['product']),
      amount: json['amount']?.toDouble() ?? 0.0,
      unit: json['unit'],
      availableStores: (json['available_stores'] as List? ?? [])
          .map((store) => Store.fromJson(store))
          .toList(),
      isCompleted: json['is_completed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'amount': amount,
      'unit': unit,
      'available_stores': availableStores.map((store) => store.toJson()).toList(),
      'is_completed': isCompleted,
    };
  }
}

class Store {
  final int id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double? distance; // в километрах
  final String? phone;
  final Map<String, dynamic>? workingHours;
  final String? network; // Сеть магазинов (Пятёрочка, Магнит и т.д.)
  final List<StoreProduct>? availableProducts; // Продукты в магазине
  final double? rating;
  final bool isOpen;

  Store({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.distance,
    this.phone,
    this.workingHours,
    this.network,
    this.availableProducts,
    this.rating,
    this.isOpen = true,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      distance: json['distance']?.toDouble(),
      phone: json['phone'],
      workingHours: json['working_hours'],
      network: json['network'],
      availableProducts: json['available_products'] != null
          ? (json['available_products'] as List)
              .map((item) => StoreProduct.fromJson(item))
              .toList()
          : null,
      rating: json['rating']?.toDouble(),
      isOpen: json['is_open'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'distance': distance,
      'phone': phone,
      'working_hours': workingHours,
      'network': network,
      'available_products': availableProducts?.map((p) => p.toJson()).toList(),
      'rating': rating,
      'is_open': isOpen,
    };
  }

  String get workingHoursText {
    if (workingHours == null) return 'Часы работы не указаны';
    
    final open = workingHours!['open'] as String?;
    final close = workingHours!['close'] as String?;
    
    if (open != null && close != null) {
      return '$open - $close';
    }
    
    return 'Круглосуточно';
  }

  Color get networkColor {
    switch (network?.toLowerCase()) {
      case 'пятёрочка':
        return Colors.red;
      case 'магнит':
        return Colors.blue;
      case 'ашан':
        return Colors.green;
      case 'лента':
        return Colors.orange;
      case 'перекрёсток':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}

class StoreProduct {
  final int productId;
  final Product product;
  final double price; // цена за единицу
  final String unit; // единица измерения (кг, шт, л)
  final bool inStock;
  final int? quantity; // количество в наличии
  final double? discount; // скидка в процентах
  final DateTime? lastUpdated;

  StoreProduct({
    required this.productId,
    required this.product,
    required this.price,
    required this.unit,
    this.inStock = true,
    this.quantity,
    this.discount,
    this.lastUpdated,
  });

  double get finalPrice {
    if (discount != null && discount! > 0) {
      return price * (1 - discount! / 100);
    }
    return price;
  }

  factory StoreProduct.fromJson(Map<String, dynamic> json) {
    return StoreProduct(
      productId: json['product_id'],
      product: Product.fromJson(json['product']),
      price: json['price']?.toDouble() ?? 0.0,
      unit: json['unit'] ?? 'шт',
      inStock: json['in_stock'] ?? true,
      quantity: json['quantity'],
      discount: json['discount']?.toDouble(),
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product': product.toJson(),
      'price': price,
      'unit': unit,
      'in_stock': inStock,
      'quantity': quantity,
      'discount': discount,
      'last_updated': lastUpdated?.toIso8601String(),
    };
  }
}

class StoreProductOffer {
  final Store store;
  final StoreProduct storeProduct;

  StoreProductOffer({
    required this.store,
    required this.storeProduct,
  });

  double get finalPrice => storeProduct.finalPrice;
  double get savings => storeProduct.discount != null 
      ? storeProduct.price * (storeProduct.discount! / 100)
      : 0.0;

  factory StoreProductOffer.fromJson(Map<String, dynamic> json) {
    return StoreProductOffer(
      store: Store.fromJson(json['store']),
      storeProduct: StoreProduct.fromJson(json['store_product']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'store': store.toJson(),
      'store_product': storeProduct.toJson(),
    };
  }
}

class ShoppingCost {
  final Store store;
  final double totalCost;
  final int foundItems;
  final int totalItems;
  final List<StoreProductMatch> matches;

  ShoppingCost({
    required this.store,
    required this.totalCost,
    required this.foundItems,
    required this.totalItems,
    required this.matches,
  });

  double get completionRate => totalItems > 0 ? foundItems / totalItems : 0.0;
  bool get isComplete => foundItems == totalItems;
  double get averageItemCost => foundItems > 0 ? totalCost / foundItems : 0.0;

  factory ShoppingCost.fromJson(Map<String, dynamic> json) {
    return ShoppingCost(
      store: Store.fromJson(json['store']),
      totalCost: json['total_cost']?.toDouble() ?? 0.0,
      foundItems: json['found_items'] ?? 0,
      totalItems: json['total_items'] ?? 0,
      matches: (json['matches'] as List? ?? [])
          .map((item) => StoreProductMatch.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'store': store.toJson(),
      'total_cost': totalCost,
      'found_items': foundItems,
      'total_items': totalItems,
      'matches': matches.map((match) => match.toJson()).toList(),
    };
  }
}

class StoreProductMatch {
  final ShoppingListItem shoppingItem;
  final StoreProduct storeProduct;
  final double cost;

  StoreProductMatch({
    required this.shoppingItem,
    required this.storeProduct,
    required this.cost,
  });

  double get unitPrice => cost / shoppingItem.amount;
  double get savings => storeProduct.discount != null 
      ? cost * (storeProduct.discount! / 100)
      : 0.0;

  factory StoreProductMatch.fromJson(Map<String, dynamic> json) {
    return StoreProductMatch(
      shoppingItem: ShoppingListItem.fromJson(json['shopping_item']),
      storeProduct: StoreProduct.fromJson(json['store_product']),
      cost: json['cost']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shopping_item': shoppingItem.toJson(),
      'store_product': storeProduct.toJson(),
      'cost': cost,
    };
  }
}

class BudgetOptimizationSuggestion {
  final OptimizationType type;
  final String title;
  final String description;
  final double potentialSavings;
  final Store? store;
  final StoreProduct? alternativeProduct;

  BudgetOptimizationSuggestion({
    required this.type,
    required this.title,
    required this.description,
    required this.potentialSavings,
    this.store,
    this.alternativeProduct,
  });

  String get savingsText => '${potentialSavings.toStringAsFixed(0)} ₽';
  
  IconData get icon {
    switch (type) {
      case OptimizationType.storeChoice:
        return Icons.store;
      case OptimizationType.productAlternative:
        return Icons.swap_horiz;
      case OptimizationType.quantityAdjustment:
        return Icons.scale;
      case OptimizationType.discountOpportunity:
        return Icons.local_offer;
    }
  }

  Color get color {
    switch (type) {
      case OptimizationType.storeChoice:
        return Colors.blue;
      case OptimizationType.productAlternative:
        return Colors.green;
      case OptimizationType.quantityAdjustment:
        return Colors.orange;
      case OptimizationType.discountOpportunity:
        return Colors.red;
    }
  }

  factory BudgetOptimizationSuggestion.fromJson(Map<String, dynamic> json) {
    return BudgetOptimizationSuggestion(
      type: OptimizationType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => OptimizationType.storeChoice,
      ),
      title: json['title'],
      description: json['description'],
      potentialSavings: json['potential_savings']?.toDouble() ?? 0.0,
      store: json['store'] != null ? Store.fromJson(json['store']) : null,
      alternativeProduct: json['alternative_product'] != null 
          ? StoreProduct.fromJson(json['alternative_product']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.toString().split('.').last,
      'title': title,
      'description': description,
      'potential_savings': potentialSavings,
      'store': store?.toJson(),
      'alternative_product': alternativeProduct?.toJson(),
    };
  }
}

enum OptimizationType {
  storeChoice,
  productAlternative,
  quantityAdjustment,
  discountOpportunity,
}

extension OptimizationTypeExtension on OptimizationType {
  String get displayName {
    switch (this) {
      case OptimizationType.storeChoice:
        return 'Выбор магазина';
      case OptimizationType.productAlternative:
        return 'Альтернативный продукт';
      case OptimizationType.quantityAdjustment:
        return 'Корректировка количества';
      case OptimizationType.discountOpportunity:
        return 'Скидка';
    }
  }
}