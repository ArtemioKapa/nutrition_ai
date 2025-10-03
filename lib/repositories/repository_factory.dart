import '../config/app_config.dart';
import 'store_repository.dart';
import 'mock_store_repository.dart';
import 'yandex_search_repository.dart'; // Добавляем импорт
import 'yandex_maps_repository.dart';
import 'yandex_gpt_repository.dart';

class RepositoryFactory {
  static StoreRepository createStoreRepository() {
    if (AppConfig.USE_REAL_STORES) {
      return YandexSearchRepository(); // Используем реальный поиск
    } else {
      return MockStoreRepository();
    }
  }
  
  static MapRepository createMapRepository() {
    if (AppConfig.USE_REAL_MAPS) {
      return YandexMapsRepository(apiKey: AppConfig.YANDEX_MAPS_API_KEY);
    } else {
      throw UnimplementedError('Mock map repository not implemented yet');
    }
  }
  
  static AIRepository createAIRepository() {
    if (AppConfig.USE_REAL_AI) {
      return YandexGPTRepository(
        apiKey: AppConfig.YANDEX_GPT_API_KEY,
        folderId: AppConfig.YANDEX_GPT_FOLDER_ID,
      );
    } else {
      throw UnimplementedError('Mock AI repository not implemented yet');
    }
  }
}