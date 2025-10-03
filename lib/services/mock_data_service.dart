import '../models/user.dart';
import '../models/meal_plan.dart';
import '../models/meal.dart';
import '../models/product.dart';

class MockDataService {
  // Моковые продукты
  static List<Product> get mockProducts => [
    Product(
      id: 1,
      name: 'Куриная грудка',
      caloriesPer100g: 165,
      protein: 31,
      fats: 3.6,
      carbs: 0,
      category: 'Мясо',
    ),
    Product(
      id: 2,
      name: 'Рис белый',
      caloriesPer100g: 130,
      protein: 2.7,
      fats: 0.3,
      carbs: 28,
      category: 'Крупы',
    ),
    Product(
      id: 3,
      name: 'Брокколи',
      caloriesPer100g: 34,
      protein: 2.8,
      fats: 0.4,
      carbs: 7,
      category: 'Овощи',
    ),
    Product(
      id: 4,
      name: 'Овсянка',
      caloriesPer100g: 389,
      protein: 16.9,
      fats: 6.9,
      carbs: 66.3,
      category: 'Крупы',
    ),
    Product(
      id: 5,
      name: 'Банан',
      caloriesPer100g: 89,
      protein: 1.1,
      fats: 0.3,
      carbs: 23,
      category: 'Фрукты',
    ),
    Product(
      id: 6,
      name: 'Творог 5%',
      caloriesPer100g: 121,
      protein: 16.7,
      fats: 5,
      carbs: 1.8,
      category: 'Молочные продукты',
    ),
  ];

  // Генерация мокового рациона
  static MealPlan generateMockMealPlan(User user, DateTime date) {
    // Рассчитываем целевые КБЖУ на основе данных пользователя
    final targets = _calculateNutritionTargets(user);
    
    // Создаем приемы пищи
    final meals = [
      _createBreakfast(),
      _createLunch(),
      _createDinner(),
      _createSnack(),
    ];

    // Создаем список покупок
    final shoppingList = _createShoppingList(meals);

    return MealPlan(
      id: 'mock_${date.millisecondsSinceEpoch}',
      date: date,
      meals: meals,
      targets: targets,
      aiRecommendations: _generateMockRecommendations(user),
      shoppingList: shoppingList,
    );
  }

  static NutritionTargets _calculateNutritionTargets(User user) {
    // Простой расчет BMR по формуле Миффлина-Сан Жеора
    double bmr = 0;
    
    if (user.weight != null && user.height != null && user.age != null) {
      if (user.gender == 'male') {
        bmr = 88.362 + (13.397 * user.weight!) + (4.799 * user.height!) - (5.677 * user.age!);
      } else {
        bmr = 447.593 + (9.247 * user.weight!) + (3.098 * user.height!) - (4.330 * user.age!);
      }
    } else {
      bmr = 1800; // Значение по умолчанию
    }

    // Коэффициент активности
    double activityMultiplier = 1.2;
    switch (user.activityLevel) {
      case 'light':
        activityMultiplier = 1.375;
        break;
      case 'moderate':
        activityMultiplier = 1.55;
        break;
      case 'active':
        activityMultiplier = 1.725;
        break;
      case 'very_active':
        activityMultiplier = 1.9;
        break;
    }

    double calories = bmr * activityMultiplier;

    // Корректируем под цель
    switch (user.goal) {
      case 'lose_weight':
        calories *= 0.85; // Дефицит 15%
        break;
      case 'gain_weight':
      case 'build_muscle':
        calories *= 1.15; // Профицит 15%
        break;
    }

    // Рассчитываем БЖУ
    double protein = (calories * 0.25) / 4; // 25% от калорий
    double fats = (calories * 0.25) / 9; // 25% от калорий
    double carbs = (calories * 0.50) / 4; // 50% от калорий

    return NutritionTargets(
      calories: calories,
      protein: protein,
      fats: fats,
      carbs: carbs,
    );
  }

  static Meal _createBreakfast() {
    return Meal(
      id: 'breakfast_1',
      name: 'Овсяная каша с бананом',
      type: MealType.breakfast,
      plannedTime: DateTime.now().copyWith(hour: 8, minute: 0),
      items: [
        MealItem(
          product: mockProducts[3], // Овсянка
          amount: 50,
        ),
        MealItem(
          product: mockProducts[4], // Банан
          amount: 100,
        ),
      ],
      instructions: 'Сварите овсянку на воде или молоке. Добавьте нарезанный банан. По желанию можно добавить мед или корицу.',
    );
  }

  static Meal _createLunch() {
    return Meal(
      id: 'lunch_1',
      name: 'Куриная грудка с рисом и брокколи',
      type: MealType.lunch,
      plannedTime: DateTime.now().copyWith(hour: 13, minute: 0),
      items: [
        MealItem(
          product: mockProducts[0], // Куриная грудка
          amount: 150,
        ),
        MealItem(
          product: mockProducts[1], // Рис
          amount: 80,
        ),
        MealItem(
          product: mockProducts[2], // Брокколи
          amount: 200,
        ),
      ],
      instructions: 'Отварите куриную грудку и рис. Брокколи приготовьте на пару или отварите. Подавайте вместе с небольшим количеством оливкового масла.',
    );
  }

  static Meal _createDinner() {
    return Meal(
      id: 'dinner_1',
      name: 'Творог с овощами',
      type: MealType.dinner,
      plannedTime: DateTime.now().copyWith(hour: 19, minute: 0),
      items: [
        MealItem(
          product: mockProducts[5], // Творог
          amount: 200,
        ),
        MealItem(
          product: mockProducts[2], // Брокколи
          amount: 150,
        ),
      ],
      instructions: 'Творог можно есть свежим или приготовить запеканку. Овощи лучше приготовить на пару или слегка обжарить.',
    );
  }

  static Meal _createSnack() {
    return Meal(
      id: 'snack_1',
      name: 'Фруктовый перекус',
      type: MealType.snack,
      plannedTime: DateTime.now().copyWith(hour: 16, minute: 0),
      items: [
        MealItem(
          product: mockProducts[4], // Банан
          amount: 120,
        ),
      ],
      instructions: 'Можно съесть банан свежим или добавить к нему немного орехов.',
    );
  }

  static List<ShoppingListItem> _createShoppingList(List<Meal> meals) {
    Map<int, double> productAmounts = {};
    
    // Собираем все продукты из всех приемов пищи
    for (final meal in meals) {
      for (final item in meal.items) {
        productAmounts[item.product.id] = 
            (productAmounts[item.product.id] ?? 0) + item.amount;
      }
    }

    // Создаем список покупок
    return productAmounts.entries.map((entry) {
      final product = mockProducts.firstWhere((p) => p.id == entry.key);
      return ShoppingListItem(
        product: product,
        amount: entry.value,
        unit: 'г',
        availableStores: _getMockStores(),
      );
    }).toList();
  }

  static List<Store> _getMockStores() {
    return [
      Store(
        id: 1,
        name: 'Пятёрочка',
        address: 'ул. Ленина, 10',
        latitude: 55.7558,
        longitude: 37.6173,
        distance: 0.5,
        phone: '+7 (800) 555-55-55',
      ),
      Store(
        id: 2,
        name: 'Магнит',
        address: 'пр. Мира, 25',
        latitude: 55.7558,
        longitude: 37.6173,
        distance: 0.8,
        phone: '+7 (800) 200-90-02',
      ),
    ];
  }

  static String _generateMockRecommendations(User user) {
    final recommendations = [
      'Отличный выбор продуктов! Ваш рацион сбалансирован по белкам, жирам и углеводам.',
      'Рекомендую пить больше воды - не менее 2 литров в день.',
      'Старайтесь есть каждые 3-4 часа для поддержания стабильного уровня энергии.',
    ];

    if (user.goal == 'lose_weight') {
      recommendations.add('Для похудения важно создать небольшой дефицит калорий и добавить кардио-тренировки.');
    } else if (user.goal == 'build_muscle') {
      recommendations.add('Для набора мышечной массы увеличьте потребление белка и добавьте силовые тренировки.');
    }

    return recommendations.join(' ');
  }
}