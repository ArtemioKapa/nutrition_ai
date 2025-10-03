class AppConfig {
  // Флаги для включения/выключения реальных сервисов
  static const bool USE_REAL_MAPS = true;  // Карты работают
  static const bool USE_REAL_AI = false;   
  static const bool USE_REAL_STORES = false; // Пока отключаем, так как нет Search API
  
  // API ключи - ВСТАВЬТЕ СЮДА ВАШ КЛЮЧ MapKit
  static const String YANDEX_MAPS_API_KEY = '14a9f00b-cde6-4c80-8345-f3c25f8257c6';
  static const String YANDEX_SEARCH_API_KEY = 'НЕТ_КЛЮЧА'; // Пока не используется
  static const String YANDEX_GPT_API_KEY = 'НЕТ_КЛЮЧА';
  static const String YANDEX_GPT_FOLDER_ID = 'НЕТ_КЛЮЧА';
  
  // Настройки приложения
  static const double DEFAULT_SEARCH_RADIUS = 5.0; // км
  static const int CACHE_DURATION_HOURS = 2;
  static const int MAX_STORES_TO_SHOW = 50;
  static const double DEFAULT_BUDGET = 1000.0; // рублей в день
  
  // Настройки для разработки
  static const bool ENABLE_DEBUG_LOGS = true;
  static const bool SHOW_MOCK_DATA_WARNING = true; // Включаем предупреждение
  
  // Получение текущих репозиториев в зависимости от конфигурации
  static String get currentEnvironment {
    if (USE_REAL_MAPS && USE_REAL_AI && USE_REAL_STORES) {
      return 'PRODUCTION';
    } else if (!USE_REAL_MAPS && !USE_REAL_AI && !USE_REAL_STORES) {
      return 'DEVELOPMENT';
    } else {
      return 'MIXED';
    }
  }
  
  static List<String> get activeServices {
    final services = <String>[];
    if (USE_REAL_MAPS) services.add('Yandex Maps');
    if (USE_REAL_AI) services.add('YandexGPT');
    if (USE_REAL_STORES) services.add('Yandex Search');
    if (services.isEmpty || services.length < 3) services.add('Mock Data');
    return services;
  }
}