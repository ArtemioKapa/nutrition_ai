import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/food_tracking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/food_entry.dart';
import '../../models/product.dart';
import '../../utils/constants.dart';

class NutritionStatsScreen extends StatefulWidget {
  @override
  _NutritionStatsScreenState createState() => _NutritionStatsScreenState();
}

class _NutritionStatsScreenState extends State<NutritionStatsScreen> {
  int _selectedPeriod = 7; // дней
  final List<int> _periods = [7, 14, 30];
  final List<String> _periodLabels = ['7 дней', '2 недели', '30 дней'];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() {
    // TODO: Загрузка статистики за выбранный период
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Статистика питания'),
        actions: [
          PopupMenuButton<int>(
            onSelected: (period) {
              setState(() {
                _selectedPeriod = period;
              });
              _loadStats();
            },
            itemBuilder: (context) => _periods.map((period) {
              final index = _periods.indexOf(period);
              return PopupMenuItem(
                value: period,
                child: Row(
                  children: [
                    Icon(
                      _selectedPeriod == period 
                          ? Icons.radio_button_checked 
                          : Icons.radio_button_unchecked,
                      color: Color(AppConstants.primaryColor),
                    ),
                    SizedBox(width: 8),
                    Text(_periodLabels[index]),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
      body: Consumer<FoodTrackingProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Период
                _buildPeriodHeader(),
                SizedBox(height: 24),
                
                // Средние показатели
                _buildAverageStats(),
                SizedBox(height: 24),
                
                // График калорий (заглушка)
                _buildCaloriesChart(),
                SizedBox(height: 24),
                
                // Распределение БЖУ
                _buildMacroDistribution(),
                SizedBox(height: 24),
                
                // Популярные продукты
                _buildPopularProducts(),
                SizedBox(height: 24),
                
                // Статистика по приемам пищи
                _buildMealTypeStats(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodHeader() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.analytics,
              color: Color(AppConstants.primaryColor),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Анализ за ${_periodLabels[_periods.indexOf(_selectedPeriod)]}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Статистика вашего питания',
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAverageStats() {
    // Моковые данные для демонстрации
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Средние показатели в день',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Калории',
                    '1,847',
                    'ккал',
                    Colors.red,
                    Icons.local_fire_department,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Белки',
                    '89',
                    'г',
                    Colors.blue,
                    Icons.fitness_center,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Жиры',
                    '67',
                    'г',
                    Colors.orange,
                    Icons.opacity,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Углеводы',
                    '203',
                    'г',
                    Colors.green,
                    Icons.grass,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, String unit, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              SizedBox(width: 2),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCaloriesChart() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'График калорий',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Container(
              height: 200,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.show_chart,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 16),
                    Text(
                      'График будет доступен\nв следующем обновлении',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroDistribution() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Распределение БЖУ',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            _buildMacroBar('Белки', 25, Colors.blue),
            SizedBox(height: 8),
            _buildMacroBar('Жиры', 30, Colors.orange),
            SizedBox(height: 8),
            _buildMacroBar('Углеводы', 45, Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroBar(String label, int percentage, Color color) {
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 80,
              child: Text(
                label,
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: percentage / 100,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12),
            Text(
              '$percentage%',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPopularProducts() {
    // Моковые данные
    final popularProducts = [
      {'name': 'Куриная грудка', 'count': 12, 'calories': 1980},
      {'name': 'Рис белый', 'count': 8, 'calories': 1040},
      {'name': 'Брокколи', 'count': 6, 'calories': 204},
      {'name': 'Банан', 'count': 5, 'calories': 445},
    ];

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Популярные продукты',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            ...popularProducts.map((product) => Padding(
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
                    child: Text(
                      product['name'] as String,
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Text(
                    '${product['count']}x',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    '${product['calories']} ккал',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.orange[700],
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildMealTypeStats() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Статистика по приемам пищи',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            ...MealType.values.take(4).map((mealType) {
              // Моковые данные
              final calories = [420, 650, 580, 197][MealType.values.indexOf(mealType)];
              final percentage = (calories / 1847 * 100).round();
              
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: mealType.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        mealType.emoji,
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mealType.displayName,
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          Text(
                            '$percentage% от дневной нормы',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$calories ккал',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.orange[700],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}