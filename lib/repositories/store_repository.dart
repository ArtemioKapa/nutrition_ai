import '../models/meal_plan.dart';
import '../models/product.dart';

abstract class StoreRepository {
  Future<List<Store>> getNearbyStores({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  });
  
  Future<List<StoreProduct>> getStoreProducts(int storeId);
  
  Future<Map<Store, List<StoreProduct>>> searchProductsInStores(
    String query,
    List<Store> stores,
  );
  
  Future<List<StoreProductOffer>> getBestOffers(
    String productName,
    List<Store> stores,
  );
}

abstract class MapRepository {
  Future<List<Store>> searchNearbyStores({
    required double latitude,
    required double longitude,
    required String query,
    double radiusKm = 5.0,
  });
  
  Future<String> getStoreDetails(String placeId);
  Future<List<String>> getStorePhotos(String placeId);
  Future<Map<String, dynamic>> getDirections({
    required double fromLat,
    required double fromLon,
    required double toLat,
    required double toLon,
  });
}

abstract class AIRepository {
  Future<String> generateMealPlan({
    required Map<String, dynamic> userProfile,
    required List<Store> availableStores,
    required Map<String, dynamic> preferences,
    double? budget,
  });
  
  Future<String> optimizeMealPlanByBudget({
    required String currentPlan,
    required double budget,
    required List<Store> stores,
  });
  
  Future<List<String>> suggestAlternativeProducts({
    required String productName,
    required List<Store> availableStores,
    required Map<String, dynamic> userPreferences,
  });
}