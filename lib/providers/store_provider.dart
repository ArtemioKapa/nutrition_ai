import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/meal_plan.dart';
import '../repositories/repository_factory.dart';
import '../repositories/store_repository.dart';
import '../services/location_service.dart';
import '../config/app_config.dart';

class StoreProvider with ChangeNotifier {
  late final StoreRepository _storeRepository;
  
  List<Store> _nearbyStores = [];
  Store? _selectedStore;
  List<StoreProduct> _selectedStoreProducts = [];
  Map<Store, List<StoreProduct>> _searchResults = {};
  Position? _currentLocation;
  bool _isLoading = false;
  bool _isLoadingProducts = false;
  bool _isSearching = false;
  String? _error;
  double _searchRadius = AppConfig.DEFAULT_SEARCH_RADIUS;

  StoreProvider() {
    _storeRepository = RepositoryFactory.createStoreRepository();
    
    if (AppConfig.SHOW_MOCK_DATA_WARNING && AppConfig.currentEnvironment == 'DEVELOPMENT') {
      _error = 'Используются тестовые данные. Активные сервисы: ${AppConfig.activeServices.join(', ')}';
    }
  }

  // Getters
  List<Store> get nearbyStores => _nearbyStores;
  Store? get selectedStore => _selectedStore;
  List<StoreProduct> get selectedStoreProducts => _selectedStoreProducts;
  Map<Store, List<StoreProduct>> get searchResults => _searchResults;
  Position? get currentLocation => _currentLocation;
  bool get isLoading => _isLoading;
  bool get isLoadingProducts => _isLoadingProducts;
  bool get isSearching => _isSearching;
  String? get error => _error;
  double get searchRadius => _searchRadius;
  
  // Информация о текущей конфигурации
  String get currentEnvironment => AppConfig.currentEnvironment;
  List<String> get activeServices => AppConfig.activeServices;

  Future<void> loadNearbyStores({bool forceRefresh = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_currentLocation == null || forceRefresh) {
        _currentLocation = await LocationService.getCurrentLocation();
      }

      if (_currentLocation == null) {
        _error = 'Не удалось получить местоположение';
        _isLoading = false;
        notifyListeners();
        return;
      }

      _nearbyStores = await _storeRepository.getNearbyStores(
        latitude: _currentLocation!.latitude,
        longitude: _currentLocation!.longitude,
        radiusKm: _searchRadius,
      );

      _nearbyStores.sort((a, b) => (a.distance ?? double.infinity)
          .compareTo(b.distance ?? double.infinity));

      if (AppConfig.ENABLE_DEBUG_LOGS) {
        print('Loaded ${_nearbyStores.length} stores in ${_searchRadius}km radius');
      }

    } catch (e) {
      _error = 'Ошибка загрузки магазинов: $e';
      if (AppConfig.ENABLE_DEBUG_LOGS) {
        print('Error loading stores: $e');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> selectStore(Store store) async {
    _selectedStore = store;
    _isLoadingProducts = true;
    notifyListeners();

    try {
      _selectedStoreProducts = await _storeRepository.getStoreProducts(store.id);
      
      if (AppConfig.ENABLE_DEBUG_LOGS) {
        print('Loaded ${_selectedStoreProducts.length} products for ${store.name}');
      }
    } catch (e) {
      _error = 'Ошибка загрузки продуктов: $e';
      if (AppConfig.ENABLE_DEBUG_LOGS) {
        print('Error loading store products: $e');
      }
      _selectedStoreProducts = [];
    }

    _isLoadingProducts = false;
    notifyListeners();
  }

  Future<void> searchProductsInStores(String query) async {
    if (query.trim().isEmpty) {
      _searchResults.clear();
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _storeRepository.searchProductsInStores(
        query,
        _nearbyStores,
      );
      
      if (AppConfig.ENABLE_DEBUG_LOGS) {
        print('Found products in ${_searchResults.length} stores for query: $query');
      }
    } catch (e) {
      _error = 'Ошибка поиска: $e';
      if (AppConfig.ENABLE_DEBUG_LOGS) {
        print('Error searching products: $e');
      }
      _searchResults.clear();
    }

    _isSearching = false;
    notifyListeners();
  }

  Future<List<StoreProductOffer>> getBestOffers(String productName) async {
    try {
      final offers = await _storeRepository.getBestOffers(productName, _nearbyStores);
      
      if (AppConfig.ENABLE_DEBUG_LOGS) {
        print('Found ${offers.length} offers for $productName');
      }
      
      return offers;
    } catch (e) {
      if (AppConfig.ENABLE_DEBUG_LOGS) {
        print('Error getting best offers: $e');
      }
      return [];
    }
  }

  // Расчет стоимости покупок с детальной информацией
  Future<Map<Store, ShoppingCost>> calculateShoppingCosts(
    List<ShoppingListItem> shoppingList,
  ) async {
    try {
      final costs = <Store, ShoppingCost>{};
      
      for (final store in _nearbyStores) {
        final storeProducts = await _storeRepository.getStoreProducts(store.id);
        double totalCost = 0;
        int foundItems = 0;
        final List<StoreProductMatch> matches = [];
        
        for (final shoppingItem in shoppingList) {
          try {
            final matchingProduct = storeProducts.firstWhere(
              (sp) => sp.product.id == shoppingItem.product.id,
            );
            
            // Рассчитываем стоимость с учетом единиц измерения
            final itemCost = _calculateItemCost(matchingProduct, shoppingItem.amount);
            totalCost += itemCost;
            foundItems++;
            
            matches.add(StoreProductMatch(
              shoppingItem: shoppingItem,
              storeProduct: matchingProduct,
              cost: itemCost,
            ));
          } catch (e) {
            // Продукт не найден в этом магазине
            if (AppConfig.ENABLE_DEBUG_LOGS) {
              print('Product ${shoppingItem.product.name} not found in ${store.name}');
            }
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
      
      if (AppConfig.ENABLE_DEBUG_LOGS) {
        print('Calculated costs for ${costs.length} stores');
      }
      
      return costs;
    } catch (e) {
      if (AppConfig.ENABLE_DEBUG_LOGS) {
        print('Error calculating shopping costs: $e');
      }
      return {};
    }
  }

  double _calculateItemCost(StoreProduct storeProduct, double neededAmount) {
    // Приводим к одинаковым единицам измерения
    double pricePerGram;
    
    switch (storeProduct.unit.toLowerCase()) {
      case 'кг':
        pricePerGram = storeProduct.finalPrice / 1000;
        break;
      case 'г':
        pricePerGram = storeProduct.finalPrice;
        break;
      case 'л':
        pricePerGram = storeProduct.finalPrice / 1000; // Приблизительно
        break;
      case 'шт':
        // Для штучных товаров используем средний вес
        final avgWeight = _getAverageWeight(storeProduct.product.category ?? '');
        pricePerGram = storeProduct.finalPrice / avgWeight;
        break;
      default:
        pricePerGram = storeProduct.finalPrice / 100; // По умолчанию
    }
    
    return pricePerGram * neededAmount;
  }

  double _getAverageWeight(String category) {
    switch (category.toLowerCase()) {
      case 'яйца': return 60; // грамм за штуку
      case 'хлебобулочные': return 400; // грамм за буханку
      default: return 100; // грамм по умолчанию
    }
  }

  void setSearchRadius(double radius) {
    _searchRadius = radius;
    notifyListeners();
  }

  void clearSearch() {
    _searchResults.clear();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  List<Store> getStoresByNetwork(String network) {
    return _nearbyStores
        .where((store) => store.network?.toLowerCase() == network.toLowerCase())
        .toList();
  }

  List<Store> getOpenStores() {
    return _nearbyStores.where((store) => store.isOpen).toList();
  }

  List<Store> getStoresInRadius(double radiusKm) {
    return _nearbyStores
        .where((store) => (store.distance ?? double.infinity) <= radiusKm)
        .toList();
  }

  Future<void> updateLocation() async {
    try {
      _currentLocation = await LocationService.getCurrentLocation();
      if (_currentLocation != null) {
        await loadNearbyStores(forceRefresh: true);
      }
    } catch (e) {
      _error = 'Ошибка обновления местоположения: $e';
      notifyListeners();
    }
  }

  // Получение рекомендаций по оптимизации бюджета
  Future<List<BudgetOptimizationSuggestion>> getBudgetOptimizations(
    List<ShoppingListItem> shoppingList,
    double budget,
  ) async {
    final suggestions = <BudgetOptimizationSuggestion>[];
    final costs = await calculateShoppingCosts(shoppingList);
    
    // Находим самый дешевый магазин
    final cheapestStore = costs.entries
        .where((entry) => entry.value.isComplete)
        .fold<MapEntry<Store, ShoppingCost>?>(null, (prev, current) {
          if (prev == null || current.value.totalCost < prev.value.totalCost) {
            return current;
          }
          return prev;
        });

    if (cheapestStore != null && cheapestStore.value.totalCost <= budget) {
      final maxCost = costs.values.map((c) => c.totalCost).reduce((a, b) => a > b ? a : b);
      suggestions.add(BudgetOptimizationSuggestion(
        type: OptimizationType.storeChoice,
        title: 'Выберите ${cheapestStore.key.name}',
        description: 'Экономия до ${(maxCost - cheapestStore.value.totalCost).toStringAsFixed(0)} ₽',
        potentialSavings: maxCost - cheapestStore.value.totalCost,
        store: cheapestStore.key,
      ));
    }

    return suggestions;
  }
}