import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Контроллеры
  final _fullNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _cityController = TextEditingController();
  final _allergiesController = TextEditingController();
  
  String? _selectedGender;
  String? _selectedGoal;
  String? _selectedActivityLevel;

  final Map<String, String> _genderLabels = {
    'male': 'Мужской',
    'female': 'Женский',
  };

  final Map<String, String> _goals = {
    'lose_weight': 'Похудеть',
    'gain_weight': 'Набрать вес',
    'maintain_weight': 'Поддерживать вес',
    'build_muscle': 'Набрать мышечную массу',
  };

  final Map<String, String> _activityLevels = {
    'sedentary': 'Малоподвижный',
    'light': 'Легкая активность',
    'moderate': 'Умеренная активность',
    'active': 'Высокая активность',
    'very_active': 'Очень высокая активность',
  };

  @override
  void initState() {
    super.initState();
    _loadCurrentData();
  }

  void _loadCurrentData() {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _fullNameController.text = user.fullName ?? '';
      _ageController.text = user.age?.toString() ?? '';
      _weightController.text = user.weight?.toString() ?? '';
      _heightController.text = user.height?.toString() ?? '';
      _cityController.text = user.city ?? '';
      _allergiesController.text = user.allergies ?? '';
      _selectedGender = user.gender;
      _selectedGoal = user.goal;
      _selectedActivityLevel = user.activityLevel;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Редактировать профиль'),
        // Убираем кнопку сохранения из AppBar
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Основная информация
                    _buildSectionHeader('Основная информация', Icons.person),
                    SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _fullNameController,
                      decoration: InputDecoration(
                        labelText: 'Полное имя',
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Введите ваше имя';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _cityController,
                      decoration: InputDecoration(
                        labelText: 'Город',
                        prefixIcon: Icon(Icons.location_city),
                      ),
                    ),
                    
                    SizedBox(height: 24),
                    
                    // Физические параметры
                    _buildSectionHeader('Физические параметры', Icons.fitness_center),
                    SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Возраст',
                              prefixIcon: Icon(Icons.cake),
                              suffixText: 'лет',
                            ),
                            validator: (value) {
                              if (value != null && value.isNotEmpty) {
                                final age = int.tryParse(value);
                                if (age == null || age < 16 || age > 100) {
                                  return 'Введите корректный возраст';
                                }
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedGender,
                            decoration: InputDecoration(
                              labelText: 'Пол',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            items: _genderLabels.entries.map((entry) {
                              return DropdownMenuItem(
                                value: entry.key,
                                child: Text(entry.value),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedGender = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: 'Вес',
                              prefixIcon: Icon(Icons.monitor_weight),
                              suffixText: 'кг',
                            ),
                            validator: (value) {
                              if (value != null && value.isNotEmpty) {
                                final weight = double.tryParse(value);
                                if (weight == null || weight < 30 || weight > 300) {
                                  return 'Введите корректный вес';
                                }
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _heightController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Рост',
                              prefixIcon: Icon(Icons.height),
                              suffixText: 'см',
                            ),
                            validator: (value) {
                              if (value != null && value.isNotEmpty) {
                                final height = int.tryParse(value);
                                if (height == null || height < 120 || height > 250) {
                                  return 'Введите корректный рост';
                                }
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 24),
                    
                    // Цели
                    _buildSectionHeader('Цели и активность', Icons.flag),
                    SizedBox(height: 16),
                    
                    DropdownButtonFormField<String>(
                      value: _selectedGoal,
                      decoration: InputDecoration(
                        labelText: 'Цель',
                        prefixIcon: Icon(Icons.flag),
                      ),
                      items: _goals.entries.map((entry) {
                        return DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedGoal = value;
                        });
                      },
                    ),
                    SizedBox(height: 16),
                    
                    DropdownButtonFormField<String>(
                      value: _selectedActivityLevel,
                      decoration: InputDecoration(
                        labelText: 'Уровень активности',
                        prefixIcon: Icon(Icons.fitness_center),
                      ),
                      items: _activityLevels.entries.map((entry) {
                        return DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedActivityLevel = value;
                        });
                      },
                    ),
                    
                    SizedBox(height: 24),
                    
                    // Предпочтения
                    _buildSectionHeader('Предпочтения', Icons.restaurant),
                    SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _allergiesController,
                      decoration: InputDecoration(
                        labelText: 'Аллергии и ограничения',
                        prefixIcon: Icon(Icons.warning),
                        hintText: 'Например: лактоза, глютен, орехи',
                      ),
                      maxLines: 3,
                    ),
                    
                    SizedBox(height: 100), // Отступ для кнопки
                  ],
                ),
              ),
            ),
          ),
          
          // Фиксированная кнопка сохранения внизу
          Container(
            padding: EdgeInsets.all(AppConstants.defaultPadding),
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
            child: Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                return SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: authProvider.isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(AppConstants.primaryColor),
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: Color(AppConstants.primaryColor).withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: authProvider.isLoading
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(Colors.white),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Сохранение...',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save, size: 24),
                              SizedBox(width: 8),
                              Text(
                                'Сохранить изменения',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Color(AppConstants.primaryColor).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Color(AppConstants.primaryColor), size: 20),
        ),
        SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(AppConstants.primaryColor),
          ),
        ),
      ],
    );
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final updates = {
        'full_name': _fullNameController.text.trim(),
        'age': _ageController.text.isNotEmpty ? int.tryParse(_ageController.text) : null,
        'weight': _weightController.text.isNotEmpty ? double.tryParse(_weightController.text) : null,
        'height': _heightController.text.isNotEmpty ? int.tryParse(_heightController.text) : null,
        'gender': _selectedGender,
        'goal': _selectedGoal,
        'activity_level': _selectedActivityLevel,
        'city': _cityController.text.trim().isNotEmpty ? _cityController.text.trim() : null,
        'allergies': _allergiesController.text.trim().isNotEmpty ? _allergiesController.text.trim() : null,
      };

      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.updateProfile(updates);

      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Профиль успешно обновлен'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white),
                SizedBox(width: 8),
                Text('Ошибка при обновлении профиля'),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _cityController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }
}