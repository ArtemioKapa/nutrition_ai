import '../models/meal_plan.dart';
import 'store_repository.dart';

class GoogleMapsRepository implements MapRepository {
  final String _apiKey;
  
  GoogleMapsRepository({required String apiKey}) : _apiKey = apiKey;

  @override
  Future<List<Store>> searchNearbyStores({
    required double latitude,
    required double longitude,
    required String query,
    double radiusKm = 5.0,
  }) async {
    // TODO: Реализовать через Google Places API
    throw UnimplementedError('Google Maps integration not implemented yet');
  }

  @override
  Future<String> getStoreDetails(String placeId) async {
    // TODO: Реализовать через Google Places Details API
    throw UnimplementedError('Google Places Details integration not implemented yet');
  }

  @override
  Future<List<String>> getStorePhotos(String placeId) async {
    // TODO: Реализовать через Google Places Photos API
    throw UnimplementedError('Google Places Photos integration not implemented yet');
  }

  @override
  Future<Map<String, dynamic>> getDirections({
    required double fromLat,
    required double fromLon,
    required double toLat,
    required double toLon,
  }) async {
    // TODO: Реализовать через Google Directions API
    throw UnimplementedError('Google Directions integration not implemented yet');
  }
}