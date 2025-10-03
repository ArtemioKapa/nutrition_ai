import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  final _allergiesController = TextEditingController();
  final _cityController = TextEditingController();
  
  // Контроллеры для полей
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  
  // Состояние формы
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _selectedGender;
  String? _selectedGoal;
  String? _selectedActivityLevel;
  int _currentStep = 0;

  final List<String> _genders = ['male', 'female'];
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Регистрация'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Color(AppConstants.primaryColor),
      ),
      body: Column(
        children: [
          // Индикатор прогресса
          LinearProgressIndicator(
            value: (_currentStep + 1) / 3,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(Color(AppConstants.primaryColor)),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentStep = index;
                });
              },
              children: [
                _buildAccountStep(),
                _buildPersonalInfoStep(),
                _buildGoalsStep(),
              ],
            ),
          ),
          // Кнопки навигации
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildAccountStep() {
    return Padding(
      padding: EdgeInsets.all(AppConstants.defaultPadding),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Создание аккаунта',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Шаг 1 из 3',
              style: TextStyle(color: Colors.grey[600]),
            ),
            SizedBox(height: 32),
            TextFormField(
              controller: _fullNameController,
              decoration: InputDecoration(
                labelText: 'Полное имя',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введите ваше имя';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: AppStrings.email,
                prefixIcon: Icon(Icons.email),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введите email';
                }
                if (!value.contains('@')) {
                  return 'Введите корректный email';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: AppStrings.password,
                prefixIcon: Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введите пароль';
                }
                if (value.length < 6) {
                  return 'Пароль должен быть не менее 6 символов';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              decoration: InputDecoration(
                labelText: 'Подтвердите пароль',
                prefixIcon: Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Подтвердите пароль';
                }
                if (value != _passwordController.text) {
                  return 'Пароли не совпадают';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoStep() {
    return Padding(
      padding: EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Личная информация',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Шаг 2 из 3',
            style: TextStyle(color: Colors.grey[600]),
          ),
          SizedBox(height: 32),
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
                  items: _genders.map((gender) {
                    return DropdownMenuItem(
                      value: gender,
                      child: Text(_genderLabels[gender]!),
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
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
TextFormField(
  controller: _cityController,
  decoration: InputDecoration(
    labelText: 'Город',
    prefixIcon: Icon(Icons.location_city),
  ),
),
SizedBox(height: 16),
TextFormField(
  controller: _allergiesController,
  decoration: InputDecoration(
    labelText: 'Аллергии и ограничения',
    prefixIcon: Icon(Icons.warning),
    hintText: 'Например: лактоза, глютен, орехи',
  ),
  maxLines: 2,
),
        ],  
      ),
    );
  }

  Widget _buildGoalsStep() {
    return Padding(
      padding: EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Ваши цели',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Шаг 3 из 3',
            style: TextStyle(color: Colors.grey[600]),
          ),
          SizedBox(height: 32),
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
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            child: Column(
              children: [
                Icon(Icons.psychology, color: Colors.blue, size: 32),
                SizedBox(height: 8),
                Text(
                  'ИИ-ассистент',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                Text(
                  'Наш ИИ составит персональный рацион на основе ваших данных и найдет продукты в ближайших магазинах',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.blue[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: EdgeInsets.all(AppConstants.defaultPadding),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  _pageController.previousPage(
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                child: Text('Назад'),
              ),
            ),
          if (_currentStep > 0) SizedBox(width: 16),
          Expanded(
            child: Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                return ElevatedButton(
                  onPressed: authProvider.isLoading ? null : _handleNextButton,
                  child: authProvider.isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(_currentStep == 2 ? 'Зарегистрироваться' : 'Далее'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _handleNextButton() {
    if (_currentStep < 2) {
      // Валидация текущего шага
      bool isValid = false;
      
      switch (_currentStep) {
        case 0:
          isValid = _formKey.currentState?.validate() ?? false;
          break;
        case 1:
          // Базовая валидация для личной информации
          isValid = true;
          break;
        case 2:
          isValid = true;
          break;
      }

      if (isValid) {
        _pageController.nextPage(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    } else {
      // Регистрация
      _register();
    }
  }

  Future<void> _register() async {
    final userData = {
  'email': _emailController.text.trim(),
  'password': _passwordController.text,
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
    final success = await authProvider.register(userData);

    if (success) {
      Navigator.of(context).pop(); // Возвращаемся к главному экрану
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка регистрации. Попробуйте еще раз.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _pageController.dispose();
    _allergiesController.dispose();
_cityController.dispose();
    super.dispose();
  }
}