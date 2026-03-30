import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import 'api_client.dart';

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
  static const String _keyAccess = 'access_token';
  static const String _keyRefresh = 'refresh_token';

  final DatabaseHelper _dbHelper = DatabaseHelper();
  final ApiClient _api = ApiClient();

  // Token bilen giriş
  Future<Map<String, dynamic>?> login(String token) async {
    try {
      // Try backend login
      final resp = await _api.post('/api/auth/login', data: {'token': token});
      final data = Map<String, dynamic>.from(resp.data as Map);
      final user = {
        'id': data['id'],
        'name': data['name'],
        'token': token,
        'role': data['role'] == null ? null : 0, // role id unknown; keep null
        'role_name': data['role'],
        'phone': data['phone'],
        'avatar_path': data['avatar_path'],
      };

      // persist tokens
      final access = data['jwt'] as String?;
      final refresh = data['refresh'] as String?;
      if (access != null && refresh != null) {
        await TokenStorage.saveTokens(access: access, refresh: refresh);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_keyAccess, access);
        await prefs.setString(_keyRefresh, refresh);
      }

      // cache user locally
      await _dbHelper.insertOrReplace('users', {
        'id': user['id'],
        'name': user['name'],
        'token': token,
        'role': user['role'] ?? 0,
        'is_active': 1,
        'salary': data['salary'] ?? 0,
        'phone': data['phone'],
        'avatar_path': data['avatar_path'],
      });

      await _saveUserData(user);
      return user;
    } catch (e) {
      // Offline fallback: try local token
      try {
        final user = await _dbHelper.getUserByToken(token);
        if (user != null) {
          await _saveUserData(user);
          return user;
        }
      } catch (_) {}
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

    // Try remote me to refresh data
    try {
      final resp = await _api.get('/api/auth/me');
      final data = Map<String, dynamic>.from(resp.data as Map);
      final current = {
        'id': data['id'],
        'name': data['name'],
        'token': prefs.getString(_keyUserToken),
        'role': data['role'],
        'role_name': data['role'],
        'phone': data['phone'],
        'avatar_path': data['avatar_path'],
      };
      await _saveUserData(current);
      return current;
    } catch (_) {
      // fall back to cached
    }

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
      await _api.put('/api/auth/profile', data: {
        'name': name,
        'phone': phone,
        'avatar_path': avatarPath,
      });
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
      // cache locally too
      await _dbHelper.updateUser(id, {
        'name': name,
        'phone': phone,
        'avatar_path': avatarPath,
      });
      return true;
    } catch (e) {
      print('Profil täzelenende ýalňyşlyk: $e');
      return false;
    }
  }

  // Token çalyşmak (Parol çalyşmak)
  Future<bool> changeToken(int id, String oldToken, String newToken) async {
    try {
      await _api.put('/api/auth/profile', data: {
        'token': newToken,
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUserToken, newToken);
      await _dbHelper.updateUser(id, {'token': newToken});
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
    await TokenStorage.clear();
  }
}
