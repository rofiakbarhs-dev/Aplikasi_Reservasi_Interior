import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class SessionService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> saveUser({
    required String id,
    required String nama,
    required String email,
    required String role, // 'pelanggan' atau 'admin'
  }) async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(AppConstants.keyUserId, id);
    await _prefs!.setString(AppConstants.keyUserName, nama);
    await _prefs!.setString(AppConstants.keyUserEmail, email);
    await _prefs!.setString(AppConstants.keyUserRole, role);
    await _prefs!.setBool(AppConstants.keyIsLoggedIn, true);
  }

  static Future<void> clearSession() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.clear();
  }

  static Future<bool> isLoggedIn() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  static Future<String?> getUserId() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!.getString(AppConstants.keyUserId);
  }

  static Future<String?> getUserName() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!.getString(AppConstants.keyUserName);
  }

  static Future<String?> getUserEmail() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!.getString(AppConstants.keyUserEmail);
  }

  static Future<String?> getUserRole() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!.getString(AppConstants.keyUserRole);
  }

  static Future<bool> isAdmin() async {
    final role = await getUserRole();
    return role == 'admin';
  }
}
