import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import '../models/meal_plan.dart';
import '../config/app_config.dart';
import 'store_repository.dart';
import '../models/product.dart';

class YandexSearchRepository implements StoreRepository {
  final Dio _dio = Dio();

  @override
  Future<List<Store>> getNearbyStores({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  }) async {
    try {
      // Поиск продуктовых магазинов через Yandex Search API
      final response = await _dio.get(
        'https://search-maps.yandex.ru/v1/',
        queryParameters: {
          'apikey': AppConfig.YANDEX_SEARCH_API_KEY,
          'text': 'продукты магазин супермаркет',
          'll': '$longitude,$latitude',
          'spn': '${radiusKm / 111.0},${radiusKm / 111.0}',
          'lang': 'ru_RU',
          'type': 'biz',
          'results': AppConfig.MAX_STORES_TO_SHOW,
        },
      );

      if (response.statusCode == 200) {
        return _parseYandexSearchResults(response.data, latitude, longitude);
      } else {
        print('Yandex Search API error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error searching stores: $e');
      // Если API недоступен, возвращаем моковые данные
      return _generateFallbackStores(latitude, longitude, radiusKm);
    }
  }

  @override
  Future<List<StoreProduct>> getStoreProducts(int storeId) async {
    // Пока используем моковые данные для продуктов
    // В будущем можно интегрировать с API конкретных сетей магазинов
    return _generateMockStoreProducts(storeId);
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

  List<Store> _parseYandexSearchResults(
    Map<String, dynamic> data,
    double userLat,
    double userLon,
  ) {
    final List<Store> stores = [];
    
    if (data['features'] == null) return stores;
    
    for (final feature in data['features']) {
      try {
        final geometry = feature['geometry'];
        final properties = feature['properties'];
        final companyData = properties['CompanyMetaData'] ?? {};
        
        if (geometry['type'] == 'Point') {
          final coordinates = geometry['coordinates'];
          final lon = coordinates[0].toDouble();
          final lat = coordinates[1].toDouble();
          
          final distance = _calculateDistance(userLat, userLon, lat, lon);
          
          final name = properties['name'] ?? '';
          final network = _detectStoreNetwork(name);
          
          // Извлекаем ID из данных Yandex
          final yandexId = companyData['id'] ?? '';
          final storeId = yandexId.isNotEmpty ? yandexId.hashCode.abs() : stores.length + 1000;
          
          stores.add(Store(
            id: storeId,
            name: name,
            network: network,
            address: properties['description'] ?? '',
            latitude: lat,
            longitude: lon,
            distance: distance,
            phone: _extractPhone(companyData),
            workingHours: _parseWorkingHours(companyData['Hours']?['text']),
            rating: _extractRating(companyData),
            isOpen: _isCurrentlyOpen(companyData['Hours']?['text']),
          ));
        }
      } catch (e) {
        print('Error parsing store data: $e');
        continue;
      }
    }
    
    stores.sort((a, b) => (a.distance ?? double.infinity)
        .compareTo(b.distance ?? double.infinity));
    
    return stores;
  }

  // Fallback данные если API недоступен
  List<Store> _generateFallbackStores(double lat, double lon, double radius) {
    print('Using fallback store data - API not available');
    
    final Random random = Random();
    final List<Store> stores = [];
    
    final fallbackStores = [
      {'name': 'Пятёрочка на Ленина', 'network': 'Пятёрочка', 'address': 'ул. Ленина, 15'},
      {'name': 'Магнит у дома', 'network': 'Магнит', 'address': 'пр. Мира, 42'},
      {'name': 'Ашан Сити', 'network': 'Ашан', 'address': 'ул. Центральная, 8'},
      {'name': 'Лента Экспресс', 'network': 'Лента', 'address': 'ул. Советская, 23'},
      {'name': 'Перекрёсток', 'network': 'Перекрёсток', 'address': 'пр. Победы, 67'},
    ];
    
    for (int i = 0; i < fallbackStores.length; i++) {
      final storeData = fallbackStores[i];
      
      // Генерируем случайные координаты в радиусе
      final angle = random.nextDouble() * 2 * pi;
      final distance = random.nextDouble() * radius;
      
      final deltaLat = distance * cos(angle) / 111.0;
      final deltaLon = distance * sin(angle) / (111.0 * cos(lat * pi / 180));
      
      final storeLat = lat + deltaLat;
      final storeLon = lon + deltaLon;
      
      stores.add(Store(
        id: 2000 + i,
        name: storeData['name']!,
        network: storeData['network'],
        address: storeData['address']!,
        latitude: storeLat,
        longitude: storeLon,
        distance: _calculateDistance(lat, lon, storeLat, storeLon),
        phone: '+7 (${900 + random.nextInt(100)}) ${random.nextInt(900) + 100}-${random.nextInt(90) + 10}-${random.nextInt(90) + 10}',
        workingHours: {'open': '08:00', 'close': '22:00'},
        rating: 3.5 + random.nextDouble() * 1.5,
        isOpen: true,
      ));
    }
    
    return stores;
  }

  // Вспомогательные методы
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371;
    
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }

  String? _detectStoreNetwork(String storeName) {
    final name = storeName.toLowerCase();
    
    if (name.contains('пятёрочка') || name.contains('5ка')) {
      return 'Пятёрочка';
    } else if (name.contains('магнит')) {
      return 'Магнит';
    } else if (name.contains('ашан')) {
      return 'Ашан';
    } else if (name.contains('лента')) {
      return 'Лента';
    } else if (name.contains('перекрёсток')) {
      return 'Перекрёсток';
    } else if (name.contains('дикси')) {
      return 'Дикси';
    } else if (name.contains('вкусвилл')) {
      return 'ВкусВилл';
    } else if (name.contains('метро')) {
      return 'Метро';
    }
    
    return null;
  }

  String? _extractPhone(Map<String, dynamic> companyData) {
    final phones = companyData['Phones'];
    if (phones != null && phones.isNotEmpty) {
      return phones[0]['formatted'];
    }
    return null;
  }

  Map<String, dynamic>? _parseWorkingHours(String? hoursText) {
    if (hoursText == null) return null;
    
    final RegExp timeRegex = RegExp(r'(\d{1,2}):(\d{2})-(\d{1,2}):(\d{2})');
    final match = timeRegex.firstMatch(hoursText);
    
    if (match != null) {
      return {
        'open': '${match.group(1)!.padLeft(2, '0')}:${match.group(2)}',
        'close': '${match.group(3)!.padLeft(2, '0')}:${match.group(4)}',
        'text': hoursText,
      };
    }
    
    return {'text': hoursText};
  }

  double? _extractRating(Map<String, dynamic> companyData) {
    // Yandex не всегда предоставляет рейтинги, генерируем случайный
    final random = Random();
    return 3.5 + random.nextDouble() * 1.5;
  }

  bool _isCurrentlyOpen(String? hoursText) {
    if (hoursText == null) return true;
    
    if (hoursText.toLowerCase().contains('круглосуточно') || 
        hoursText.toLowerCase().contains('24')) {
      return true;
    }
    
    final now = DateTime.now();
    final currentHour = now.hour;
    
    return currentHour >= 8 && currentHour < 22;
  }

  // Моковые продукты (пока API продуктов недоступен)
  Future<List<StoreProduct>> _generateMockStoreProducts(int storeId) async {
    // Используем тот же код что и в MockStoreRepository
    // но с меньшим количеством продуктов для реальных магазинов
    
    final Random random = Random(storeId);
    final List<StoreProduct> products = [];
    
    final baseProducts = [
      {'name': 'Хлеб белый', 'price': 35.0, 'category': 'Хлебобулочные'},
      {'name': 'Молоко 3.2%', 'price': 75.0, 'category': 'Молочные продукты'},
      {'name': 'Яйца С1', 'price': 90.0, 'category': 'Яйца'},
      {'name': 'Куриная грудка', 'price': 420.0, 'category': 'Мясо'},
      {'name': 'Рис', 'price': 95.0, 'category': 'Крупы'},
      {'name': 'Гречка', 'price': 120.0, 'category': 'Крупы'},
      {'name': 'Бананы', 'price': 110.0, 'category': 'Фрукты'},
      {'name': 'Яблоки', 'price': 95.0, 'category': 'Фрукты'},
      {'name': 'Картофель', 'price': 45.0, 'category': 'Овощи'},
      {'name': 'Морковь', 'price': 38.0, 'category': 'Овощи'},
    ];
    
    for (int i = 0; i < baseProducts.length; i++) {
      final productData = baseProducts[i];
      final basePrice = productData['price'] as double;
      
      // Вариация цены в зависимости от магазина
      final priceVariation = 0.9 + random.nextDouble() * 0.2; // ±10%
      final price = basePrice * priceVariation;
      
      products.add(StoreProduct(
        productId: i + 1,
        product: Product(
          id: i + 1,
          name: productData['name'] as String,
          caloriesPer100g: 100 + random.nextInt(300).toDouble(),
          protein: 5 + random.nextInt(25).toDouble(),
          fats: 1 + random.nextInt(15).toDouble(),
          carbs: 10 + random.nextInt(50).toDouble(),
          category: productData['category'] as String,
        ),
        price: price,
        unit: 'кг',
        inStock: random.nextDouble() > 0.1, // 90% вероятность наличия
        quantity: 10 + random.nextInt(50),
        discount: random.nextDouble() < 0.2 ? 5 + random.nextDouble() * 15 : null,
        lastUpdated: DateTime.now(),
      ));
    }
    
    return products;
  }
}