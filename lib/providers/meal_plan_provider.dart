import 'package:flutter/foundation.dart';
import '../models/meal_plan.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/ai_service.dart';
import '../services/mock_data_service.dart'; // Добавляем импорт

class MealPlanProvider with ChangeNotifier {
  MealPlan? _currentMealPlan;
  List<MealPlan> _mealPlanHistory = [];
  bool _isLoading = false;
  bool _isGenerating = false;
  String? _error;
  String? _aiRecommendations;

  MealPlan? get currentMealPlan => _currentMealPlan;
  List<MealPlan> get mealPlanHistory => _mealPlanHistory;
  bool get isLoading => _isLoading;
  bool get isGenerating => _isGenerating;
  String? get error => _error;
  String? get aiRecommendations => _aiRecommendations;

  Future<void> generateMealPlan({
    required User user,
    DateTime? date,
    Map<String, dynamic>? preferences,
    List<String>? availableStores,
  }) async {
    _isGenerating = true;
    _error = null;
    notifyListeners();

    try {
      // Пока используем моковые данные
      await Future.delayed(Duration(seconds: 2)); // Имитируем загрузку
      
      final mockMealPlan = MockDataService.generateMockMealPlan(
        user, 
        date ?? DateTime.now()
      );
      
      _currentMealPlan = mockMealPlan;
      _addToHistory(_currentMealPlan!);
      
      // Добавляем дополнительные рекомендации
      _aiRecommendations = _generateAdditionalRecommendations(user);

      /* 
      // Код для работы с реальным ИИ (закомментирован)
      final aiMealPlan = await AiService.generateMealPlan(
        user: user,
        targetDate: date ?? DateTime.now(),
        preferences: preferences,
        availableStores: availableStores,
      );

      if (aiMealPlan != null) {
        _currentMealPlan = aiMealPlan;
        _addToHistory(_currentMealPlan!);
        _loadRecommendations(user, aiMealPlan);
      } else {
        await _generateFallbackMealPlan(user, date, preferences);
      }
      */
    } catch (e) {
      _error = 'Ошибка генерации рациона: $e';
      print('Error generating meal plan: $e');
    }

    _isGenerating = false;
    notifyListeners();
  }

  String _generateAdditionalRecommendations(User user) {
    List<String> tips = [];
    
    if (user.goal == 'lose_weight') {
      tips.add('💡 Для эффективного похудения рекомендуется сочетать правильное питание с регулярными тренировками.');
      tips.add('🥤 Пейте стакан воды за 30 минут до еды - это поможет контролировать аппетит.');
    } else if (user.goal == 'build_muscle') {
      tips.add('💪 Для роста мышц важно потреблять достаточно белка - 1.6-2.2г на кг веса тела.');
      tips.add('🏋️ Не забывайте про силовые тренировки 3-4 раза в неделю.');
    }
    
    tips.add('😴 Качественный сон (7-9 часов) критически важен для достижения ваших целей.');
    tips.add('📱 Отслеживайте свой прогресс и корректируйте рацион при необходимости.');
    
    return tips.join('\n\n');
  }

  Future<void> _generateFallbackMealPlan(
    User user, 
    DateTime? date, 
    Map<String, dynamic>? preferences,
  ) async {
    try {
      final response = await ApiService.post('/meal-plans/generate', data: {
        'user_id': user.id,
        'date': (date ?? DateTime.now()).toIso8601String(),
        'preferences': preferences ?? {},
      });

      if (response.statusCode == 200) {
        _currentMealPlan = MealPlan.fromJson(response.data);
        _addToHistory(_currentMealPlan!);
      } else {
        _error = 'Ошибка генерации рациона';
      }
    } catch (e) {
      _error = 'Ошибка подключения к серверу';
      print('Fallback generation error: $e');
    }
  }

  Future<void> _loadRecommendations(User user, MealPlan mealPlan) async {
    try {
      final recommendations = await AiService.getNutritionRecommendations(
        user: user,
        currentPlan: mealPlan,
      );
      
      if (recommendations != null) {
        _aiRecommendations = recommendations;
        notifyListeners();
      }
    } catch (e) {
      print('Error loading recommendations: $e');
    }
  }

  Future<void> loadMealPlan(DateTime date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Проверяем, есть ли план в истории
      final existingPlan = _mealPlanHistory.firstWhere(
        (plan) => 
          plan.date.day == date.day &&
          plan.date.month == date.month &&
          plan.date.year == date.year,
        orElse: () => throw StateError('Plan not found'),
      );
      
      _currentMealPlan = existingPlan;
    } catch (e) {
      // Если плана нет в истории, пытаемся загрузить с сервера
      try {
        final response = await ApiService.get(
          '/meal-plans/${date.toIso8601String().split('T')[0]}'
        );

        if (response.statusCode == 200) {
          _currentMealPlan = MealPlan.fromJson(response.data);
        } else if (response.statusCode == 404) {
          _currentMealPlan = null;
        } else {
          _error = 'Ошибка загрузки рациона';
        }
      } catch (e) {
        // Если сервер недоступен, просто показываем null
        _currentMealPlan = null;
        print('Error loading meal plan: $e');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveMealPlan(MealPlan mealPlan) async {
    try {
      final response = await ApiService.post('/meal-plans', data: mealPlan.toJson());
      
      if (response.statusCode == 200) {
        _currentMealPlan = MealPlan.fromJson(response.data);
        _addToHistory(_currentMealPlan!);
        notifyListeners();
      }
    } catch (e) {
      print('Error saving meal plan: $e');
    }
  }

  Future<Map<String, dynamic>?> analyzeProgress(User user) async {
    try {
      return await AiService.analyzeProgress(
        user: user,
        mealPlanHistory: _mealPlanHistory,
      );
    } catch (e) {
      print('Error analyzing progress: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> suggestAlternatives({
    required String productName,
    required User user,
    List<String>? availableStores,
  }) async {
    try {
      return await AiService.suggestAlternatives(
        productName: productName,
        user: user,
        availableStores: availableStores,
      );
    } catch (e) {
      print('Error suggesting alternatives: $e');
      return null;
    }
  }

  void _addToHistory(MealPlan mealPlan) {
    _mealPlanHistory.removeWhere((plan) => 
      plan.date.day == mealPlan.date.day &&
      plan.date.month == mealPlan.date.month &&
      plan.date.year == mealPlan.date.year
    );
    _mealPlanHistory.insert(0, mealPlan);
    
    // Ограничиваем историю 30 днями
    if (_mealPlanHistory.length > 30) {
      _mealPlanHistory = _mealPlanHistory.take(30).toList();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearRecommendations() {
    _aiRecommendations = null;
    notifyListeners();
  }
}