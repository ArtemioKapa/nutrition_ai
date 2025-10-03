import 'package:flutter/material.dart';
import '../../models/meal_plan.dart';
import '../../utils/constants.dart';

class ShoppingListScreen extends StatefulWidget {
  final List<ShoppingListItem> items;
  final String title;

  const ShoppingListScreen({
    Key? key,
    required this.items,
    this.title = 'Список покупок',
  }) : super(key: key);

  @override
  _ShoppingListScreenState createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  late List<ShoppingListItem> _items;
  String _selectedStore = 'Все магазины';
  
  @override
  void initState() {
    super.initState();
    _items = List.from(widget.items);
  }

  @override
  Widget build(BuildContext context) {
    final completedItems = _items.where((item) => item.isCompleted).length;
    final totalItems = _items.length;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedStore = value;
              });
            },
            itemBuilder: (context) {
              final stores = ['Все магазины'];
              for (final item in _items) {
                for (final store in item.availableStores) {
                  if (!stores.contains(store.name)) {
                    stores.add(store.name);
                  }
                }
              }
              
              return stores.map((store) => PopupMenuItem(
                value: store,
                child: Text(store),
              )).toList();
            },
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.store),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Прогресс
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.shopping_cart, color: Color(AppConstants.primaryColor)),
                    SizedBox(width: 8),
                    Text(
                      'Прогресс покупок',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    Text(
                      '$completedItems / $totalItems',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                LinearProgressIndicator(
                  value: totalItems > 0 ? completedItems / totalItems : 0,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation(Color(AppConstants.primaryColor)),
                ),
                SizedBox(height: 8),
                Text(
                  completedItems == totalItems 
                      ? '🎉 Все покупки завершены!' 
                      : 'Осталось купить: ${totalItems - completedItems} товаров',
                  style: TextStyle(
                    color: completedItems == totalItems 
                        ? Colors.green[700] 
                        : Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          // Список товаров
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: _getFilteredItems().length,
              itemBuilder: (context, index) {
                final item = _getFilteredItems()[index];
                return _buildShoppingItem(item, index);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showStoreMap,
        icon: Icon(Icons.map),
        label: Text('Карта магазинов'),
      ),
    );
  }

  List<ShoppingListItem> _getFilteredItems() {
    if (_selectedStore == 'Все магазины') {
      return _items;
    }
    
    return _items.where((item) => 
      item.availableStores.any((store) => store.name == _selectedStore)
    ).toList();
  }

  Widget _buildShoppingItem(ShoppingListItem item, int index) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Checkbox(
          value: item.isCompleted,
          onChanged: (value) {
            setState(() {
              final itemIndex = _items.indexOf(item);
              _items[itemIndex] = ShoppingListItem(
                product: item.product,
                amount: item.amount,
                unit: item.unit,
                availableStores: item.availableStores,
                isCompleted: value ?? false,
              );
            });
          },
          activeColor: Color(AppConstants.primaryColor),
        ),
        title: Text(
          item.product.name,
          style: TextStyle(
            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
            color: item.isCompleted ? Colors.grey : null,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.amount.round()} ${item.unit}',
              style: TextStyle(
                color: item.isCompleted ? Colors.grey : Colors.grey[600],
              ),
            ),
            if (item.availableStores.isNotEmpty)
              Text(
                'Доступно в: ${item.availableStores.map((s) => s.name).join(', ')}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue[600],
                ),
              ),
          ],
        ),
        trailing: item.isCompleted 
            ? Icon(Icons.check_circle, color: Colors.green)
            : PopupMenuButton<String>(
                onSelected: (action) => _handleItemAction(action, item),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'alternatives',
                    child: Row(
                      children: [
                        Icon(Icons.swap_horiz, size: 20),
                        SizedBox(width: 8),
                        Text('Альтернативы'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'stores',
                    child: Row(
                      children: [
                        Icon(Icons.store, size: 20),
                        SizedBox(width: 8),
                        Text('Где купить'),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _handleItemAction(String action, ShoppingListItem item) {
    switch (action) {
      case 'alternatives':
        _showAlternatives(item);
        break;
      case 'stores':
        _showStoreInfo(item);
        break;
    }
  }

  void _showAlternatives(ShoppingListItem item) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Альтернативы для ${item.product.name}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Text('🔄 Функция поиска альтернатив будет доступна в следующем обновлении'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Понятно'),
            ),
          ],
        ),
      ),
    );
  }

  void _showStoreInfo(ShoppingListItem item) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Где купить ${item.product.name}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            ...item.availableStores.map((store) => ListTile(
              leading: Icon(Icons.store),
              title: Text(store.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(store.address),
                  if (store.distance != null)
                    Text('${store.distance!.toStringAsFixed(1)} км от вас'),
                ],
              ),
              trailing: IconButton(
                icon: Icon(Icons.directions),
                onPressed: () {
                  // TODO: Открыть навигацию
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Навигация к ${store.name}')),
                  );
                },
              ),
            )),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Закрыть'),
            ),
          ],
        ),
      ),
    );
  }

  void _showStoreMap() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Карта магазинов будет доступна в следующем обновлении'),
        action: SnackBarAction(
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );
  }
}