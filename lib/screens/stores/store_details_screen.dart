import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/store_provider.dart';
import '../../models/meal_plan.dart';
import '../../utils/constants.dart';

class StoreDetailsScreen extends StatefulWidget {
  final Store store;

  const StoreDetailsScreen({
    Key? key,
    required this.store,
  }) : super(key: key);

  @override
  _StoreDetailsScreenState createState() => _StoreDetailsScreenState();
}

class _StoreDetailsScreenState extends State<StoreDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // Загружаем продукты магазина
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StoreProvider>().selectStore(widget.store);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.store.name,
              style: TextStyle(fontSize: 16),
            ),
            if (widget.store.network != null)
              Text(
                widget.store.network!,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.directions),
            onPressed: _openDirections,
          ),
          IconButton(
            icon: Icon(Icons.share),
            onPressed: _shareStore,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Информация', icon: Icon(Icons.info)),
            Tab(text: 'Продукты', icon: Icon(Icons.shopping_cart)),
            Tab(text: 'Отзывы', icon: Icon(Icons.star)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInfoTab(),
          _buildProductsTab(),
          _buildReviewsTab(),
        ],
      ),
    );
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Основная информация
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: widget.store.isOpen ? Colors.green : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        widget.store.isOpen ? 'Открыто' : 'Закрыто',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: widget.store.isOpen ? Colors.green : Colors.red,
                        ),
                      ),
                      Spacer(),
                      if (widget.store.rating != null) ...[
                        Icon(Icons.star, color: Colors.orange, size: 20),
                        SizedBox(width: 4),
                        Text(
                          widget.store.rating!.toStringAsFixed(1),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 16),
                  
                  _buildInfoRow(
                    Icons.location_on,
                    'Адрес',
                    widget.store.address,
                  ),
                  
                  if (widget.store.distance != null)
                    _buildInfoRow(
                      Icons.directions_walk,
                      'Расстояние',
                      '${widget.store.distance!.toStringAsFixed(1)} км',
                    ),
                  
                  if (widget.store.phone != null)
                    _buildInfoRow(
                      Icons.phone,
                      'Телефон',
                      widget.store.phone!,
                      onTap: _callStore,
                    ),
                  
                  _buildInfoRow(
                    Icons.access_time,
                    'Часы работы',
                    widget.store.workingHoursText,
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 16),
          
          // Действия
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _openDirections,
                  icon: Icon(Icons.directions),
                  label: Text('Маршрут'),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _callStore,
                  icon: Icon(Icons.phone),
                  label: Text('Позвонить'),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16),
          
          // Дополнительная информация
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'О магазине',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Сеть магазинов "${widget.store.network ?? 'Неизвестно'}" предлагает широкий ассортимент продуктов питания по доступным ценам. Регулярные акции и скидки.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  SizedBox(height: 16),
                  
                  // Особенности магазина
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildFeatureChip('Свежие продукты', Icons.eco),
                      _buildFeatureChip('Акции', Icons.local_offer),
                      _buildFeatureChip('Парковка', Icons.local_parking),
                      _buildFeatureChip('Доставка', Icons.delivery_dining),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsTab() {
    return Consumer<StoreProvider>(
      builder: (context, storeProvider, _) {
        if (storeProvider.isLoadingProducts) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Загружаем продукты...'),
              ],
            ),
          );
        }

        final products = storeProvider.selectedStoreProducts;

        return Column(
          children: [
            // Поиск продуктов
            Padding(
              padding: EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Поиск продуктов...',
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
                ),
                onChanged: (value) => setState(() {}),
              ),
            ),
            
            // Список продуктов
            Expanded(
              child: _buildProductsList(products),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductsList(List<StoreProduct> products) {
    final query = _searchController.text.toLowerCase();
    final filteredProducts = query.isEmpty
        ? products
        : products.where((product) =>
            product.product.name.toLowerCase().contains(query) ||
            (product.product.category?.toLowerCase().contains(query) ?? false)
          ).toList();

    if (filteredProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              query.isEmpty ? 'Продукты не найдены' : 'Нет результатов поиска',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredProducts.length,
      itemBuilder: (context, index) {
        final storeProduct = filteredProducts[index];
        return _buildProductCard(storeProduct);
      },
    );
  }

  Widget _buildProductCard(StoreProduct storeProduct) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            // Иконка категории
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Color(AppConstants.primaryColor).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getCategoryIcon(storeProduct.product.category),
                color: Color(AppConstants.primaryColor),
              ),
            ),
            SizedBox(width: 12),
            
            // Информация о продукте
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    storeProduct.product.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    storeProduct.product.category ?? 'Продукт',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${storeProduct.product.caloriesPer100g.round()} ккал/100г',
                    style: TextStyle(
                      color: Colors.orange[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        storeProduct.inStock ? Icons.check_circle : Icons.cancel,
                        size: 16,
                        color: storeProduct.inStock ? Colors.green : Colors.red,
                      ),
                      SizedBox(width: 4),
                      Text(
                        storeProduct.inStock ? 'В наличии' : 'Нет в наличии',
                        style: TextStyle(
                          fontSize: 12,
                          color: storeProduct.inStock ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Цена и скидка
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (storeProduct.discount != null) ...[
                  Text(
                    '${storeProduct.price.toStringAsFixed(0)} ₽',
                    style: TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '-${storeProduct.discount!.round()}%',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                Text(
                  '${storeProduct.finalPrice.toStringAsFixed(0)} ₽',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: storeProduct.discount != null ? Colors.red : Colors.black,
                  ),
                ),
                Text(
                  'за ${storeProduct.unit}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.star_border, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Отзывы',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Функция отзывов будет доступна\nв следующем обновлении',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[600]),
            SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.end,
              ),
            ),
            if (onTap != null) ...[
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureChip(String label, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Color(AppConstants.primaryColor).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Color(AppConstants.primaryColor).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: Color(AppConstants.primaryColor),
          ),
          SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Color(AppConstants.primaryColor),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'мясо':
        return Icons.set_meal;
      case 'овощи':
        return Icons.eco;
      case 'фрукты':
        return Icons.apple;
      case 'крупы':
        return Icons.grain;
      case 'молочные продукты':
        return Icons.local_drink;
      case 'рыба':
        return Icons.set_meal;
      case 'яйца':
        return Icons.egg;
      case 'хлебобулочные':
        return Icons.bakery_dining;
      default:
        return Icons.shopping_basket;
    }
  }

  void _openDirections() {
    // TODO: Открыть навигацию к магазину
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Навигация - в разработке')),
    );
  }

  void _callStore() {
    if (widget.store.phone != null) {
      // TODO: Открыть приложение для звонков
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Звонок: ${widget.store.phone}')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Номер телефона не указан')),
      );
    }
  }

  void _shareStore() {
    // TODO: Поделиться информацией о магазине
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Поделиться - в разработке')),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}