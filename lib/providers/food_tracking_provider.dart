import 'package:flutter/foundation.dart';
import '../models/food_entry.dart';
import '../models/product.dart';
import '../services/food_tracking_service.dart';

class FoodTrackingProvider with ChangeNotifier {
  List<FoodEntry> _todayEntries = [];
  List<Product> _searchResults = [];
  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;
  DateTime _selectedDate = DateTime.now();

  List<FoodEntry> get todayEntries => _todayEntries;
  List<Product> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get error => _error;
  DateTime get selectedDate => _selectedDate;

  // Получение общей статистики за день
  NutritionInfo get todayNutrition {
    return _todayEntries.fold(
      NutritionInfo(calories: 0, protein: 0, fats: 0, carbs: 0),
      (total, entry) => total + entry.nutrition,
    );
  }

  // Получение статистики по приемам пищи
  Map<MealType, List<FoodEntry>> get entriesByMealType {
    final Map<MealType, List<FoodEntry>> grouped = {};
    
    for (final mealType in MealType.values) {
      grouped[mealType] = _todayEntries
          .where((entry) => entry.mealType == mealType)
          .toList();
    }
    
    return grouped;
  }

  // Загрузка записей за выбранную дату
  Future<void> loadEntriesForDate(String userId, DateTime date) async {
    _isLoading = true;
    _error = null;
    _selectedDate = date;
    notifyListeners();

    try {
      _todayEntries = await FoodTrackingService.getFoodEntriesForDate(userId, date);
    } catch (e) {
      _error = 'Ошибка загрузки записей: $e';
      print('Error loading entries: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Добавление записи о еде
  Future<bool> addFoodEntry(FoodEntry entry) async {
    try {
      final success = await FoodTrackingService.addFoodEntry(entry);
      
      if (success) {
        // Если запись за сегодня, добавляем в локальный список
        if (_isSameDay(entry.timestamp, _selectedDate)) {
          _todayEntries.add(entry);
          _todayEntries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          notifyListeners();
        }
        return true;
      }
      
      return false;
    } catch (e) {
      _error = 'Ошибка добавления записи: $e';
      print('Error adding entry: $e');
      notifyListeners();
      return false;
    }
  }

  // Обновление записи
  Future<bool> updateFoodEntry(FoodEntry updatedEntry) async {
    try {
      final success = await FoodTrackingService.updateFoodEntry(updatedEntry);
      
      if (success) {
        final index = _todayEntries.indexWhere((entry) => entry.id == updatedEntry.id);
        if (index != -1) {
          _todayEntries[index] = updatedEntry;
          notifyListeners();
        }
        return true;
      }
      
      return false;
    } catch (e) {
      _error = 'Ошибка обновления записи: $e';
      print('Error updating entry: $e');
      notifyListeners();
      return false;
    }
  }

  // Удаление записи
  Future<bool> deleteFoodEntry(String entryId) async {
    try {
      final success = await FoodTrackingService.deleteFoodEntry(entryId);
      
      if (success) {
        _todayEntries.removeWhere((entry) => entry.id == entryId);
        notifyListeners();
        return true;
      }
      
      return false;
    } catch (e) {
      _error = 'Ошибка удаления записи: $e';
      print('Error deleting entry: $e');
      notifyListeners();
      return false;
    }
  }

  // Поиск продуктов
  Future<void> searchProducts(String query) async {
    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await FoodTrackingService.searchProducts(query);
    } catch (e) {
      _error = 'Ошибка поиска: $e';
      print('Error searching products: $e');
      _searchResults = [];
    }

    _isSearching = false;
    notifyListeners();
  }

  // Очистка результатов поиска
  void clearSearchResults() {
    _searchResults = [];
    notifyListeners();
  }

  // Очистка ошибок
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Получение записей по типу приема пищи
  List<FoodEntry> getEntriesForMealType(MealType mealType) {
    return _todayEntries.where((entry) => entry.mealType == mealType).toList();
  }

  // Получение статистики по типу приема пищи
  NutritionInfo getNutritionForMealType(MealType mealType) {
    final entries = getEntriesForMealType(mealType);
    return entries.fold(
      NutritionInfo(calories: 0, protein: 0, fats: 0, carbs: 0),
      (total, entry) => total + entry.nutrition,
    );
  }

  // Вспомогательный метод для сравнения дат
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
}