import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/store_provider.dart';
import '../../models/meal_plan.dart';
import '../../utils/constants.dart';
import 'store_details_screen.dart';
import 'stores_map_screen.dart';

class StoresListScreen extends StatefulWidget {
  @override
  _StoresListScreenState createState() => _StoresListScreenState();
}

class _StoresListScreenState extends State<StoresListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all';
  String _sortBy = 'distance';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StoreProvider>().loadNearbyStores();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Магазины рядом'),
        actions: [
          IconButton(
            icon: Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StoresMapScreen(),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: _handleSort,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'distance',
                child: Row(
                  children: [
                    Icon(Icons.location_on),
                    SizedBox(width: 8),
                    Text('По расстоянию'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'rating',
                child: Row(
                  children: [
                    Icon(Icons.star),
                    SizedBox(width: 8),
                    Text('По рейтингу'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'name',
                child: Row(
                  children: [
                    Icon(Icons.sort_by_alpha),
                    SizedBox(width: 8),
                    Text('По названию'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<StoreProvider>(
        builder: (context, storeProvider, _) {
          if (storeProvider.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Загружаем магазины...'),
                ],
              ),
            );
          }

          if (storeProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    storeProvider.error!,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      storeProvider.clearError();
                      storeProvider.loadNearbyStores();
                    },
                    child: Text('Повторить'),
                  ),
                ],
              ),
            );
          }

          final stores = _getFilteredAndSortedStores(storeProvider.nearbyStores);

          return Column(
            children: [
              // Поиск и фильтры
              _buildSearchAndFilters(),
              
              // Список магазинов
              Expanded(
                child: stores.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () => storeProvider.loadNearbyStores(forceRefresh: true),
                        child: ListView.builder(
                          padding: EdgeInsets.all(16),
                          itemCount: stores.length,
                          itemBuilder: (context, index) {
                            return _buildStoreCard(stores[index]);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.read<StoreProvider>().updateLocation();
        },
        child: Icon(Icons.my_location),
        tooltip: 'Обновить местоположение',
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Column(
        children: [
          // Поиск
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Поиск магазинов...',
              prefixIcon: Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            onChanged: (value) => setState(() {}),
          ),
          
          SizedBox(height: 12),
          
          // Фильтры по сетям
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Все', 'all'),
                _buildFilterChip('Пятёрочка', 'pyaterochka'),
                _buildFilterChip('Магнит', 'magnit'),
                _buildFilterChip('Ашан', 'auchan'),
                _buildFilterChip('Лента', 'lenta'),
                _buildFilterChip('Открытые', 'open'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    
    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? value : 'all';
          });
        },
        selectedColor: Color(AppConstants.primaryColor).withOpacity(0.2),
        checkmarkColor: Color(AppConstants.primaryColor),
      ),
    );
  }

  Widget _buildStoreCard(Store store) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openStoreDetails(store),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (store.network != null)
                          Text(
                            store.network!,
                            style: TextStyle(
                              color: store.networkColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: store.isOpen ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          store.isOpen ? 'Открыт' : 'Закрыт',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (store.rating != null) ...[
                        SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star, color: Colors.orange, size: 16),
                            SizedBox(width: 2),
                            Text(
                              store.rating!.toStringAsFixed(1),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              
              SizedBox(height: 12),
              
              // Адрес и расстояние
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      store.address,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                  if (store.distance != null) ...[
                    Icon(Icons.directions_walk, size: 16, color: Colors.grey[600]),
                    SizedBox(width: 4),
                    Text(
                      '${store.distance!.toStringAsFixed(1)} км',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
              
              SizedBox(height: 8),
              
              // Часы работы
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  SizedBox(width: 4),
                  Text(
                    store.workingHoursText,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
              
              SizedBox(height: 12),
              
              // Действия
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openStoreDetails(store),
                      icon: Icon(Icons.info, size: 16),
                      label: Text('Подробнее'),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _openStoreProducts(store),
                      icon: Icon(Icons.shopping_cart, size: 16),
                      label: Text('Продукты'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.store_mall_directory, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Магазины не найдены',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Попробуйте изменить фильтры\nили увеличить радиус поиска',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<StoreProvider>().loadNearbyStores(forceRefresh: true);
            },
            child: Text('Обновить'),
          ),
        ],
      ),
    );
  }

  List<Store> _getFilteredAndSortedStores(List<Store> stores) {
    List<Store> filtered = stores;
    
    // Поиск
    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((store) =>
        store.name.toLowerCase().contains(query) ||
        store.address.toLowerCase().contains(query) ||
        (store.network?.toLowerCase().contains(query) ?? false)
      ).toList();
    }
    
    // Фильтр по сети
    switch (_selectedFilter) {
      case 'pyaterochka':
        filtered = filtered.where((store) => store.network?.toLowerCase() == 'пятёрочка').toList();
        break;
      case 'magnit':
        filtered = filtered.where((store) => store.network?.toLowerCase() == 'магнит').toList();
        break;
      case 'auchan':
        filtered = filtered.where((store) => store.network?.toLowerCase() == 'ашан').toList();
        break;
      case 'lenta':
        filtered = filtered.where((store) => store.network?.toLowerCase() == 'лента').toList();
        break;
      case 'open':
        filtered = filtered.where((store) => store.isOpen).toList();
        break;
    }
    
    // Сортировка
    switch (_sortBy) {
      case 'distance':
        filtered.sort((a, b) => (a.distance ?? double.infinity)
            .compareTo(b.distance ?? double.infinity));
        break;
      case 'rating':
        filtered.sort((a, b) => (b.rating ?? 0.0)
            .compareTo(a.rating ?? 0.0));
        break;
      case 'name':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
    }
    
    return filtered;
  }

  void _handleSort(String sortBy) {
    setState(() {
      _sortBy = sortBy;
    });
  }

  void _openStoreDetails(Store store) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoreDetailsScreen(store: store),
      ),
    );
  }

  void _openStoreProducts(Store store) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoreDetailsScreen(store: store),
      ),
    ).then((_) {
      // Переключаемся на вкладку продуктов
      // TODO: Передать параметр для открытия нужной вкладки
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}