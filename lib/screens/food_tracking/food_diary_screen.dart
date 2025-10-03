import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/food_tracking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/food_entry.dart';
import '../../models/meal_plan.dart';
import 'nutrition_stats_screen.dart';
import '../../utils/constants.dart';
import '../../widgets/nutrition_progress_card.dart';
import 'add_food_screen.dart';

class FoodDiaryScreen extends StatefulWidget {
  @override
  _FoodDiaryScreenState createState() => _FoodDiaryScreenState();
}

class _FoodDiaryScreenState extends State<FoodDiaryScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      context.read<FoodTrackingProvider>().loadEntriesForDate(
        user.id.toString(),
        _selectedDate,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Дневник питания'),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: _selectDate,
          ),
          IconButton(
            icon: Icon(Icons.analytics),
            onPressed: _showStatistics,
          ),
        ],
      ),
      body: Consumer<FoodTrackingProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Загружаем дневник питания...'),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _loadData();
            },
            child: SingleChildScrollView(
              padding: EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Заголовок с датой
                  _buildDateHeader(),
                  SizedBox(height: 16),
                  
                  // Прогресс по КБЖУ
                  _buildNutritionSummary(provider),
                  SizedBox(height: 24),
                  
                  // Приемы пищи
                  ...MealType.values.map((mealType) => 
                    _buildMealSection(mealType, provider)
                  ),
                  
                  SizedBox(height: 80), // Отступ для FAB
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addFood(),
        icon: Icon(Icons.add),
        label: Text('Добавить еду'),
      ),
    );
  }

  Widget _buildDateHeader() {
    final isToday = _selectedDate.day == DateTime.now().day &&
                   _selectedDate.month == DateTime.now().month &&
                   _selectedDate.year == DateTime.now().year;
    
    return Card(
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
                Icons.today,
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

  Widget _buildNutritionSummary(FoodTrackingProvider provider) {
    final nutrition = provider.todayNutrition;
    final user = context.read<AuthProvider>().user;
    
    // Рассчитываем целевые значения на основе данных пользователя
    final targets = _calculateUserTargets(user);

    return NutritionProgressCard(
      current: nutrition,
      targets: targets,
    );
  }

  // Добавляем метод для расчета целевых значений
  NutritionTargets _calculateUserTargets(user) {
    if (user == null) {
      // Значения по умолчанию
      return NutritionTargets(
        calories: 2000,
        protein: 150,
        fats: 67,
        carbs: 250,
      );
    }

    // Простой расчет BMR по формуле Миффлина-Сан Жеора
    double bmr = 1800; // Значение по умолчанию
    
    if (user.weight != null && user.height != null && user.age != null) {
      if (user.gender == 'male') {
        bmr = 88.362 + (13.397 * user.weight!) + (4.799 * user.height!) - (5.677 * user.age!);
      } else {
        bmr = 447.593 + (9.247 * user.weight!) + (3.098 * user.height!) - (4.330 * user.age!);
      }
    }

    // Коэффициент активности
    double activityMultiplier = 1.2;
    switch (user.activityLevel) {
      case 'light':
        activityMultiplier = 1.375;
        break;
      case 'moderate':
        activityMultiplier = 1.55;
        break;
      case 'active':
        activityMultiplier = 1.725;
        break;
      case 'very_active':
        activityMultiplier = 1.9;
        break;
    }

    double calories = bmr * activityMultiplier;

    // Корректируем под цель
    switch (user.goal) {
      case 'lose_weight':
        calories *= 0.85; // Дефицит 15%
        break;
      case 'gain_weight':
      case 'build_muscle':
        calories *= 1.15; // Профицит 15%
        break;
    }

    // Рассчитываем БЖУ
    double protein = (calories * 0.25) / 4; // 25% от калорий
    double fats = (calories * 0.25) / 9; // 25% от калорий
    double carbs = (calories * 0.50) / 4; // 50% от калорий

    return NutritionTargets(
      calories: calories,
      protein: protein,
      fats: fats,
      carbs: carbs,
    );
  }

  Widget _buildMealSection(MealType mealType, FoodTrackingProvider provider) {
    final entries = provider.getEntriesForMealType(mealType);
    final nutrition = provider.getNutritionForMealType(mealType);
    
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Заголовок приема пищи
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: mealType.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    mealType.emoji,
                    style: TextStyle(fontSize: 20),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mealType.displayName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (entries.isNotEmpty)
                        Text(
                          '${nutrition.calories.round()} ккал • ${entries.length} продуктов',
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add_circle_outline),
                  color: Color(AppConstants.primaryColor),
                  onPressed: () => _addFood(mealType: mealType),
                ),
              ],
            ),
            
            // Список продуктов
            if (entries.isNotEmpty) ...[
              SizedBox(height: 12),
              ...entries.map((entry) => _buildFoodEntryTile(entry)),
              
              // Итого по приему пищи
              if (entries.length > 1) ...[
                Divider(),
                Row(
                  children: [
                    Text(
                      'Итого:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    Text(
                      '${nutrition.calories.round()} ккал',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                  ],
                ),
              ],
            ] else ...[
              SizedBox(height: 8),
              Center(
                child: Text(
                  'Продукты не добавлены',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFoodEntryTile(FoodEntry entry) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Color(AppConstants.primaryColor),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.product.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${entry.amount.round()}г',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                if (entry.notes != null)
                  Text(
                    entry.notes!,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.nutrition.calories.round()} ккал',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.orange[700],
                ),
              ),
              Text(
                'Б${entry.nutrition.protein.round()} Ж${entry.nutrition.fats.round()} У${entry.nutrition.carbs.round()}',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            onSelected: (action) => _handleEntryAction(action, entry),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 20),
                    SizedBox(width: 8),
                    Text('Изменить'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Удалить', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(Duration(days: 365)),
      lastDate: DateTime.now().add(Duration(days: 7)),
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
      _loadData();
    }
  }

  void _addFood({MealType? mealType}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddFoodScreen(
          initialMealType: mealType,
          selectedDate: _selectedDate,
        ),
      ),
    );

    if (result == true) {
      _loadData(); // Обновляем данные после добавления
    }
  }

  void _handleEntryAction(String action, FoodEntry entry) {
    switch (action) {
      case 'edit':
        // TODO: Редактирование записи
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Редактирование - в разработке')),
        );
        break;
      case 'delete':
        _deleteEntry(entry);
        break;
    }
  }

  void _deleteEntry(FoodEntry entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Удалить запись?'),
        content: Text('Вы уверены, что хотите удалить "${entry.product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context.read<FoodTrackingProvider>()
                  .deleteFoodEntry(entry.id);
              
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Запись удалена'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Удалить'),
          ),
        ],
      ),
    );
  }

  void _showStatistics() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => NutritionStatsScreen(),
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