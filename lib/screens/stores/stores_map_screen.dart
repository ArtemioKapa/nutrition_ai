import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import '../../providers/store_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/meal_plan.dart';
import '../../utils/constants.dart';
import '../../config/app_config.dart';
import 'store_details_screen.dart';

class StoresMapScreen extends StatefulWidget {
  @override
  _StoresMapScreenState createState() => _StoresMapScreenState();
}

class _StoresMapScreenState extends State<StoresMapScreen> {
  late YandexMapController _mapController;
  final List<MapObject> _mapObjects = [];
  bool _isMapReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStores();
    });
  }

  void _loadStores() {
    context.read<StoreProvider>().loadNearbyStores();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Карта магазинов'),
        backgroundColor: Color(AppConstants.primaryColor),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.my_location),
            onPressed: _goToCurrentLocation,
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'radius',
                child: Row(
                  children: [
                    Icon(Icons.radio_button_unchecked),
                    SizedBox(width: 8),
                    Text('Радиус поиска'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'info',
                child: Row(
                  children: [
                    Icon(Icons.info),
                    SizedBox(width: 8),
                    Text('О сервисах'),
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
                  CircularProgressIndicator(
                    color: Color(AppConstants.primaryColor),
                  ),
                  SizedBox(height: 16),
                  Text('Загружаем карту и магазины...'),
                  SizedBox(height: 8),
                  Text(
                    'Активные сервисы: ${AppConfig.activeServices.join(', ')}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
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
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      storeProvider.clearError();
                      _loadStores();
                    },
                    child: Text('Повторить'),
                  ),
                ],
              ),
            );
          }

          return Stack(
            children: [
              // Yandex карта
              YandexMap(
                onMapCreated: _onMapCreated,
                mapObjects: _mapObjects,
                onCameraPositionChanged: _onCameraPositionChanged,
                logoAlignment: const MapAlignment(
                  horizontal: HorizontalAlignment.left,
                  vertical: VerticalAlignment.bottom,
                ),
                mapType: MapType.map,
                mode2DEnabled: true,
                rotateGesturesEnabled: true,
                scrollGesturesEnabled: true,
                tiltGesturesEnabled: false,
                zoomGesturesEnabled: true,
                nightModeEnabled: false,
                fastTapEnabled: false,
              ),
              
              // Информационная панель внизу
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildBottomPanel(storeProvider),
              ),
              
              // Кнопки управления
              Positioned(
                top: 16,
                right: 16,
                child: Column(
                  children: [
                    FloatingActionButton(
                      mini: true,
                      heroTag: "location",
                      onPressed: _updateLocation,
                      child: Icon(Icons.my_location),
                      backgroundColor: Colors.white,
                      foregroundColor: Color(AppConstants.primaryColor),
                    ),
                    SizedBox(height: 8),
                    FloatingActionButton(
                      mini: true,
                      heroTag: "refresh",
                      onPressed: () {
                        storeProvider.clearError();
                        _loadStores();
                      },
                      child: Icon(Icons.refresh),
                      backgroundColor: Colors.white,
                      foregroundColor: Color(AppConstants.primaryColor),
                    ),
                  ],
                ),
              ),
              
              // Индикатор статуса сервисов
              if (AppConfig.SHOW_MOCK_DATA_WARNING)
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.info, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          AppConfig.currentEnvironment,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomPanel(StoreProvider storeProvider) {
    final stores = storeProvider.nearbyStores;
    
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.symmetric(vertical: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.store, color: Color(AppConstants.primaryColor)),
                SizedBox(width: 8),
                Text(
                  'Найдено магазинов: ${stores.length}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Spacer(),
                TextButton(
                  onPressed: () => _showStoresList(stores),
                  child: Text('Показать список'),
                ),
              ],
            ),
          ),
          Expanded(
            child: stores.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.store_mall_directory, 
                             size: 48, 
                             color: Colors.grey[400]),
                        SizedBox(height: 8),
                        Text(
                          'Магазины не найдены',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    itemCount: stores.length,
                    itemBuilder: (context, index) {
                      final store = stores[index];
                      return _buildStoreCard(store);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreCard(Store store) {
    return Container(
      width: 280,
      margin: EdgeInsets.only(right: 12, bottom: 16),
      child: Card(
        elevation: 2,
        child: InkWell(
          onTap: () => _showStoreDetails(store),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: store.isOpen ? Colors.green : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        store.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (store.network != null)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: store.networkColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          store.network!,
                          style: TextStyle(
                            fontSize: 10,
                            color: store.networkColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  store.address,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                    SizedBox(width: 4),
                    Text(
                      '${store.distance?.toStringAsFixed(1) ?? '?'} км',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Spacer(),
                    if (store.rating != null) ...[
                      Icon(Icons.star, size: 14, color: Colors.orange),
                      SizedBox(width: 2),
                      Text(
                        store.rating!.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onMapCreated(YandexMapController controller) {
    _mapController = controller;
    _isMapReady = true;
    _updateMapObjects();
  }

  void _onCameraPositionChanged(
    CameraPosition position,
    CameraUpdateReason reason,
    bool finished,
  ) {
    // Логика для обновления магазинов при изменении позиции карты
    if (finished && reason == CameraUpdateReason.gestures) {
      // Можно добавить обновление магазинов для новой области
    }
  }

  void _updateMapObjects() {
    if (!_isMapReady) return;

    final storeProvider = context.read<StoreProvider>();
    final stores = storeProvider.nearbyStores;
    final currentLocation = storeProvider.currentLocation;

    _mapObjects.clear();

    // Добавляем текущее местоположение
    if (currentLocation != null) {
      _mapObjects.add(
        PlacemarkMapObject(
          mapId: MapObjectId('current_location'),
          point: Point(
            latitude: currentLocation.latitude,
            longitude: currentLocation.longitude,
          ),
          icon: PlacemarkIcon.single(
            PlacemarkIconStyle(
              image: BitmapDescriptor.fromAssetImage('assets/icons/current_location.png'),
              scale: 0.5,
            ),
          ),
          opacity: 0.8,
        ),
      );

      // Центрируем карту на текущем местоположении
      _mapController.moveCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: Point(
              latitude: currentLocation.latitude,
              longitude: currentLocation.longitude,
            ),
            zoom: 14,
          ),
        ),
      );
    }

    // Добавляем магазины
    for (final store in stores) {
      _mapObjects.add(
        PlacemarkMapObject(
          mapId: MapObjectId('store_${store.id}'),
          point: Point(
            latitude: store.latitude,
            longitude: store.longitude,
          ),
          icon: PlacemarkIcon.single(
            PlacemarkIconStyle(
              image: BitmapDescriptor.fromAssetImage('assets/icons/store_marker.png'),
              scale: 0.3,
            ),
          ),
          opacity: 0.9,
          onTap: (mapObject, point) => _showStoreDetails(store),
        ),
      );
    }

    setState(() {});
  }

  void _goToCurrentLocation() {
    final storeProvider = context.read<StoreProvider>();
    final currentLocation = storeProvider.currentLocation;
    
    if (currentLocation != null && _isMapReady) {
      _mapController.moveCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: Point(
              latitude: currentLocation.latitude,
              longitude: currentLocation.longitude,
            ),
            zoom: 15,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Местоположение не определено')),
      );
    }
  }

  void _updateLocation() {
    context.read<StoreProvider>().updateLocation().then((_) {
      _updateMapObjects();
    });
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'radius':
        _showRadiusDialog();
        break;
      case 'info':
        _showInfoDialog();
        break;
    }
  }

  void _showRadiusDialog() {
    final storeProvider = context.read<StoreProvider>();
    double currentRadius = storeProvider.searchRadius;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Радиус поиска'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Текущий радиус: ${currentRadius.toStringAsFixed(1)} км'),
              SizedBox(height: 16),
              Slider(
                value: currentRadius,
                min: 1.0,
                max: 20.0,
                divisions: 19,
                label: '${currentRadius.toStringAsFixed(1)} км',
                activeColor: Color(AppConstants.primaryColor),
                onChanged: (value) {
                  setState(() {
                    currentRadius = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () {
                storeProvider.setSearchRadius(currentRadius);
                Navigator.pop(context);
                _loadStores();
              },
              child: Text('Применить'),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Информация о сервисах'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Текущая конфигурация:', 
                 style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Среда: ${AppConfig.currentEnvironment}'),
            SizedBox(height: 4),
            Text('Активные сервисы:'),
            ...AppConfig.activeServices.map((service) => 
              Padding(
                padding: EdgeInsets.only(left: 16, top: 2),
                child: Text('• $service'),
              )
            ),
            SizedBox(height: 12),
            if (!AppConfig.USE_REAL_STORES)
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Text(
                  'Для отображения реальных магазинов подключите Yandex Search API',
                  style: TextStyle(fontSize: 12),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Понятно'),
          ),
        ],
      ),
    );
  }

  void _showStoreDetails(Store store) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoreDetailsScreen(store: store),
      ),
    );
  }

  void _showStoresList(List<Store> stores) {
    Navigator.pop(context); // Возвращаемся к списку магазинов
  }

  @override
  void dispose() {
    super.dispose();
  }
}