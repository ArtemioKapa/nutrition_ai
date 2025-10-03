import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/local_auth_service.dart'; // Добавляем импорт
import '../utils/constants.dart';
import 'dart:convert';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;

  User? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Сначала пробуем загрузить пользователя из локального хранилища
      _user = await LocalAuthService.getCurrentUser();
      final token = await LocalAuthService.getToken();
      
      if (_user != null && token != null) {
        _isAuthenticated = true;
        await ApiService.setToken(token);
      }
    } catch (e) {
      print('Error initializing auth: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Сначала пробуем локальную аутентификацию
      final result = await LocalAuthService.login(email, password);
      
      if (result['success']) {
        _user = result['user'];
        _isAuthenticated = true;
        
        await LocalAuthService.saveCurrentUser(_user!);
        await LocalAuthService.saveToken(result['access_token']);
        await ApiService.setToken(result['access_token']);

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        // Если локальная аутентификация не удалась, пробуем API
        try {
          final response = await ApiService.post('/auth/login', data: {
            'username': email,
            'password': password,
          });

          if (response.statusCode == 200) {
            final data = response.data;
            await ApiService.setToken(data['access_token']);
            
            _user = User.fromJson(data['user']);
            _isAuthenticated = true;

            await LocalAuthService.saveCurrentUser(_user!);
            await LocalAuthService.saveToken(data['access_token']);

            _isLoading = false;
            notifyListeners();
            return true;
          }
        } catch (e) {
          print('API login failed: $e');
        }
        
        // Показываем ошибку из локальной аутентификации
        print('Login error: ${result['error']}');
      }
    } catch (e) {
      print('Login error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(Map<String, dynamic> userData) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Сначала пробуем локальную регистрацию
      final result = await LocalAuthService.register(userData);
      
      if (result['success']) {
        _user = result['user'];
        _isAuthenticated = true;
        
        await LocalAuthService.saveCurrentUser(_user!);
        await LocalAuthService.saveToken(result['access_token']);
        await ApiService.setToken(result['access_token']);

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        // Если локальная регистрация не удалась, пробуем API
        try {
          final response = await ApiService.post('/auth/register', data: userData);

          if (response.statusCode == 200) {
            // После успешной регистрации через API входим
            final loginSuccess = await login(userData['email'], userData['password']);
            return loginSuccess;
          }
        } catch (e) {
          print('API register failed: $e');
        }
        
        // Показываем ошибку из локальной регистрации
        print('Register error: ${result['error']}');
      }
    } catch (e) {
      print('Register error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> updateProfile(Map<String, dynamic> updates) async {
    if (_user == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      // Создаем обновленного пользователя
      final updatedUser = _user!.copyWith(
        fullName: updates['full_name'] ?? _user!.fullName,
        age: updates['age'] ?? _user!.age,
        weight: updates['weight'] ?? _user!.weight,
        height: updates['height'] ?? _user!.height,
        gender: updates['gender'] ?? _user!.gender,
        goal: updates['goal'] ?? _user!.goal,
        activityLevel: updates['activity_level'] ?? _user!.activityLevel,
        city: updates['city'] ?? _user!.city,
        allergies: updates['allergies'] ?? _user!.allergies,
      );

      // Обновляем локально
      final success = await LocalAuthService.updateUser(updatedUser);
      
      if (success) {
        _user = updatedUser;
        notifyListeners();
        
        // Пробуем обновить на сервере (если доступен)
        try {
          await ApiService.put('/auth/profile', data: updates);
        } catch (e) {
          print('Failed to update profile on server: $e');
          // Не критично, локально уже обновили
        }
        
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Update profile error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _user = null;
    _isAuthenticated = false;
    
    await LocalAuthService.logout();
    await ApiService.clearToken();
    
    notifyListeners();
  }

  // Получение ошибки аутентификации
  String? _lastError;
  String? get lastError => _lastError;

  void clearError() {
    _lastError = null;
    notifyListeners();
  }
}