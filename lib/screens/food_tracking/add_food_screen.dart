import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/food_tracking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/food_entry.dart';
import '../../models/product.dart';
import '../../utils/constants.dart';

class AddFoodScreen extends StatefulWidget {
  final MealType? initialMealType;
  final DateTime? selectedDate;

  const AddFoodScreen({
    Key? key,
    this.initialMealType,
    this.selectedDate,
  }) : super(key: key);

  @override
  _AddFoodScreenState createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  final _searchController = TextEditingController();
  final _amountController = TextEditingController(text: '100');
  final _notesController = TextEditingController();
  
  Product? _selectedProduct;
  MealType _selectedMealType = MealType.breakfast;
  DateTime _selectedDateTime = DateTime.now();
  
  @override
  void initState() {
    super.initState();
    _selectedMealType = widget.initialMealType ?? MealType.breakfast;
    _selectedDateTime = widget.selectedDate ?? DateTime.now();
    
    // Загружаем популярные продукты при открытии
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FoodTrackingProvider>().searchProducts('');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Добавить продукт'),
        actions: [
          TextButton(
            onPressed: _selectedProduct != null ? _addFood : null,
            child: Text(
              'Добавить',
              style: TextStyle(
                color: _selectedProduct != null ? Colors.black : Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Поиск продуктов
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Поиск продуктов...',
                    prefixIcon: Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              context.read<FoodTrackingProvider>().searchProducts('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (query) {
                    context.read<FoodTrackingProvider>().searchProducts(query);
                  },
                ),
                SizedBox(height: 12),
                
                // Быстрые фильтры по категориям
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryChip('Все', ''),
                      _buildCategoryChip('Мясо', 'мясо'),
                      _buildCategoryChip('Овощи', 'овощи'),
                      _buildCategoryChip('Фрукты', 'фрукты'),
                      _buildCategoryChip('Крупы', 'крупы'),
                      _buildCategoryChip('Молочные', 'молочные'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Список продуктов
          Expanded(
            flex: 2,
            child: Consumer<FoodTrackingProvider>(
              builder: (context, provider, _) {
                if (provider.isSearching) {
                  return Center(child: CircularProgressIndicator());
                }
                
                if (provider.searchResults.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'Продукты не найдены',
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  );
                }
                
                return ListView.builder(
                  itemCount: provider.searchResults.length,
                  itemBuilder: (context, index) {
                    final product = provider.searchResults[index];
                    final isSelected = _selectedProduct?.id == product.id;
                    
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      color: isSelected ? Color(AppConstants.primaryColor).withOpacity(0.1) : null,
                      child: ListTile(
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? Color(AppConstants.primaryColor)
                                : Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _getCategoryIcon(product.category),
                            color: isSelected ? Colors.white : Colors.grey[600],
                          ),
                        ),
                        title: Text(
                          product.name,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.category ?? 'Продукт'),
                            Text(
                              '${product.caloriesPer100g.round()} ккал на 100г',
                              style: TextStyle(
                                color: Colors.orange[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        trailing: isSelected 
                            ? Icon(Icons.check_circle, color: Color(AppConstants.primaryColor))
                            : null,
                        onTap: () {
                          setState(() {
                            _selectedProduct = product;
                          });
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
          
          // Панель настроек
          if (_selectedProduct != null)
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Настройки порции',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  // Количество
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Количество (г)',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            setState(() {}); // Обновляем UI для пересчета КБЖУ
                          },
                        ),
                      ),
                      SizedBox(width: 16),
                      
                      // Тип приема пищи
                      Expanded(
                        child: DropdownButtonFormField<MealType>(
                          value: _selectedMealType,
                          decoration: InputDecoration(
                            labelText: 'Прием пищи',
                            border: OutlineInputBorder(),
                          ),
                          items: MealType.values.map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Row(
                                children: [
                                  Text(type.emoji),
                                  SizedBox(width: 8),
                                  Text(type.displayName),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedMealType = value;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Заметки
                  TextField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'Заметки (необязательно)',
                      hintText: 'Например: с маслом, жареное...',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Информация о КБЖУ
                  _buildNutritionInfo(),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, String category) {
    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        onSelected: (selected) {
          if (selected) {
            _searchController.text = category;
            context.read<FoodTrackingProvider>().searchProducts(category);
          }
        },
        selected: false,
      ),
    );
  }

  Widget _buildNutritionInfo() {
    if (_selectedProduct == null) return SizedBox.shrink();
    
    final amount = double.tryParse(_amountController.text) ?? 100;
    final nutrition = _selectedProduct!.getNutritionForAmount(amount);
    
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Пищевая ценность (${amount.round()}г):',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNutrientChip('${nutrition.calories.round()} ккал', Colors.red),
              _buildNutrientChip('Б: ${nutrition.protein.round()}г', Colors.blue),
              _buildNutrientChip('Ж: ${nutrition.fats.round()}г', Colors.orange),
              _buildNutrientChip('У: ${nutrition.carbs.round()}г', Colors.green),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientChip(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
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
        return Icons.restaurant;
    }
  }

  Future<void> _addFood() async {
    if (_selectedProduct == null) return;
    
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    
    final amount = double.tryParse(_amountController.text) ?? 100;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Введите корректное количество'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    final entry = FoodEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      product: _selectedProduct!,
      amount: amount,
      timestamp: _selectedDateTime,
      mealType: _selectedMealType,
      notes: _notesController.text.trim().isNotEmpty 
          ? _notesController.text.trim() 
          : null,
      userId: user.id.toString(),
    );
    
    final success = await context.read<FoodTrackingProvider>().addFoodEntry(entry);
    
    if (success) {
      Navigator.pop(context, true); // Возвращаем true для обновления предыдущего экрана
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Продукт добавлен в дневник'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка при добавлении продукта'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}