import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal_plan.dart';
import '../models/product.dart';
import 'location_service.dart';

class StoreService {
  static const String _storesKey = 'nearby_stores';
  static const String _storeProductsKey = 'store_products';

  // Получение ближайших магазинов
  static Future<List<Store>> getNearbyStores({
    double? latitude,
    double? longitude,
    double radiusKm = 5.0,
  }) async {
    try {
      // Если координаты не переданы, получаем текущую геолокацию
      if (latitude == null || longitude == null) {
        final position = await LocationService.getCurrentLocation();
        if (position == null) {
          // Если не удалось получить геолокацию, возвращаем моковые данные для Москвы
          latitude = 55.7558;
          longitude = 37.6173;
        } else {
          latitude = position.latitude;
          longitude = position.longitude;
        }
      }

      // Получаем магазины из кеша или генерируем моковые данные
      final stores = await _getMockStores(latitude!, longitude!, radiusKm);
      
      // Сохраняем в кеш
      await _cacheStores(stores);
      
      return stores;
    } catch (e) {
      print('Error getting nearby stores: $e');
      return [];
    }
  }

  // Получение продуктов конкретного магазина
  static Future<List<StoreProduct>> getStoreProducts(int storeId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final productsJson = prefs.getString('${_storeProductsKey}_$storeId');
      
      if (productsJson != null) {
        final List<dynamic> productsList = json.decode(productsJson);
        return productsList.map((item) => StoreProduct.fromJson(item)).toList();
      }

      // Генерируем моковые продукты для магазина
      final products = await _generateMockStoreProducts(storeId);
      await _cacheStoreProducts(storeId, products);
      
      return products;
    } catch (e) {
      print('Error getting store products: $e');
      return [];
    }
  }

  // Поиск продуктов в ближайших магазинах
  static Future<Map<Store, List<StoreProduct>>> searchProductsInStores(
    String query,
    List<Store> stores,
  ) async {
    final Map<Store, List<StoreProduct>> results = {};
    
    for (final store in stores) {
      final products = await getStoreProducts(store.id);
      final matchingProducts = products.where((storeProduct) =>
        storeProduct.product.name.toLowerCase().contains(query.toLowerCase()) ||
        (storeProduct.product.category?.toLowerCase().contains(query.toLowerCase()) ?? false)
      ).toList();
      
      if (matchingProducts.isNotEmpty) {
        results[store] = matchingProducts;
      }
    }
    
    return results;
  }

  // Получение лучших предложений по продукту
  static Future<List<StoreProductOffer>> getBestOffers(
    String productName,
    List<Store> stores,
  ) async {
    final List<StoreProductOffer> offers = [];
    
    for (final store in stores) {
      final products = await getStoreProducts(store.id);
      final matchingProducts = products.where((storeProduct) =>
        storeProduct.product.name.toLowerCase().contains(productName.toLowerCase())
      ).toList();
      
      for (final storeProduct in matchingProducts) {
        offers.add(StoreProductOffer(
          store: store,
          storeProduct: storeProduct,
        ));
      }
    }
    
    // Сортируем по цене
    offers.sort((a, b) => a.storeProduct.finalPrice.compareTo(b.storeProduct.finalPrice));
    
    return offers;
  }

  // Расчет общей стоимости списка покупок в разных магазинах
  static Future<Map<Store, ShoppingCost>> calculateShoppingCosts(
    List<ShoppingListItem> shoppingList,
    List<Store> stores,
  ) async {
    final Map<Store, ShoppingCost> costs = {};
    
    for (final store in stores) {
      final storeProducts = await getStoreProducts(store.id);
      double totalCost = 0;
      int foundItems = 0;
      final List<StoreProductMatch> matches = [];
      
      for (final shoppingItem in shoppingList) {
        final matchingProduct = storeProducts.firstWhere(
          (sp) => sp.product.id == shoppingItem.product.id,
          orElse: () => throw StateError('Product not found'),
        );
        
        try {
          final match = storeProducts.firstWhere(
            (sp) => sp.product.id == shoppingItem.product.id,
          );
          
          final itemCost = match.finalPrice * (shoppingItem.amount / 100); // Приводим к нужным единицам
          totalCost += itemCost;
          foundItems++;
          
          matches.add(StoreProductMatch(
            shoppingItem: shoppingItem,
            storeProduct: match,
            cost: itemCost,
          ));
        } catch (e) {
          // Продукт не найден в этом магазине
        }
      }
      
      costs[store] = ShoppingCost(
        store: store,
        totalCost: totalCost,
        foundItems: foundItems,
        totalItems: shoppingList.length,
        matches: matches,
      );
    }
    
    return costs;
  }

  // Приватные методы

  static Future<List<Store>> _getMockStores(double lat, double lon, double radius) async {
    final Random random = Random();
    final List<Store> stores = [];
    
    final storeNetworks = [
      {'name': 'Пятёрочка', 'count': 8},
      {'name': 'Магнит', 'count': 6},
      {'name': 'Ашан', 'count': 2},
      {'name': 'Лента', 'count': 3},
      {'name': 'Перекрёсток', 'count': 4},
    ];
    
    int storeId = 1;
    
    for (final network in storeNetworks) {
      final networkName = network['name'] as String;
      final count = network['count'] as int;
      
      for (int i = 0; i < count; i++) {
        // Генерируем случайные координаты в радиусе
        final angle = random.nextDouble() * 2 * pi;
        final distance = random.nextDouble() * radius;
        
        final deltaLat = distance * cos(angle) / 111.0; // Примерно 111 км на градус
        final deltaLon = distance * sin(angle) / (111.0 * cos(lat * pi / 180));
        
        final storeLat = lat + deltaLat;
        final storeLon = lon + deltaLon;
        
        stores.add(Store(
          id: storeId++,
          name: '$networkName №${i + 1}',
          network: networkName,
          address: _generateAddress(),
          latitude: storeLat,
          longitude: storeLon,
          distance: LocationService.calculateDistance(lat, lon, storeLat, storeLon),
          phone: '+7 (${900 + random.nextInt(100)}) ${random.nextInt(900) + 100}-${random.nextInt(90) + 10}-${random.nextInt(90) + 10}',
          workingHours: {
            'open': '08:00',
            'close': '22:00',
          },
          rating: 3.5 + random.nextDouble() * 1.5,
          isOpen: random.nextBool() || random.nextBool(), // 75% вероятность что открыт
        ));
      }
    }
    
    // Сортируем по расстоянию
    stores.sort((a, b) => (a.distance ?? 0).compareTo(b.distance ?? 0));
    
    return stores;
  }

  static String _generateAddress() {
    final Random random = Random();
    final streets = [
      'ул. Ленина', 'пр. Мира', 'ул. Советская', 'ул. Центральная',
      'ул. Молодежная', 'ул. Школьная', 'ул. Садовая', 'ул. Новая',
      'пр. Победы', 'ул. Строителей', 'ул. Рабочая', 'ул. Парковая'
    ];
    
    final street = streets[random.nextInt(streets.length)];
    final houseNumber = random.nextInt(200) + 1;
    
    return '$street, $houseNumber';
  }

  static Future<List<StoreProduct>> _generateMockStoreProducts(int storeId) async {
    final Random random = Random();
    final List<StoreProduct> products = [];
    
    // Базовые продукты с ценами
    final baseProducts = [
      {'product': Product(id: 1, name: 'Куриная грудка', caloriesPer100g: 165, protein: 31, fats: 3.6, carbs: 0, category: 'Мясо'), 'basePrice': 350.0, 'unit': 'кг'},
      {'product': Product(id: 2, name: 'Рис белый', caloriesPer100g: 130, protein: 2.7, fats: 0.3, carbs: 28, category: 'Крупы'), 'basePrice': 80.0, 'unit': 'кг'},
      {'product': Product(id: 3, name: 'Брокколи', caloriesPer100g: 34, protein: 2.8, fats: 0.4, carbs: 7, category: 'Овощи'), 'basePrice': 200.0, 'unit': 'кг'},
      {'product': Product(id: 4, name: 'Овсянка', caloriesPer100g: 389, protein: 16.9, fats: 6.9, carbs: 66.3, category: 'Крупы'), 'basePrice': 60.0, 'unit': 'кг'},
      {'product': Product(id: 5, name: 'Банан', caloriesPer100g: 89, protein: 1.1, fats: 0.3, carbs: 23, category: 'Фрукты'), 'basePrice': 90.0, 'unit': 'кг'},
      {'product': Product(id: 6, name: 'Творог 5%', caloriesPer100g: 121, protein: 16.7, fats: 5, carbs: 1.8, category: 'Молочные продукты'), 'basePrice': 120.0, 'unit': 'кг'},
      {'product': Product(id: 7, name: 'Яблоко', caloriesPer100g: 52, protein: 0.3, fats: 0.2, carbs: 14, category: 'Фрукты'), 'basePrice': 80.0, 'unit': 'кг'},
      {'product': Product(id: 8, name: 'Гречка', caloriesPer100g: 343, protein: 13.3, fats: 3.4, carbs: 62.1, category: 'Крупы'), 'basePrice': 70.0, 'unit': 'кг'},
      {'product': Product(id: 9, name: 'Лосось', caloriesPer100g: 208, protein: 20, fats: 13, carbs: 0, category: 'Рыба'), 'basePrice': 800.0, 'unit': 'кг'},
      {'product': Product(id: 10, name: 'Авокадо', caloriesPer100g: 160, protein: 2, fats: 15, carbs: 9, category: 'Фрукты'), 'basePrice': 300.0, 'unit': 'кг'},
      {'product': Product(id: 11, name: 'Яйцо куриное', caloriesPer100g: 157, protein: 12.7, fats: 11.5, carbs: 0.7, category: 'Яйца'), 'basePrice': 8.0, 'unit': 'шт'},
      {'product': Product(id: 12, name: 'Молоко 2.5%', caloriesPer100g: 52, protein: 2.8, fats: 2.5, carbs: 4.7, category: 'Молочные продукты'), 'basePrice': 60.0, 'unit': 'л'},
      {'product': Product(id: 13, name: 'Хлеб черный', caloriesPer100g: 214, protein: 4.7, fats: 0.7, carbs: 40.7, category: 'Хлебобулочные'), 'basePrice': 35.0, 'unit': 'шт'},
      {'product': Product(id: 14, name: 'Картофель', caloriesPer100g: 77, protein: 2, fats: 0.4, carbs: 16.3, category: 'Овощи'), 'basePrice': 40.0, 'unit': 'кг'},
      {'product': Product(id: 15, name: 'Морковь', caloriesPer100g: 35, protein: 1.3, fats: 0.1, carbs: 6.9, category: 'Овощи'), 'basePrice': 35.0, 'unit': 'кг'},
    ];
    
    for (final item in baseProducts) {
      final product = item['product'] as Product;
      final basePrice = item['basePrice'] as double;
      final unit = item['unit'] as String;
      
      // Добавляем вариацию цены в зависимости от магазина
      final priceVariation = 1 + (random.nextDouble() - 0.5) * 0.3; // ±15%
      final price = basePrice * priceVariation;
      
      // Случайная скидка
      final discount = random.nextBool() ? random.nextDouble() * 20 : null; // До 20% скидки
      
      products.add(StoreProduct(
        productId: product.id,
        product: product,
        price: price,
        unit: unit,
        inStock: random.nextDouble() > 0.1, // 90% вероятность что в наличии
        quantity: random.nextInt(100) + 10,
        discount: discount,
        lastUpdated: DateTime.now().subtract(Duration(hours: random.nextInt(24))),
      ));
    }
    
    return products;
  }

  static Future<void> _cacheStores(List<Store> stores) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storesJson = json.encode(stores.map((store) => store.toJson()).toList());
      await prefs.setString(_storesKey, storesJson);
    } catch (e) {
      print('Error caching stores: $e');
    }
  }

  static Future<void> _cacheStoreProducts(int storeId, List<StoreProduct> products) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final productsJson = json.encode(products.map((product) => product.toJson()).toList());
      await prefs.setString('${_storeProductsKey}_$storeId', productsJson);
    } catch (e) {
      print('Error caching store products: $e');
    }
  }
}

// Вспомогательные классы
class StoreProductOffer {
  final Store store;
  final StoreProduct storeProduct;

  StoreProductOffer({
    required this.store,
    required this.storeProduct,
  });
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

  double get completionRate => foundItems / totalItems;
  bool get isComplete => foundItems == totalItems;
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
}