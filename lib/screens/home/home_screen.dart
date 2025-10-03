import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/meal_plan_provider.dart';
import '../../utils/constants.dart';
import '../meal_plan/meal_plan_screen.dart';
import '../profile/profile_screen.dart';
import '../food_tracking/food_diary_screen.dart';
import '../stores/stores_list_screen.dart'; 
import '../stores/price_comparison_screen.dart';// Добавляем импорт

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    HomeTab(),
    MealPlanScreen(),
    FoodDiaryScreen(),
    StoresListScreen(), // Заменяем ProfileScreen на StoresListScreen
    ProfileScreen(),    // Перемещаем ProfileScreen на 5-ю позицию
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed, // Для 5 вкладок
        selectedItemColor: Color(AppConstants.primaryColor),
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Главная',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Рацион',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Дневник',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store), // Добавляем вкладку магазинов
            label: 'Магазины',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}

// Обновляем HomeTab для добавления быстрого доступа к магазинам
class HomeTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.appName),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              // TODO: Уведомления
            },
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.user;
          
          return SingleChildScrollView(
            padding: EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Приветствие
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Color(AppConstants.primaryColor),
                          child: Text(
                            (user?.fullName?.isNotEmpty == true 
                                ? user!.fullName![0].toUpperCase()
                                : user?.email[0].toUpperCase()) ?? 'U',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Привет, ${user?.fullName ?? 'Пользователь'}!',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Готовы к здоровому питанию?',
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
                ),
                SizedBox(height: 24),
                
                // Быстрые действия
                Text(
                  'Быстрые действия',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.auto_awesome,
                        title: 'Сгенерировать рацион',
                        subtitle: 'ИИ подберет идеальное меню',
                        onTap: () {
                          final user = authProvider.user;
                          if (user != null) {
                            context.read<MealPlanProvider>().generateMealPlan(
                              user: user,
                              preferences: {},
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('ИИ генерирует ваш персональный рацион...'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.add_circle,
                        title: 'Добавить еду',
                        subtitle: 'Записать прием пищи',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FoodDiaryScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                
                Row(
  children: [
    Expanded(
      child: _buildQuickActionCard(
        icon: Icons.store,
        title: 'Найти магазины',
        subtitle: 'Ближайшие супермаркеты',
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StoresListScreen(),
            ),
          );
        },
      ),
    ),
    SizedBox(width: 16),
    Expanded(
      child: _buildQuickActionCard(
        icon: Icons.compare_arrows,
        title: 'Сравнить цены',
        subtitle: 'Найти лучшие предложения',
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PriceComparisonScreen(),
            ),
          );
        },
      ),
    ),
  ],
),
                
                SizedBox(height: 24),
                
                // Подписка
                if (!user!.subscriptionActive)
                  Card(
                    color: Colors.orange[50],
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Icon(Icons.star, color: Colors.orange, size: 32),
                          SizedBox(height: 8),
                          Text(
                            'Получите премиум доступ',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange[800],
                            ),
                          ),
                          Text(
                            'Безлимитная генерация рационов, персональные рекомендации и многое другое',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.orange[700]),
                          ),
                          SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              // TODO: Переход к подпискам
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Подписки скоро будут доступны')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                            ),
                            child: Text('Узнать больше'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: Color(AppConstants.primaryColor),
              ),
              SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}