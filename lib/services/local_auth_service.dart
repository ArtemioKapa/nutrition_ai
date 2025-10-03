import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import '../models/user.dart';

class LocalAuthService {
  static const String _usersKey = 'registered_users';
  static const String _currentUserKey = 'current_user';
  static const String _tokenKey = 'auth_token';

  // Регистрация пользователя локально
  static Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Получаем существующих пользователей
      final usersJson = prefs.getString(_usersKey) ?? '[]';
      final List<dynamic> users = json.decode(usersJson);
      
      // Проверяем, существует ли пользователь с таким email
      final existingUser = users.firstWhere(
        (user) => user['email'] == userData['email'],
        orElse: () => null,
      );
      
      if (existingUser != null) {
        return {
          'success': false,
          'error': 'Пользователь с таким email уже существует'
        };
      }
      
      // Создаем нового пользователя
      final newUser = {
        'id': users.length + 1,
        'email': userData['email'],
        'password_hash': _hashPassword(userData['password']),
        'full_name': userData['full_name'],
        'age': userData['age'],
        'weight': userData['weight'],
        'height': userData['height'],
        'gender': userData['gender'],
        'goal': userData['goal'],
        'activity_level': userData['activity_level'],
        'city': userData['city'],
        'allergies': userData['allergies'],
        'dietary_restrictions': userData['dietary_restrictions'],
        'subscription_active': false,
        'created_at': DateTime.now().toIso8601String(),
      };
      
      // Добавляем пользователя в список
      users.add(newUser);
      
      // Сохраняем обновленный список
      await prefs.setString(_usersKey, json.encode(users));
      
      // Создаем объект User (без пароля)
      final userObject = User(
        id: newUser['id'],
        email: newUser['email'],
        fullName: newUser['full_name'],
        age: newUser['age'],
        weight: newUser['weight']?.toDouble(),
        height: newUser['height'],
        gender: newUser['gender'],
        goal: newUser['goal'],
        activityLevel: newUser['activity_level'],
        city: newUser['city'],
        allergies: newUser['allergies'],
        subscriptionActive: newUser['subscription_active'] ?? false,
      );
      
      return {
        'success': true,
        'user': userObject,
        'access_token': _generateToken(newUser['email'])
      };
      
    } catch (e) {
      return {
        'success': false,
        'error': 'Ошибка при регистрации: $e'
      };
    }
  }

  // Вход пользователя
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Получаем пользователей
      final usersJson = prefs.getString(_usersKey) ?? '[]';
      final List<dynamic> users = json.decode(usersJson);
      
      // Ищем пользователя
      final userData = users.firstWhere(
        (user) => user['email'] == email,
        orElse: () => null,
      );
      
      if (userData == null) {
        return {
          'success': false,
          'error': 'Пользователь не найден'
        };
      }
      
      // Проверяем пароль
      if (!_verifyPassword(password, userData['password_hash'])) {
        return {
          'success': false,
          'error': 'Неверный пароль'
        };
      }
      
      // Создаем объект User
      final userObject = User(
        id: userData['id'],
        email: userData['email'],
        fullName: userData['full_name'],
        age: userData['age'],
        weight: userData['weight']?.toDouble(),
        height: userData['height'],
        gender: userData['gender'],
        goal: userData['goal'],
        activityLevel: userData['activity_level'],
        city: userData['city'],
        allergies: userData['allergies'],
        subscriptionActive: userData['subscription_active'] ?? false,
      );
      
      return {
        'success': true,
        'user': userObject,
        'access_token': _generateToken(userData['email'])
      };
      
    } catch (e) {
      return {
        'success': false,
        'error': 'Ошибка при входе: $e'
      };
    }
  }

  // Получение текущего пользователя
  static Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_currentUserKey);
      
      if (userJson != null) {
        final userData = json.decode(userJson);
        return User.fromJson(userData);
      }
      
      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  // Сохранение текущего пользователя
  static Future<void> saveCurrentUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, json.encode(user.toJson()));
    } catch (e) {
      print('Error saving current user: $e');
    }
  }

  // Сохранение токена
  static Future<void> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
    } catch (e) {
      print('Error saving token: $e');
    }
  }

  // Получение токена
  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    } catch (e) {
      print('Error getting token: $e');
      return null;
    }
  }

  // Выход из системы
  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentUserKey);
      await prefs.remove(_tokenKey);
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  // Обновление данных пользователя
  static Future<bool> updateUser(User updatedUser) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Обновляем в списке пользователей
      final usersJson = prefs.getString(_usersKey) ?? '[]';
      final List<dynamic> users = json.decode(usersJson);
      
      final userIndex = users.indexWhere((user) => user['id'] == updatedUser.id);
      if (userIndex != -1) {
        users[userIndex] = {
          ...users[userIndex],
          'full_name': updatedUser.fullName,
          'age': updatedUser.age,
          'weight': updatedUser.weight,
          'height': updatedUser.height,
          'gender': updatedUser.gender,
          'goal': updatedUser.goal,
          'activity_level': updatedUser.activityLevel,
          'city': updatedUser.city,
          'allergies': updatedUser.allergies,
        };
        
        await prefs.setString(_usersKey, json.encode(users));
        await saveCurrentUser(updatedUser);
        return true;
      }
      
      return false;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  // Приватные методы
  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static bool _verifyPassword(String password, String hash) {
    return _hashPassword(password) == hash;
  }

  static String _generateToken(String email) {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final data = '$email:$timestamp';
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}