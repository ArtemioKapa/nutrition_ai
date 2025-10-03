import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import '../models/meal_plan.dart';
import 'store_repository.dart';

class YandexMapsRepository implements MapRepository {
  final String _apiKey;
  final Dio _dio = Dio();

  YandexMapsRepository({required String apiKey}) : _apiKey = apiKey;

  @override
  Future<List<Store>> searchNearbyStores({
    required double latitude,
    required double longitude,
    required String query,
    double radiusKm = 5.0,
  }) async {
    try {
      // Используем Yandex Geocoder API для поиска организаций
      final response = await _dio.get(
        'https://search-maps.yandex.ru/v1/',
        queryParameters: {
          'apikey': _apiKey,
          'text': '$query магазин продукты',
          'll': '$longitude,$latitude',
          'spn': '${radiusKm / 111.0},${radiusKm / 111.0}', // Примерное преобразование км в градусы
          'lang': 'ru_RU',
          'type': 'biz',
          'results': 50,
        },
      );

      if (response.statusCode == 200) {
        return _parseYandexSearchResults(response.data, latitude, longitude);
      } else {
        print('Yandex Maps API error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error searching stores via Yandex Maps: $e');
      return [];
    }
  }

  @override
  Future<String> getStoreDetails(String placeId) async {
    try {
      final response = await _dio.get(
        'https://search-maps.yandex.ru/v1/',
        queryParameters: {
          'apikey': _apiKey,
          'oid': placeId,
          'lang': 'ru_RU',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['features'] != null && data['features'].isNotEmpty) {
          final feature = data['features'][0];
          final properties = feature['properties'];
          
          return json.encode({
            'name': properties['name'] ?? '',
            'description': properties['description'] ?? '',
            'phone': properties['CompanyMetaData']?['Phones']?.first?['formatted'] ?? '',
            'hours': properties['CompanyMetaData']?['Hours']?['text'] ?? '',
            'website': properties['CompanyMetaData']?['url'] ?? '',
          });
        }
      }
      
      return '{}';
    } catch (e) {
      print('Error getting store details: $e');
      return '{}';
    }
  }

  @override
  Future<List<String>> getStorePhotos(String placeId) async {
    // Yandex Maps API не предоставляет фотографии напрямую
    // Можно интегрировать с другими сервисами или использовать заглушки
    return [];
  }

  @override
  Future<Map<String, dynamic>> getDirections({
    required double fromLat,
    required double fromLon,
    required double toLat,
    required double toLon,
  }) async {
    try {
      // Используем Yandex Router API
      final response = await _dio.get(
        'https://api.routing.yandex.net/v2/route',
        queryParameters: {
          'apikey': _apiKey,
          'waypoints': '$fromLon,$fromLat|$toLon,$toLat',
          'mode': 'driving', // или walking для пешеходного маршрута
          'avoid_tolls': 'true',
          'lang': 'ru_RU',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final route = data['route'];
        
        return {
          'distance': route['distance']['value'], // в метрах
          'duration': route['duration']['value'], // в секундах
          'polyline': route['legs'][0]['steps']
              .map((step) => step['polyline']['points'])
              .join(''),
          'steps': route['legs'][0]['steps']
              .map((step) => {
                'instruction': step['instruction']['text'],
                'distance': step['distance']['value'],
                'duration': step['duration']['value'],
              })
              .toList(),
        };
      }
      
      return {};
    } catch (e) {
      print('Error getting directions: $e');
      return {};
    }
  }

  List<Store> _parseYandexSearchResults(
    Map<String, dynamic> data, 
    double userLat, 
    double userLon,
  ) {
    final List<Store> stores = [];
    
    if (data['features'] == null) return stores;
    
    int storeId = 1000; // Начинаем с большого числа для реальных магазинов
    
    for (final feature in data['features']) {
      try {
        final geometry = feature['geometry'];
        final properties = feature['properties'];
        final companyData = properties['CompanyMetaData'] ?? {};
        
        if (geometry['type'] == 'Point') {
          final coordinates = geometry['coordinates'];
          final lon = coordinates[0].toDouble();
          final lat = coordinates[1].toDouble();
          
          // Рассчитываем расстояние
          final distance = _calculateDistance(userLat, userLon, lat, lon);
          
          // Определяем сеть магазина по названию
          final name = properties['name'] ?? '';
          final network = _detectStoreNetwork(name);
          
          stores.add(Store(
            id: storeId++,
            name: name,
            network: network,
            address: properties['description'] ?? '',
            latitude: lat,
            longitude: lon,
            distance: distance,
            phone: companyData['Phones']?.first?['formatted'],
            workingHours: _parseWorkingHours(companyData['Hours']?['text']),
            rating: _generateRating(),
            isOpen: _isCurrentlyOpen(companyData['Hours']?['text']),
          ));
        }
      } catch (e) {
        print('Error parsing store data: $e');
        continue;
      }
    }
    
    // Сортируем по расстоянию
    stores.sort((a, b) => (a.distance ?? double.infinity)
        .compareTo(b.distance ?? double.infinity));
    
    return stores;
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // км
    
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

  Map<String, dynamic>? _parseWorkingHours(String? hoursText) {
    if (hoursText == null) return null;
    
    // Простой парсинг часов работы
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

  bool _isCurrentlyOpen(String? hoursText) {
    if (hoursText == null) return true;
    
    if (hoursText.toLowerCase().contains('круглосуточно') || 
        hoursText.toLowerCase().contains('24')) {
      return true;
    }
    
    final now = DateTime.now();
    final currentHour = now.hour;
    
    // Простая проверка - большинство магазинов работают с 8 до 22
    return currentHour >= 8 && currentHour < 22;
  }

  double _generateRating() {
    // Генерируем случайный рейтинг от 3.5 до 5.0
    final random = Random();
    return 3.5 + random.nextDouble() * 1.5;
  }
}