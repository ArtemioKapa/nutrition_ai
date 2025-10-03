import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/meal_plan.dart';
import '../../utils/constants.dart';
import '../../widgets/nutrition_progress_card.dart';
import '../../widgets/meal_card.dart';
import '../shopping/shopping_list_screen.dart';

class MealPlanScreen extends StatefulWidget {
  @override
  _MealPlanScreenState createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MealPlanProvider>().loadMealPlan(_selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Мой рацион'),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: _selectDate,
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'analyze',
                child: Row(
                  children: [
                    Icon(Icons.analytics),
                    SizedBox(width: 8),
                    Text('Анализ прогресса'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Экспорт рациона'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer2<MealPlanProvider, AuthProvider>(
        builder: (context, mealPlanProvider, authProvider, _) {
          if (mealPlanProvider.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Загружаем ваш рацион...'),
                ],
              ),
            );
          }

          if (mealPlanProvider.error != null) {
            return _buildErrorState(mealPlanProvider.error!);
          }

          final mealPlan = mealPlanProvider.currentMealPlan;
          
          if (mealPlan == null) {
            return _buildEmptyState(authProvider);
          }

          return _buildMealPlanContent(mealPlan, mealPlanProvider);
        },
      ),
      floatingActionButton: Consumer2<MealPlanProvider, AuthProvider>(
        builder: (context, mealPlanProvider, authProvider, _) {
          return FloatingActionButton.extended(
            onPressed: mealPlanProvider.isGenerating 
                ? null 
                : () => _generateNewMealPlan(authProvider),
            icon: mealPlanProvider.isGenerating
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : Icon(Icons.auto_awesome),
            label: Text(mealPlanProvider.isGenerating 
                ? 'Генерируем...' 
                : 'ИИ рацион'),
            backgroundColor: mealPlanProvider.isGenerating 
                ? Colors.grey 
                : Color(AppConstants.primaryColor),
          );
        },
      ),
    );
  }

  Widget _buildMealPlanContent(MealPlan mealPlan, MealPlanProvider provider) {
    return RefreshIndicator(
      onRefresh: () => context.read<MealPlanProvider>().loadMealPlan(_selectedDate),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Дата и основная информация
            _buildDateHeader(),
            SizedBox(height: 16),
            
            // Прогресс по КБЖУ
            NutritionProgressCard(
              current: mealPlan.totalNutrition,
              targets: mealPlan.targets,
            ),
            SizedBox(height: 24),
            
            // ИИ рекомендации
            if (mealPlan.aiRecommendations != null || provider.aiRecommendations != null)
              _buildAiRecommendations(
                mealPlan.aiRecommendations ?? provider.aiRecommendations!
              ),
            
            // Приемы пищи
            Row(
              children: [
                Text(
                  'Приемы пищи',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Spacer(),
                Text(
                  '${mealPlan.meals.length} приема',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            ...mealPlan.meals.map((meal) => Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: MealCard(
                meal: meal,
                onTap: () => _showMealDetails(meal),
              ),
            )),
            
            // Список покупок
            if (mealPlan.shoppingList.isNotEmpty)
              _buildShoppingList(mealPlan.shoppingList),
            
            SizedBox(height: 80), // Отступ для FAB
          ],
        ),
      ),
    );
  }

  Widget _buildDateHeader() {
    final isToday = _selectedDate.day == DateTime.now().day &&
                   _selectedDate.month == DateTime.now().month &&
                   _selectedDate.year == DateTime.now().year;
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(AppConstants.primaryColor).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.calendar_today,
                color: Color(AppConstants.primaryColor),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isToday ? 'Сегодня' : _formatDate(_selectedDate),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _formatDateFull(_selectedDate),
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isToday)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'СЕГОДНЯ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiRecommendations(String recommendations) {
    return Card(
      elevation: 2,
      color: Colors.blue[50],
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.psychology, color: Colors.white, size: 20),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Рекомендации ИИ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, size: 20),
                  onPressed: () {
                    context.read<MealPlanProvider>().clearRecommendations();
                  },
                ),
              ],
            ),
            SizedBox(height: 12),
            Text(
              recommendations,
              style: TextStyle(
                color: Colors.blue[700],
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShoppingList(List<ShoppingListItem> items) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shopping_cart, color: Color(AppConstants.primaryColor)),
                SizedBox(width: 8),
                Text(
                  'Список покупок',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Spacer(),
                Text(
                  '${items.length} товаров',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            ...items.take(5).map((item) => Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(
                    item.isCompleted 
                        ? Icons.check_box 
                        : Icons.check_box_outline_blank, 
                    size: 20,
                    color: item.isCompleted 
                        ? Colors.green 
                        : Colors.grey,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${item.product.name} - ${item.amount} ${item.unit}',
                      style: TextStyle(
                        decoration: item.isCompleted 
                            ? TextDecoration.lineThrough 
                            : null,
                        color: item.isCompleted 
                            ? Colors.grey 
                            : null,
                      ),
                    ),
                  ),
                  if (item.availableStores.isNotEmpty)
                    Text(
                      item.availableStores.first.name,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            )),
            if (items.length > 5) ...[
              SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => _showFullShoppingList(items),
                  child: Text('Показать все товары (${items.length})'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AuthProvider authProvider) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.restaurant_menu,
                size: 64,
                color: Colors.grey[400],
              ),
            ),
            SizedBox(height: 32),
            Text(
              'Рацион не найден',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Давайте создадим персональный рацион\nс помощью ИИ-ассистента',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
            SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _generateNewMealPlan(authProvider),
              icon: Icon(Icons.auto_awesome),
              label: Text('Сгенерировать рацион'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.red[400],
            ),
            SizedBox(height: 24),
            Text(
              'Ошибка',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red[600],
              ),
            ),
            SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red[600],
              ),
            ),
            SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () {
                    context.read<MealPlanProvider>().clearError();
                  },
                  child: Text('Закрыть'),
                ),
                SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<MealPlanProvider>().clearError();
                    context.read<MealPlanProvider>().loadMealPlan(_selectedDate);
                  },
                  child: Text('Попробовать снова'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(Duration(days: 30)),
      lastDate: DateTime.now().add(Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(AppConstants.primaryColor),
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
      context.read<MealPlanProvider>().loadMealPlan(date);
    }
  }

  void _generateNewMealPlan(AuthProvider authProvider) {
    final user = authProvider.user;
    if (user == null) return;

    context.read<MealPlanProvider>().generateMealPlan(
      user: user,
      date: _selectedDate,
      preferences: {}, // TODO: Добавить настройки предпочтений
      availableStores: [], // TODO: Получить список доступных магазинов
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'analyze':
        _showProgressAnalysis();
        break;
      case 'export':
        _exportMealPlan();
        break;
    }
  }

  void _showProgressAnalysis() {
    // TODO: Показать анализ прогресса
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Анализ прогресса - в разработке')),
    );
  }

  void _exportMealPlan() {
    // TODO: Экспорт рациона
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Экспорт рациона - в разработке')),
    );
  }

  void _showMealDetails(meal) {
    // TODO: Показать детали приема пищи
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Детали приема пищи - в разработке')),
    );
  }

  void _showFullShoppingList(List<ShoppingListItem> items) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ShoppingListScreen(
        items: items,
        title: 'Список покупок на ${_formatDate(_selectedDate)}',
      ),
    ),
  );
}

  String _formatDate(DateTime date) {
    final months = [
      'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
      'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  String _formatDateFull(DateTime date) {
    final weekdays = [
      'Понедельник', 'Вторник', 'Среда', 'Четверг',
      'Пятница', 'Суббота', 'Воскресенье'
    ];
    return weekdays[date.weekday - 1];
  }
}