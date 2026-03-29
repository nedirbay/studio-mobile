import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserId = 'user_id';
  static const String _keyUserName = 'user_name';
  static const String _keyUserToken = 'user_token';
  static const String _keyUserRole = 'user_role';
  static const String _keyUserRoleName = 'user_role_name';

  static const String _keyUserPhone = 'user_phone';
  static const String _keyUserAvatar = 'user_avatar';

  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Token bilen giriş
  Future<Map<String, dynamic>?> login(String token) async {
    try {
      // Database-den ulanyjyny token bilen almak
      final user = await _dbHelper.getUserByToken(token);

      if (user != null) {
        // Ulanyjynyň maglumatlaryny ýatda saklamak
        await _saveUserData(user);
        return user;
      }
      return null;
    } catch (e) {
      print('Login ýalňyşlygy: $e');
      return null;
    }
  }

  // Ulanyjynyň maglumatlaryny SharedPreferences-e ýazmak
  Future<void> _saveUserData(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setInt(_keyUserId, user['id']);
    await prefs.setString(_keyUserName, user['name']);
    await prefs.setString(_keyUserToken, user['token']);
    await prefs.setInt(_keyUserRole, user['role']);
    await prefs.setString(_keyUserRoleName, user['role_name'] ?? '');
    if (user['phone'] != null) {
      await prefs.setString(_keyUserPhone, user['phone']);
    }
    if (user['avatar_path'] != null) {
      await prefs.setString(_keyUserAvatar, user['avatar_path']);
    }
  }

  // Ulanyjy giriş edenmi?
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Häzirki ulanyjynyň maglumatlaryny almak
  Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();

    final isLogged = prefs.getBool(_keyIsLoggedIn) ?? false;
    if (!isLogged) return null;

    return {
      'id': prefs.getInt(_keyUserId),
      'name': prefs.getString(_keyUserName),
      'token': prefs.getString(_keyUserToken),
      'role': prefs.getInt(_keyUserRole),
      'role_name': prefs.getString(_keyUserRoleName),
      'phone': prefs.getString(_keyUserPhone),
      'avatar_path': prefs.getString(_keyUserAvatar),
    };
  }

  // Ulanyjy adyny almak
  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  // Ulanyjy rol adyny almak
  Future<String?> getUserRoleName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserRoleName);
  }

  // Profil maglumatlaryny täzelemek
  Future<bool> updateUserProfile(
    int id,
    String name,
    String? phone,
    String? avatarPath,
  ) async {
    try {
      final user = await _dbHelper.getUser(id);
      if (user == null) return false;

      final updatedUser = Map<String, dynamic>.from(user);
      updatedUser['name'] = name;
      updatedUser['phone'] = phone;
      updatedUser['avatar_path'] = avatarPath;

      // Database täzelemek
      await _dbHelper.updateUser(id, updatedUser);

      // SharedPreferences täzelemek
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUserName, name);
      if (phone != null) {
        await prefs.setString(_keyUserPhone, phone);
      } else {
        await prefs.remove(_keyUserPhone);
      }
      if (avatarPath != null) {
        await prefs.setString(_keyUserAvatar, avatarPath);
      } else {
        await prefs.remove(_keyUserAvatar);
      }

      return true;
    } catch (e) {
      print('Profil täzelenende ýalňyşlyk: $e');
      return false;
    }
  }

  // Token çalyşmak (Parol çalyşmak)
  Future<bool> changeToken(int id, String oldToken, String newToken) async {
    try {
      final user = await _dbHelper.getUser(id);
      if (user == null) return false;

      // Köne tokeni barlamak
      if (user['token'] != oldToken) return false;

      final updatedUser = Map<String, dynamic>.from(user);
      updatedUser['token'] = newToken;

      // Database täzelemek
      await _dbHelper.updateUser(id, updatedUser);

      // SharedPreferences täzelemek
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUserToken, newToken);

      return true;
    } catch (e) {
      print('Token çalşylanda ýalňyşlyk: $e');
      return false;
    }
  }

  // Çykyş
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
