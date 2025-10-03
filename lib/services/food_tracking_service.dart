import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_entry.dart';
import '../models/product.dart';

class FoodTrackingService {
  static const String _entriesKey = 'food_entries';

  // Добавление записи о еде
  static Future<bool> addFoodEntry(FoodEntry entry) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = prefs.getString(_entriesKey) ?? '[]';
      final List<dynamic> entries = json.decode(entriesJson);
      
      entries.add(entry.toJson());
      await prefs.setString(_entriesKey, json.encode(entries));
      
      return true;
    } catch (e) {
      print('Error adding food entry: $e');
      return false;
    }
  }

  // Получение записей за день
  static Future<List<FoodEntry>> getFoodEntriesForDate(
    String userId, 
    DateTime date,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = prefs.getString(_entriesKey) ?? '[]';
      final List<dynamic> entries = json.decode(entriesJson);
      
      final dateEntries = entries.where((entry) {
        final entryDate = DateTime.parse(entry['timestamp']);
        return entry['user_id'] == userId &&
               entryDate.year == date.year &&
               entryDate.month == date.month &&
               entryDate.day == date.day;
      }).toList();
      
      return dateEntries.map((entry) => FoodEntry.fromJson(entry)).toList();
    } catch (e) {
      print('Error getting food entries: $e');
      return [];
    }
  }

  // Получение записей за период
  static Future<List<FoodEntry>> getFoodEntriesForPeriod(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = prefs.getString(_entriesKey) ?? '[]';
      final List<dynamic> entries = json.decode(entriesJson);
      
      final periodEntries = entries.where((entry) {
        final entryDate = DateTime.parse(entry['timestamp']);
        return entry['user_id'] == userId &&
               entryDate.isAfter(startDate.subtract(Duration(days: 1))) &&
               entryDate.isBefore(endDate.add(Duration(days: 1)));
      }).toList();
      
      return periodEntries.map((entry) => FoodEntry.fromJson(entry)).toList();
    } catch (e) {
      print('Error getting food entries for period: $e');
      return [];
    }
  }

  // Обновление записи
  static Future<bool> updateFoodEntry(FoodEntry updatedEntry) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = prefs.getString(_entriesKey) ?? '[]';
      final List<dynamic> entries = json.decode(entriesJson);
      
      final entryIndex = entries.indexWhere((entry) => entry['id'] == updatedEntry.id);
      if (entryIndex != -1) {
        entries[entryIndex] = updatedEntry.toJson();
        await prefs.setString(_entriesKey, json.encode(entries));
        return true;
      }
      
      return false;
    } catch (e) {
      print('Error updating food entry: $e');
      return false;
    }
  }

  // Удаление записи
  static Future<bool> deleteFoodEntry(String entryId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = prefs.getString(_entriesKey) ?? '[]';
      final List<dynamic> entries = json.decode(entriesJson);
      
      entries.removeWhere((entry) => entry['id'] == entryId);
      await prefs.setString(_entriesKey, json.encode(entries));
      
      return true;
    } catch (e) {
      print('Error deleting food entry: $e');
      return false;
    }
  }

  // Получение статистики по питанию за день - ИСПРАВЛЕНО
  static Future<NutritionInfo> getDailyNutritionStats(
    String userId,
    DateTime date,
  ) async {
    final entries = await getFoodEntriesForDate(userId, date);
    
    // Исправляем: сначала получаем список, потом складываем
    NutritionInfo total = NutritionInfo(calories: 0, protein: 0, fats: 0, carbs: 0);
    
    for (final entry in entries) {
      total = total + entry.nutrition;
    }
    
    return total;
  }

  // Получение статистики по приемам пищи - ИСПРАВЛЕНО
  static Future<Map<MealType, NutritionInfo>> getMealTypeStats(
    String userId,
    DateTime date,
  ) async {
    final entries = await getFoodEntriesForDate(userId, date);
    final Map<MealType, NutritionInfo> stats = {};
    
    for (final mealType in MealType.values) {
      final mealEntries = entries.where((entry) => entry.mealType == mealType);
      
      NutritionInfo mealTotal = NutritionInfo(calories: 0, protein: 0, fats: 0, carbs: 0);
      for (final entry in mealEntries) {
        mealTotal = mealTotal + entry.nutrition;
      }
      
      stats[mealType] = mealTotal;
    }
    
    return stats;
  }

  // Поиск продуктов
  static Future<List<Product>> searchProducts(String query) async {
    // Используем моковые продукты для поиска
    final mockProducts = [
      Product(id: 1, name: 'Куриная грудка', caloriesPer100g: 165, protein: 31, fats: 3.6, carbs: 0, category: 'Мясо'),
      Product(id: 2, name: 'Рис белый', caloriesPer100g: 130, protein: 2.7, fats: 0.3, carbs: 28, category: 'Крупы'),
      Product(id: 3, name: 'Брокколи', caloriesPer100g: 34, protein: 2.8, fats: 0.4, carbs: 7, category: 'Овощи'),
      Product(id: 4, name: 'Овсянка', caloriesPer100g: 389, protein: 16.9, fats: 6.9, carbs: 66.3, category: 'Крупы'),
      Product(id: 5, name: 'Банан', caloriesPer100g: 89, protein: 1.1, fats: 0.3, carbs: 23, category: 'Фрукты'),
      Product(id: 6, name: 'Творог 5%', caloriesPer100g: 121, protein: 16.7, fats: 5, carbs: 1.8, category: 'Молочные продукты'),
      Product(id: 7, name: 'Яблоко', caloriesPer100g: 52, protein: 0.3, fats: 0.2, carbs: 14, category: 'Фрукты'),
      Product(id: 8, name: 'Гречка', caloriesPer100g: 343, protein: 13.3, fats: 3.4, carbs: 62.1, category: 'Крупы'),
      Product(id: 9, name: 'Лосось', caloriesPer100g: 208, protein: 20, fats: 13, carbs: 0, category: 'Рыба'),
      Product(id: 10, name: 'Авокадо', caloriesPer100g: 160, protein: 2, fats: 15, carbs: 9, category: 'Фрукты'),
      Product(id: 11, name: 'Яйцо куриное', caloriesPer100g: 157, protein: 12.7, fats: 11.5, carbs: 0.7, category: 'Яйца'),
      Product(id: 12, name: 'Молоко 2.5%', caloriesPer100g: 52, protein: 2.8, fats: 2.5, carbs: 4.7, category: 'Молочные продукты'),
      Product(id: 13, name: 'Хлеб черный', caloriesPer100g: 214, protein: 4.7, fats: 0.7, carbs: 40.7, category: 'Хлебобулочные'),
      Product(id: 14, name: 'Картофель', caloriesPer100g: 77, protein: 2, fats: 0.4, carbs: 16.3, category: 'Овощи'),
      Product(id: 15, name: 'Морковь', caloriesPer100g: 35, protein: 1.3, fats: 0.1, carbs: 6.9, category: 'Овощи'),
    ];
    
    if (query.isEmpty) return mockProducts;
    
    return mockProducts.where((product) =>
      product.name.toLowerCase().contains(query.toLowerCase()) ||
      (product.category?.toLowerCase().contains(query.toLowerCase()) ?? false)
    ).toList();
  }
}