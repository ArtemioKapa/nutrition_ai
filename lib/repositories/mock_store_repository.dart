import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal_plan.dart';
import '../models/product.dart';
import '../services/location_service.dart';
import 'store_repository.dart';

class MockStoreRepository implements StoreRepository {
  static const String _storesKey = 'mock_nearby_stores';
  static const String _storeProductsKey = 'mock_store_products';

  @override
  Future<List<Store>> getNearbyStores({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  }) async {
    try {
      final stores = await _generateMockStores(latitude, longitude, radiusKm);
      await _cacheStores(stores);
      return stores;
    } catch (e) {
      print('Error getting nearby stores: $e');
      return [];
    }
  }

  @override
  Future<List<StoreProduct>> getStoreProducts(int storeId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final productsJson = prefs.getString('${_storeProductsKey}_$storeId');
      
      if (productsJson != null) {
        final List<dynamic> productsList = json.decode(productsJson);
        return productsList.map((item) => StoreProduct.fromJson(item)).toList();
      }

      final products = await _generateMockStoreProducts(storeId);
      await _cacheStoreProducts(storeId, products);
      return products;
    } catch (e) {
      print('Error getting store products: $e');
      return [];
    }
  }

  @override
  Future<Map<Store, List<StoreProduct>>> searchProductsInStores(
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

  @override
  Future<List<StoreProductOffer>> getBestOffers(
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
    
    offers.sort((a, b) => a.storeProduct.finalPrice.compareTo(b.storeProduct.finalPrice));
    return offers;
  }

  // Приватные методы для генерации моковых данных
  Future<List<Store>> _generateMockStores(double lat, double lon, double radius) async {
    final Random random = Random();
    final List<Store> stores = [];
    
    // Реальные сети магазинов в России
    final storeNetworks = [
      {
        'name': 'Пятёрочка', 
        'count': 8,
        'apiId': 'pyaterochka', // Для будущей интеграции
        'color': 0xFFE53E3E,
      },
      {
        'name': 'Магнит', 
        'count': 6,
        'apiId': 'magnit',
        'color': 0xFF3182CE,
      },
      {
        'name': 'Ашан', 
        'count': 2,
        'apiId': 'auchan',
        'color': 0xFF38A169,
      },
      {
        'name': 'Лента', 
        'count': 3,
        'apiId': 'lenta',
        'color': 0xFFD69E2E,
      },
      {
        'name': 'Перекрёсток', 
        'count': 4,
        'apiId': 'perekrestok',
        'color': 0xFF805AD5,
      },
    ];
    
    int storeId = 1;
    
    for (final network in storeNetworks) {
      final networkName = network['name'] as String;
      final count = network['count'] as int;
      final apiId = network['apiId'] as String;
      
      for (int i = 0; i < count; i++) {
        final angle = random.nextDouble() * 2 * pi;
        final distance = random.nextDouble() * radius;
        
        final deltaLat = distance * cos(angle) / 111.0;
        final deltaLon = distance * sin(angle) / (111.0 * cos(lat * pi / 180));
        
        final storeLat = lat + deltaLat;
        final storeLon = lon + deltaLon;
        
        stores.add(Store(
          id: storeId++,
          name: '$networkName №${i + 1}',
          network: networkName,
          address: _generateRealisticAddress(),
          latitude: storeLat,
          longitude: storeLon,
          distance: LocationService.calculateDistance(lat, lon, storeLat, storeLon),
          phone: _generatePhone(),
          workingHours: _generateWorkingHours(),
          rating: 3.5 + random.nextDouble() * 1.5,
          isOpen: _isStoreOpen(),
        ));
      }
    }
    
    stores.sort((a, b) => (a.distance ?? 0).compareTo(b.distance ?? 0));
    return stores;
  }

  Future<List<StoreProduct>> _generateMockStoreProducts(int storeId) async {
    final Random random = Random();
    final List<StoreProduct> products = [];
    
    // Реалистичные продукты с актуальными ценами (2024)
    final baseProducts = [
      // Мясо и птица
      {'product': Product(id: 1, name: 'Куриная грудка охлажденная', caloriesPer100g: 165, protein: 31, fats: 3.6, carbs: 0, category: 'Мясо'), 'basePrice': 420.0, 'unit': 'кг'},
      {'product': Product(id: 2, name: 'Говядина тушеная', caloriesPer100g: 180, protein: 25, fats: 8, carbs: 0, category: 'Мясо'), 'basePrice': 680.0, 'unit': 'кг'},
      {'product': Product(id: 3, name: 'Свинина вырезка', caloriesPer100g: 142, protein: 19, fats: 7, carbs: 0, category: 'Мясо'), 'basePrice': 520.0, 'unit': 'кг'},
      
      // Крупы и злаки
      {'product': Product(id: 4, name: 'Рис круглозерный', caloriesPer100g: 130, protein: 2.7, fats: 0.3, carbs: 28, category: 'Крупы'), 'basePrice': 95.0, 'unit': 'кг'},
      {'product': Product(id: 5, name: 'Гречка ядрица', caloriesPer100g: 343, protein: 13.3, fats: 3.4, carbs: 62.1, category: 'Крупы'), 'basePrice': 120.0, 'unit': 'кг'},
      {'product': Product(id: 6, name: 'Овсянка Геркулес', caloriesPer100g: 389, protein: 16.9, fats: 6.9, carbs: 66.3, category: 'Крупы'), 'basePrice': 85.0, 'unit': 'кг'},
      
      // Овощи
      {'product': Product(id: 7, name: 'Брокколи замороженная', caloriesPer100g: 34, protein: 2.8, fats: 0.4, carbs: 7, category: 'Овощи'), 'basePrice': 180.0, 'unit': 'кг'},
      {'product': Product(id: 8, name: 'Картофель молодой', caloriesPer100g: 77, protein: 2, fats: 0.4, carbs: 16.3, category: 'Овощи'), 'basePrice': 45.0, 'unit': 'кг'},
      {'product': Product(id: 9, name: 'Морковь мытая', caloriesPer100g: 35, protein: 1.3, fats: 0.1, carbs: 6.9, category: 'Овощи'), 'basePrice': 38.0, 'unit': 'кг'},
      {'product': Product(id: 10, name: 'Лук репчатый', caloriesPer100g: 40, protein: 1.1, fats: 0.1, carbs: 9.3, category: 'Овощи'), 'basePrice': 32.0, 'unit': 'кг'},
      
      // Фрукты
      {'product': Product(id: 11, name: 'Банан', caloriesPer100g: 89, protein: 1.1, fats: 0.3, carbs: 23, category: 'Фрукты'), 'basePrice': 110.0, 'unit': 'кг'},
      {'product': Product(id: 12, name: 'Яблоко Гала', caloriesPer100g: 52, protein: 0.3, fats: 0.2, carbs: 14, category: 'Фрукты'), 'basePrice': 95.0, 'unit': 'кг'},
      {'product': Product(id: 13, name: 'Авокадо', caloriesPer100g: 160, protein: 2, fats: 15, carbs: 9, category: 'Фрукты'), 'basePrice': 350.0, 'unit': 'кг'},
      
      // Молочные продукты
      {'product': Product(id: 14, name: 'Творог 5%', caloriesPer100g: 121, protein: 16.7, fats: 5, carbs: 1.8, category: 'Молочные продукты'), 'basePrice': 140.0, 'unit': 'кг'},
      {'product': Product(id: 15, name: 'Молоко 3.2%', caloriesPer100g: 58, protein: 2.9, fats: 3.2, carbs: 4.7, category: 'Молочные продукты'), 'basePrice': 75.0, 'unit': 'л'},
      {'product': Product(id: 16, name: 'Кефир 2.5%', caloriesPer100g: 51, protein: 3, fats: 2.5, carbs: 4, category: 'Молочные продукты'), 'basePrice': 68.0, 'unit': 'л'},
      
      // Яйца
      {'product': Product(id: 17, name: 'Яйцо куриное С1', caloriesPer100g: 157, protein: 12.7, fats: 11.5, carbs: 0.7, category: 'Яйца'), 'basePrice': 12.0, 'unit': 'шт'},
      
      // Рыба
      {'product': Product(id: 18, name: 'Лосось атлантический', caloriesPer100g: 208, protein: 20, fats: 13, carbs: 0, category: 'Рыба'), 'basePrice': 950.0, 'unit': 'кг'},
      {'product': Product(id: 19, name: 'Треска филе', caloriesPer100g: 78, protein: 17.7, fats: 0.7, carbs: 0, category: 'Рыба'), 'basePrice': 420.0, 'unit': 'кг'},
      
      // Хлеб
      {'product': Product(id: 20, name: 'Хлеб ржаной', caloriesPer100g: 214, protein: 4.7, fats: 0.7, carbs: 40.7, category: 'Хлебобулочные'), 'basePrice': 45.0, 'unit': 'шт'},
    ];
    
    for (final item in baseProducts) {
      final product = item['product'] as Product;
      final basePrice = item['basePrice'] as double;
      final unit = item['unit'] as String;
      
      // Вариация цены в зависимости от сети магазина
      final priceVariation = _getPriceVariationForStore(storeId);
      final price = basePrice * priceVariation;
      
      // Реалистичные скидки
      final discount = _generateDiscount(product.category ?? '');
      
      products.add(StoreProduct(
        productId: product.id,
        product: product,
        price: price,
        unit: unit,
        inStock: random.nextDouble() > 0.05, // 95% вероятность наличия
        quantity: _generateQuantity(product.category ?? ''),
        discount: discount,
        lastUpdated: DateTime.now().subtract(Duration(
          hours: random.nextInt(12),
          minutes: random.nextInt(60),
        )),
      ));
    }
    
    return products;
  }

  String _generateRealisticAddress() {
    final Random random = Random();
    final streets = [
      'ул. Ленина', 'пр. Мира', 'ул. Советская', 'ул. Центральная',
      'ул. Молодежная', 'ул. Школьная', 'ул. Садовая', 'ул. Новая',
      'пр. Победы', 'ул. Строителей', 'ул. Рабочая', 'ул. Парковая',
      'ул. Гагарина', 'пр. Ленинский', 'ул. Комсомольская', 'ул. Пушкина'
    ];
    
    final street = streets[random.nextInt(streets.length)];
    final houseNumber = random.nextInt(200) + 1;
    final building = random.nextBool() ? ', стр. ${random.nextInt(5) + 1}' : '';
    
    return '$street, $houseNumber$building';
  }

  String _generatePhone() {
    final Random random = Random();
    return '+7 (${900 + random.nextInt(100)}) ${random.nextInt(900) + 100}-${random.nextInt(90) + 10}-${random.nextInt(90) + 10}';
  }

  Map<String, dynamic> _generateWorkingHours() {
    final Random random = Random();
    final schedules = [
      {'open': '08:00', 'close': '22:00'},
      {'open': '09:00', 'close': '21:00'},
      {'open': '07:00', 'close': '23:00'},
      {'open': '00:00', 'close': '23:59'}, // Круглосуточно
    ];
    
    return schedules[random.nextInt(schedules.length)];
  }

  bool _isStoreOpen() {
    final now = DateTime.now();
    final hour = now.hour;
    // Большинство магазинов открыты с 8 до 22
    return hour >= 8 && hour < 22;
  }

  double _getPriceVariationForStore(int storeId) {
    final Random random = Random(storeId); // Фиксированный seed для консистентности
    
    // Разные сети имеют разные ценовые политики
    final storeType = storeId % 5;
    switch (storeType) {
      case 0: // Пятёрочка - средние цены
        return 0.95 + random.nextDouble() * 0.1;
      case 1: // Магнит - чуть дешевле
        return 0.90 + random.nextDouble() * 0.15;
      case 2: // Ашан - дешевле на крупные покупки
        return 0.85 + random.nextDouble() * 0.2;
      case 3: // Лента - средние цены
        return 0.92 + random.nextDouble() * 0.16;
      case 4: // Перекрёсток - чуть дороже
        return 1.0 + random.nextDouble() * 0.15;
      default:
        return 0.95 + random.nextDouble() * 0.1;
    }
  }

  double? _generateDiscount(String category) {
    final Random random = Random();
    
    // Разные категории имеют разную вероятность скидок
    final discountChance = switch (category) {
      'Фрукты' => 0.3,
      'Овощи' => 0.25,
      'Молочные продукты' => 0.2,
      'Хлебобулочные' => 0.4,
      'Мясо' => 0.15,
      'Рыба' => 0.2,
      _ => 0.1,
    };
    
    if (random.nextDouble() < discountChance) {
      return 5 + random.nextDouble() * 25; // Скидка от 5% до 30%
    }
    
    return null;
  }

  int _generateQuantity(String category) {
    final Random random = Random();
    
    return switch (category) {
      'Мясо' => 5 + random.nextInt(15),
      'Рыба' => 3 + random.nextInt(10),
      'Молочные продукты' => 10 + random.nextInt(20),
      'Фрукты' => 20 + random.nextInt(50),
      'Овощи' => 15 + random.nextInt(35),
      _ => 10 + random.nextInt(30),
    };
  }

  Future<void> _cacheStores(List<Store> stores) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storesJson = json.encode(stores.map((store) => store.toJson()).toList());
      await prefs.setString(_storesKey, storesJson);
      await prefs.setString('${_storesKey}_timestamp', DateTime.now().toIso8601String());
    } catch (e) {
      print('Error caching stores: $e');
    }
  }

  Future<void> _cacheStoreProducts(int storeId, List<StoreProduct> products) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final productsJson = json.encode(products.map((product) => product.toJson()).toList());
      await prefs.setString('${_storeProductsKey}_$storeId', productsJson);
      await prefs.setString('${_storeProductsKey}_${storeId}_timestamp', DateTime.now().toIso8601String());
    } catch (e) {
      print('Error caching store products: $e');
    }
  }
}