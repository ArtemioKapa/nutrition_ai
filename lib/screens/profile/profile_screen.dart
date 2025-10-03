import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Профиль'),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.user;
          
          if (user == null) {
            return Center(child: Text('Пользователь не найден'));
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              children: [
                // Аватар и основная информация
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Color(AppConstants.primaryColor),
                          child: Text(
                            (user.fullName?.isNotEmpty == true 
                                ? user.fullName![0].toUpperCase()
                                : user.email[0].toUpperCase()),
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          user.fullName ?? 'Пользователь',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          user.email,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 16),
                        if (user.subscriptionActive)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.star, color: Colors.white, size: 16),
                                SizedBox(width: 4),
                                Text(
                                  'Premium',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(height: 16),
                
                // Физические параметры
                _buildInfoCard(
                  title: 'Физические параметры',
                  icon: Icons.fitness_center,
                  children: [
                    _buildInfoRow('Возраст', '${user.age ?? 'Не указан'} лет'),
                    _buildInfoRow('Рост', '${user.height ?? 'Не указан'} см'),
                    _buildInfoRow('Вес', '${user.weight ?? 'Не указан'} кг'),
                    _buildInfoRow('Пол', _translateGender(user.gender)),
                  ],
                ),
                
                SizedBox(height: 16),
                
                // Цели и активность
                _buildInfoCard(
                  title: 'Цели и активность',
                  icon: Icons.flag,
                  children: [
                    _buildInfoRow('Цель', _translateGoal(user.goal)),
                    _buildInfoRow('Активность', _translateActivityLevel(user.activityLevel)),
                  ],
                ),
                
                SizedBox(height: 16),
                
                // Предпочтения
                _buildInfoCard(
                  title: 'Предпочтения',
                  icon: Icons.restaurant,
                  children: [
                    _buildInfoRow('Город', user.city ?? 'Не указан'),
                    _buildInfoRow('Аллергии', user.allergies ?? 'Нет'),
                  ],
                ),
                
                SizedBox(height: 24),
                
                // Кнопки действий
                _buildActionButtons(context, authProvider),
                
                SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Color(AppConstants.primaryColor)),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, AuthProvider authProvider) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfileScreen(),
                ),
              );
            },
            icon: Icon(Icons.edit),
            label: Text('Редактировать профиль'),
          ),
        ),
        SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              // TODO: Экспорт данных
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Экспорт данных - в разработке')),
              );
            },
            icon: Icon(Icons.download),
            label: Text('Экспорт данных'),
          ),
        ),
        SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _showLogoutDialog(context, authProvider),
            icon: Icon(Icons.logout, color: Colors.red),
            label: Text('Выйти из аккаунта', style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Выход из аккаунта'),
        content: Text('Вы уверены, что хотите выйти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              authProvider.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Выйти'),
          ),
        ],
      ),
    );
  }

  String _translateGender(String? gender) {
    switch (gender) {
      case 'male':
        return 'Мужской';
      case 'female':
        return 'Женский';
      default:
        return 'Не указан';
    }
  }

  String _translateGoal(String? goal) {
    switch (goal) {
      case 'lose_weight':
        return 'Похудение';
      case 'gain_weight':
        return 'Набор веса';
      case 'maintain_weight':
        return 'Поддержание веса';
      case 'build_muscle':
        return 'Набор мышечной массы';
      default:
        return 'Не указана';
    }
  }

  String _translateActivityLevel(String? level) {
    switch (level) {
      case 'sedentary':
        return 'Малоподвижный';
      case 'light':
        return 'Легкая активность';
      case 'moderate':
        return 'Умеренная активность';
      case 'active':
        return 'Высокая активность';
      case 'very_active':
        return 'Очень высокая активность';
      default:
        return 'Не указан';
    }
  }
}