import 'package:dio/dio.dart';
import '../models/user.dart';
import '../models/meal_plan.dart';
import '../utils/constants.dart';

class AiService {
  static final Dio _dio = Dio();

  static void initialize() {
    _dio.options.baseUrl = AppConstants.baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
  }

  /// Генерация персонального рациона питания
  static Future<MealPlan?> generateMealPlan({
    required User user,
    DateTime? targetDate,
    Map<String, dynamic>? preferences,
    List<String>? availableStores,
  }) async {
    try {
      final prompt = _buildMealPlanPrompt(
        user: user,
        targetDate: targetDate ?? DateTime.now(),
        preferences: preferences ?? {},
        availableStores: availableStores ?? [],
      );

      final response = await _dio.post('/ai/generate-meal-plan', data: {
        'user_data': user.toJson(),
        'target_date': (targetDate ?? DateTime.now()).toIso8601String(),
        'preferences': preferences ?? {},
        'available_stores': availableStores ?? [],
        'prompt': prompt,
      });

      if (response.statusCode == 200) {
        return MealPlan.fromJson(response.data);
      }
    } catch (e) {
      print('Error generating meal plan: $e');
    }
    
    return null;
  }

  /// Получение рекомендаций по питанию
  static Future<String?> getNutritionRecommendations({
    required User user,
    required MealPlan currentPlan,
  }) async {
    try {
      final prompt = _buildRecommendationsPrompt(user, currentPlan);
      
      final response = await _dio.post('/ai/get-recommendations', data: {
        'user_data': user.toJson(),
        'meal_plan': currentPlan.toJson(),
        'prompt': prompt,
      });

      if (response.statusCode == 200) {
        return response.data['recommendations'];
      }
    } catch (e) {
      print('Error getting recommendations: $e');
    }
    
    return null;
  }

  /// Анализ прогресса пользователя
  static Future<Map<String, dynamic>?> analyzeProgress({
    required User user,
    required List<MealPlan> mealPlanHistory,
  }) async {
    try {
      final prompt = _buildProgressAnalysisPrompt(user, mealPlanHistory);
      
      final response = await _dio.post('/ai/analyze-progress', data: {
        'user_data': user.toJson(),
        'meal_plan_history': mealPlanHistory.map((plan) => plan.toJson()).toList(),
        'prompt': prompt,
      });

      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      print('Error analyzing progress: $e');
    }
    
    return null;
  }

  /// Подбор альтернативных продуктов
  static Future<List<Map<String, dynamic>>?> suggestAlternatives({
    required String productName,
    required User user,
    List<String>? availableStores,
  }) async {
    try {
      final prompt = _buildAlternativesPrompt(productName, user, availableStores);
      
      final response = await _dio.post('/ai/suggest-alternatives', data: {
        'product_name': productName,
        'user_data': user.toJson(),
        'available_stores': availableStores ?? [],
        'prompt': prompt,
      });

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['alternatives']);
      }
    } catch (e) {
      print('Error suggesting alternatives: $e');
    }
    
    return null;
  }

  // Приватные методы для создания промптов

  static String _buildMealPlanPrompt({
    required User user,
    required DateTime targetDate,
    required Map<String, dynamic> preferences,
    required List<String> availableStores,
  }) {
    final userGoal = _translateGoal(user.goal);
    final activityLevel = _translateActivityLevel(user.activityLevel);
    
    return '''
Ты - профессиональный нутрициолог и ИИ-ассистент. Составь персональный рацион питания на день.

ДАННЫЕ ПОЛЬЗОВАТЕЛЯ:
- Возраст: ${user.age ?? 'не указан'} лет
- Пол: ${user.gender == 'male' ? 'мужской' : user.gender == 'female' ? 'женский' : 'не указан'}
- Вес: ${user.weight ?? 'не указан'} кг
- Рост: ${user.height ?? 'не указан'} см
- Цель: $userGoal
- Уровень активности: $activityLevel
- Аллергии: ${user.allergies ?? 'нет'}

ТРЕБОВАНИЯ:
1. Рассчитай КБЖУ исходя из цели пользователя
2. Составь 4 приема пищи: завтрак, обед, ужин, перекус
3. Используй продукты, доступные в российских супермаркетах
4. Учти предпочтения: ${preferences.toString()}
5. Доступные магазины: ${availableStores.join(', ')}

ФОРМАТ ОТВЕТА:
Верни JSON с рационом, включающий:
- Целевые значения КБЖУ
- Список приемов пищи с продуктами и граммовками
- Рекомендации по приготовлению
- Список покупок с указанием магазинов
- Персональные рекомендации

Будь конкретным и практичным. Учитывай российские пищевые привычки.
''';
  }

  static String _buildRecommendationsPrompt(User user, MealPlan currentPlan) {
    final nutrition = currentPlan.totalNutrition;
    final targets = currentPlan.targets;
    
    return '''
Проанализируй текущий рацион пользователя и дай персональные рекомендации.

ПОЛЬЗОВАТЕЛЬ:
- Цель: ${_translateGoal(user.goal)}
- Вес: ${user.weight} кг, рост: ${user.height} см

ТЕКУЩИЙ РАЦИОН:
- Калории: ${nutrition.calories.round()}/${targets.calories.round()} ккал
- Белки: ${nutrition.protein.round()}/${targets.protein.round()} г
- Жиры: ${nutrition.fats.round()}/${targets.fats.round()} г
- Углеводы: ${nutrition.carbs.round()}/${targets.carbs.round()} г

Дай конкретные рекомендации по:
1. Корректировке рациона
2. Времени приема пищи
3. Дополнительным продуктам
4. Физической активности

Ответ должен быть кратким и практичным (до 200 слов).
''';
  }

  static String _buildProgressAnalysisPrompt(User user, List<MealPlan> history) {
    return '''
Проанализируй прогресс пользователя за последние дни.

ДАННЫЕ:
- Цель: ${_translateGoal(user.goal)}
- Количество дней в анализе: ${history.length}

ИСТОРИЯ ПИТАНИЯ:
${history.take(7).map((plan) {
      final nutrition = plan.totalNutrition;
      return '${plan.date.day}.${plan.date.month}: ${nutrition.calories.round()} ккал';
    }).join('\n')}

Проанализируй:
1. Соблюдение калорийности
2. Баланс БЖУ
3. Регулярность питания
4. Прогресс к цели

Дай оценку от 1 до 10 и конкретные рекомендации для улучшения.
''';
  }

  static String _buildAlternativesPrompt(
    String productName, 
    User user, 
    List<String>? stores,
  ) {
    return '''
Подбери альтернативы продукту "$productName" для пользователя.

КРИТЕРИИ:
- Цель: ${_translateGoal(user.goal)}
- Аллергии: ${user.allergies ?? 'нет'}
- Доступные магазины: ${stores?.join(', ') ?? 'любые'}

Найди 3-5 альтернатив с похожими питательными свойствами.
Для каждой альтернативы укажи:
- Название продукта
- КБЖУ на 100г
- Где можно купить
- Почему это хорошая замена

Отдавай предпочтение доступным и недорогим продуктам.
''';
  }

  static String _translateGoal(String? goal) {
    switch (goal) {
      case 'lose_weight':
        return 'похудение';
      case 'gain_weight':
        return 'набор веса';
      case 'maintain_weight':
        return 'поддержание веса';
      case 'build_muscle':
        return 'набор мышечной массы';
      default:
        return 'поддержание здоровья';
    }
  }

  static String _translateActivityLevel(String? level) {
    switch (level) {
      case 'sedentary':
        return 'малоподвижный образ жизни';
      case 'light':
        return 'легкая активность';
      case 'moderate':
        return 'умеренная активность';
      case 'active':
        return 'высокая активность';
      case 'very_active':
        return 'очень высокая активность';
      default:
        return 'умеренная активность';
    }
  }
}