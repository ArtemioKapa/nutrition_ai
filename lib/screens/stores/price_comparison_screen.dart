import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/store_provider.dart';
import '../../models/meal_plan.dart';
import '../../models/product.dart';
import '../../utils/constants.dart';
import 'store_details_screen.dart';

class PriceComparisonScreen extends StatefulWidget {
  final String? initialQuery;
  final Product? product;

  const PriceComparisonScreen({
    Key? key,
    this.initialQuery,
    this.product,
  }) : super(key: key);

  @override
  _PriceComparisonScreenState createState() => _PriceComparisonScreenState();
}

class _PriceComparisonScreenState extends State<PriceComparisonScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<StoreProductOffer> _offers = [];
  bool _isLoading = false;
  String _sortBy = 'price'; // price, distance, rating

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;
      _searchOffers();
    } else if (widget.product != null) {
      _searchController.text = widget.product!.name;
      _searchOffers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Сравнение цен'),
        backgroundColor: Color(AppConstants.primaryColor),
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleSort,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'price',
                child: Row(
                  children: [
                    Icon(Icons.attach_money),
                    SizedBox(width: 8),
                    Text('По цене'),
                  ],
                ),
              ),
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
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Поиск
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey[50],
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Поиск продукта для сравнения цен...',
                prefixIcon: Icon(Icons.search),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _offers.clear();
                          });
                        },
                      ),
                    IconButton(
                      icon: Icon(Icons.search),
                      onPressed: _searchOffers,
                    ),
                  ],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onSubmitted: (_) => _searchOffers(),
            ),
          ),

          // Результаты
          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: Color(AppConstants.primaryColor),
                        ),
                        SizedBox(height: 16),
                        Text('Ищем лучшие предложения...'),
                      ],
                    ),
                  )
                : _offers.isEmpty
                    ? _buildEmptyState()
                    : _buildOffersList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            _searchController.text.isEmpty
                ? 'Введите название продукта'
                : 'Продукт не найден',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Попробуйте изменить поисковый запрос',
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              _searchController.text = 'хлеб';
              _searchOffers();
            },
            icon: Icon(Icons.lightbulb_outline),
            label: Text('Попробовать "хлеб"'),
          ),
        ],
      ),
    );
  }

  Widget _buildOffersList() {
    final sortedOffers = _getSortedOffers();

    return Column(
      children: [
        // Заголовок с количеством предложений
        Container(
          padding: EdgeInsets.all(16),
          color: Colors.blue[50],
          child: Row(
            children: [
              Icon(Icons.local_offer, color: Colors.blue[700]),
              SizedBox(width: 8),
              Text(
                'Найдено ${sortedOffers.length} предложений',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
              Spacer(),
              if (sortedOffers.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Лучшая: ${sortedOffers.first.storeProduct.finalPrice.toStringAsFixed(0)} ₽',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Список предложений
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: sortedOffers.length,
            itemBuilder: (context, index) {
              final offer = sortedOffers[index];
              final isFirst = index == 0;
              return _buildOfferCard(offer, isFirst);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOfferCard(StoreProductOffer offer, bool isBestOffer) {
    final store = offer.store;
    final storeProduct = offer.storeProduct;

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: isBestOffer ? 4 : 2,
      color: isBestOffer ? Colors.green[50] : null,
      child: InkWell(
        onTap: () => _openStoreDetails(store),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок магазина
              Row(
                children: [
                  if (isBestOffer)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'ЛУЧШАЯ ЦЕНА',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (isBestOffer) SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      store.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isBestOffer ? Colors.green[800] : null,
                      ),
                    ),
                  ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: store.isOpen ? Colors.green : Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 8),

              // Информация о магазине
              Row(
                children: [
                  if (store.network != null) ...[
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: store.networkColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        store.network!,
                        style: TextStyle(
                          fontSize: 12,
                          color: store.networkColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                  ],
                  Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                  SizedBox(width: 4),
                  Text(
                    '${store.distance?.toStringAsFixed(1) ?? '?'} км',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(width: 12),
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

              SizedBox(height: 12),

              // Информация о продукте и цене
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          storeProduct.product.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (storeProduct.discount != null) ...[
                        Text(
                          '${storeProduct.price.toStringAsFixed(0)} ₽',
                          style: TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        Row(
                          children: [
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
                            SizedBox(width: 4),
                            Text(
                              '${storeProduct.finalPrice.toStringAsFixed(0)} ₽',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ] else
                        Text(
                          '${storeProduct.finalPrice.toStringAsFixed(0)} ₽',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: isBestOffer ? Colors.green[700] : Colors.black,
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

              SizedBox(height: 12),

              // Адрес
              Text(
                store.address,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _searchOffers() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final storeProvider = context.read<StoreProvider>();
      final offers = await storeProvider.getBestOffers(query);
      
      setState(() {
        _offers = offers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка поиска: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  List<StoreProductOffer> _getSortedOffers() {
    final sortedOffers = List<StoreProductOffer>.from(_offers);
    
    switch (_sortBy) {
      case 'price':
        sortedOffers.sort((a, b) => 
          a.storeProduct.finalPrice.compareTo(b.storeProduct.finalPrice));
        break;
      case 'distance':
        sortedOffers.sort((a, b) => 
          (a.store.distance ?? double.infinity).compareTo(b.store.distance ?? double.infinity));
        break;
      case 'rating':
        sortedOffers.sort((a, b) => 
          (b.store.rating ?? 0.0).compareTo(a.store.rating ?? 0.0));
        break;
    }
    
    return sortedOffers;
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}