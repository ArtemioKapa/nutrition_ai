class AppConstants {
  // API
  static const String baseUrl = 'http://localhost:8000/api/v1';
  
  // Цвета
  static const primaryColor = 0xFF4CAF50;
  static const secondaryColor = 0xFF8BC34A;
  
  // Размеры
  static const double defaultPadding = 16.0;
  static const double borderRadius = 12.0;
  
  // Ключи для SharedPreferences
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
}

class AppStrings {
  static const String appName = 'NutritionAI';
  static const String welcome = 'Добро пожаловать!';
  static const String login = 'Войти';
  static const String register = 'Регистрация';
  static const String email = 'Email';
  static const String password = 'Пароль';
}