class Product {
  final int id;
  final String name;
  final double caloriesPer100g;
  final double protein;
  final double fats;
  final double carbs;
  final String? imageUrl;
  final String? brand;
  final String? category;

  Product({
    required this.id,
    required this.name,
    required this.caloriesPer100g,
    required this.protein,
    required this.fats,
    required this.carbs,
    this.imageUrl,
    this.brand,
    this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      caloriesPer100g: json['calories_per_100g']?.toDouble() ?? 0.0,
      protein: json['protein']?.toDouble() ?? 0.0,
      fats: json['fats']?.toDouble() ?? 0.0,
      carbs: json['carbs']?.toDouble() ?? 0.0,
      imageUrl: json['image_url'],
      brand: json['brand'],
      category: json['category'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'calories_per_100g': caloriesPer100g,
      'protein': protein,
      'fats': fats,
      'carbs': carbs,
      'image_url': imageUrl,
      'brand': brand,
      'category': category,
    };
  }

  // Расчет КБЖУ для определенного количества грамм
  NutritionInfo getNutritionForAmount(double grams) {
    final multiplier = grams / 100;
    return NutritionInfo(
      calories: caloriesPer100g * multiplier,
      protein: protein * multiplier,
      fats: fats * multiplier,
      carbs: carbs * multiplier,
    );
  }
}

class NutritionInfo {
  final double calories;
  final double protein;
  final double fats;
  final double carbs;

  NutritionInfo({
    required this.calories,
    required this.protein,
    required this.fats,
    required this.carbs,
  });

  NutritionInfo operator +(NutritionInfo other) {
    return NutritionInfo(
      calories: calories + other.calories,
      protein: protein + other.protein,
      fats: fats + other.fats,
      carbs: carbs + other.carbs,
    );
  }
}