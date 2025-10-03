import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/meal_plan.dart';
import 'store_repository.dart';

class YandexGPTRepository implements AIRepository {
  final String _apiKey;
  final String _folderId;
  final Dio _dio = Dio();

  YandexGPTRepository({
    required String apiKey,
    required String folderId,
  }) : _apiKey = apiKey, _folderId = folderId;

  @override
  Future<String> generateMealPlan({
    required Map<String, dynamic> userProfile,
    required List<Store> availableStores,
    required Map<String, dynamic> preferences,
    double? budget,
  }) async {
    try {
      final prompt = _buildMealPlanPrompt(
        userProfile: userProfile,
        availableStores: availableStores,
        preferences: preferences,
        budget: budget,
      );

      final response = await _dio.post(
        'https://llm.api.cloud.yandex.net/foundationModels/v1/completion',
        options: Options(
          headers: {
            'Authorization': 'Api-Key $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'modelUri': 'gpt://$_folderId/yandexgpt-lite',
          'completionOptions': {
            'stream': false,
            'temperature': 0.3,
            'maxTokens': 2000,
          },
          'messages': [
            {
              'role': 'system',
              'text': 'Ты профессиональный нутрициолог и диетолог. Составляешь персональные рационы питания на основе доступных продуктов и бюджета пользователя.',
            },
            {
              'role': 'user',
              'text': prompt,
            },
          ],
        },
      );

      if (response.statusCode == 200) {
        final result = response.data['result']['alternatives'][0]['message']['text'];
        return result;
      } else {
        throw Exception('YandexGPT API error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error calling YandexGPT: $e');
      // Возвращаем fallback результат
      return _generateFallbackMealPlan(userProfile, availableStores, budget);
    }
  }

  @override
  Future<String> optimizeMealPlanByBudget({
    required String currentPlan,
    required double budget,
    required List<Store> stores,
  }) async {
    try {
      final prompt = _buildBudgetOptimizationPrompt(currentPlan, budget, stores);

      final response = await _dio.post(
        'https://llm.api.cloud.yandex.net/foundationModels/v1/completion',
        options: Options(
          headers: {
            'Authorization': 'Api-Key $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'modelUri': 'gpt://$_folderId/yandexgpt-lite',
          'completionOptions': {
            'stream': false,
            'temperature': 0.2,
            'maxTokens': 1500,
          },
          'messages': [
            {
              'role': 'system',
              'text': 'Ты эксперт по оптимизации рационов питания под бюджет. Помогаешь найти более дешевые альтернативы без потери питательной ценности.',
            },
            {
              'role': 'user',
              'text': prompt,
            },
          ],
        },
      );

      if (response.statusCode == 200) {
        return response.data['result']['alternatives'][0]['message']['text'];
      } else {
        throw Exception('YandexGPT API error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error optimizing meal plan: $e');
      return 'Ошибка оптимизации рациона. Попробуйте позже.';
    }
  }

  @override
  Future<List<String>> suggestAlternativeProducts({
    required String productName,
    required List<Store> availableStores,
    required Map<String, dynamic> userPreferences,
  }) async {
    try {
      final prompt = _buildAlternativesPrompt(productName, availableStores, userPreferences);

      final response = await _dio.post(
        'https://llm.api.cloud.yandex.net/foundationModels/v1/completion',
        options: Options(
          headers: {
            'Authorization': 'Api-Key $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'modelUri': 'gpt://$_folderId/yandexgpt-lite',
          'completionOptions': {
            'stream': false,
            'temperature': 0.4,
            'maxTokens': 1000,
          },
          'messages': [
            {
              'role': 'system',
              'text': 'Ты эксперт по продуктам питания. Предлагаешь альтернативы продуктам с похожими питательными свойствами.',
            },
            {
              'role': 'user',
              'text': prompt,
            },
          ],
        },
      );

      if (response.statusCode == 200) {
        final result = response.data['result']['alternatives'][0]['message']['text'];
        return _parseAlternatives(result);
      } else {
        throw Exception('YandexGPT API error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting alternatives: $e');
      return [];
    }
  }

  String _buildMealPlanPrompt({
    required Map<String, dynamic> userProfile,
    required List<Store> availableStores,
    required Map<String, dynamic> preferences,
    double? budget,
  }) {
    final storesList = availableStores.map((store) => '${store.name} (${store.network})').join(', ');
    final budgetText = budget != null ? '\nБюджет: $budget рублей в день' : '';
    
    return '''
Составь персональный рацион питания на день для пользователя:

ДАННЫЕ ПОЛЬЗОВАТЕЛЯ:
- Возраст: ${userProfile['age'] ?? 'не указан'} лет
- Пол: ${userProfile['gender'] == 'male' ? 'мужской' : userProfile['gender'] == 'female' ? 'женский' : 'не указан'}
- Вес: ${userProfile['weight'] ?? 'не указан'} кг
- Рост: ${userProfile['height'] ?? 'не указан'} см
- Цель: ${_translateGoal(userProfile['goal'])}
- Уровень активности: ${_translateActivityLevel(userProfile['activity_level'])}
- Аллергии: ${userProfile['allergies'] ?? 'нет'}$budgetText

ДОСТУПНЫЕ МАГАЗИНЫ:
$storesList

ПРЕДПОЧТЕНИЯ:
${preferences.toString()}

ТРЕБОВАНИЯ:
1. Рассчитай КБЖУ исходя из цели пользователя
2. Составь 4 приема пищи: завтрак, обед, ужин, перекус
3. Используй только продукты, доступные в указанных магазинах
4. Укажи конкретные граммовки для каждого продукта
5. Если указан бюджет, уложись в него
6. Дай краткие рекомендации по приготовлению

ФОРМАТ ОТВЕТА:
Верни структурированный ответ в формате:
- Целевые КБЖУ
- Завтрак: [список продуктов с граммовками]
- Обед: [список продуктов с граммовками]
- Ужин: [список продуктов с граммовками]
- Перекус: [список продуктов с граммовками]
- Общая стоимость (если указан бюджет)
- Рекомендации по приготовлению
''';
  }

  String _buildBudgetOptimizationPrompt(String currentPlan, double budget, List<Store> stores) {
    final storesList = stores.map((store) => store.name).join(', ');
    
    return '''
Оптимизируй данный рацион питания под бюджет $budget рублей в день:

ТЕКУЩИЙ РАЦИОН:
$currentPlan

ДОСТУПНЫЕ МАГАЗИНЫ:
$storesList

ЗАДАЧА:
1. Сохрани питательную ценность рациона
2. Замени дорогие продукты на более доступные аналоги
3. Уложись в бюджет $budget рублей
4. Сохрани разнообразие питания

Предложи оптимизированный рацион с указанием экономии.
''';
  }

  String _buildAlternativesPrompt(String productName, List<Store> stores, Map<String, dynamic> preferences) {
    return '''
Предложи 3-5 альтернатив продукту "$productName" с похожими питательными свойствами.

КРИТЕРИИ:
- Похожие КБЖУ на 100г
- Доступность в российских супермаркетах
- Учет предпочтений: ${preferences.toString()}
- Примерно такая же или меньшая стоимость

Для каждой альтернативы укажи:
- Название продукта
- КБЖУ на 100г
- Почему это хорошая замена
- Примерная цена
''';
  }

  String _generateFallbackMealPlan(Map<String, dynamic> userProfile, List<Store> stores, double? budget) {
    return '''
Персональный рацион питания

Целевые КБЖУ: 2000 ккал, 150г белков, 67г жиров, 250г углеводов

Завтрак:
- Овсянка - 50г
- Банан - 100г
- Молоко 2.5% - 200мл

Обед:
- Куриная грудка - 150г
- Рис белый - 80г (сухой)
- Брокколи - 200г

Ужин:
- Творог 5% - 200г
- Огурец - 100г

Перекус:
- Яблоко - 150г

Рекомендации: Готовьте на пару или варите. Пейте больше воды.
''';
  }

  List<String> _parseAlternatives(String result) {
    final lines = result.split('\n');
    final alternatives = <String>[];
    
    for (final line in lines) {
      if (line.trim().startsWith('-') || line.trim().startsWith('•')) {
        alternatives.add(line.trim().substring(1).trim());
      }
    }
    
    return alternatives.take(5).toList();
  }

  String _translateGoal(String? goal) {
    switch (goal) {
      case 'lose_weight': return 'похудение';
      case 'gain_weight': return 'набор веса';
      case 'maintain_weight': return 'поддержание веса';
      case 'build_muscle': return 'набор мышечной массы';
      default: return 'поддержание здоровья';
    }
  }

  String _translateActivityLevel(String? level) {
    switch (level) {
      case 'sedentary': return 'малоподвижный образ жизни';
      case 'light': return 'легкая активность';
      case 'moderate': return 'умеренная активность';
      case 'active': return 'высокая активность';
      case 'very_active': return 'очень высокая активность';
      default: return 'умеренная активность';
    }
  }
}