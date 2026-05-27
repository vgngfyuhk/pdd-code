import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/patient_case.dart';

class StorageService {
  static const _usersKey = 'users';
  static const _loginKey = 'logged_in';
  static const _casesKey = 'cases';

  // ── REGISTER USER ──────────────────────────────────────────
  static Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey) ?? '[]';
    final users = List<Map<String, dynamic>>.from(
      (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e)),
    );
    if (users.any((u) => u['email'] == email.trim().toLowerCase())) {
      return false;
    }
    users.add({
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
    });
    await prefs.setString(_usersKey, jsonEncode(users));
    return true;
  }

  // ── LOGIN USER ─────────────────────────────────────────────
  // Fixed: trims whitespace, lowercases email properly
  static Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey) ?? '[]';

    // Debug: print all stored users (remove in production)
    // print('Stored users: $raw');

    final users = List<Map<String, dynamic>>.from(
      (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e)),
    );

    final cleanEmail = email.trim().toLowerCase();
    final cleanPass  = password.trim();

    try {
      final u = users.firstWhere(
        (u) =>
            (u['email'] as String).trim().toLowerCase() == cleanEmail &&
            (u['password'] as String).trim() == cleanPass,
      );
      // Save logged in user to persistent storage
      await prefs.setString(_loginKey, jsonEncode(u));
      return u['name'] as String;
    } catch (_) {
      return null;
    }
  }

  // ── GET CURRENT USER NAME ──────────────────────────────────
  static Future<String?> getCurrentUserName() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_loginKey);
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      return data['name'] as String?;
    } catch (_) {
      return null;
    }
  }

  // ── GET CURRENT USER EMAIL ─────────────────────────────────
  static Future<String?> getCurrentUserEmail() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_loginKey);
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      return data['email'] as String?;
    } catch (_) {
      return null;
    }
  }

  // ── GET CURRENT USER SPEC ──────────────────────────────────
  static Future<String?> getCurrentUserSpec() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_loginKey);
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      return data['spec'] as String?;
    } catch (_) {
      return null;
    }
  }

  // ── CHECK IF LOGGED IN ─────────────────────────────────────
  static Future<bool> isLoggedIn() async {
    final p = await SharedPreferences.getInstance();
    return p.containsKey(_loginKey);
  }

  // ── LOGOUT ─────────────────────────────────────────────────
  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_loginKey);
    // Note: does NOT remove _usersKey — users stay registered
  }

  // ── SAVE CASE ──────────────────────────────────────────────
  static Future<void> saveCase(PatientCase c) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_casesKey) ?? '[]';
    final list = List<dynamic>.from(jsonDecode(raw));
    list.insert(0, c.toJson());
    await p.setString(_casesKey, jsonEncode(list));
  }

  // ── LOAD ALL CASES ─────────────────────────────────────────
  static Future<List<PatientCase>> loadAllCases() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_casesKey) ?? '[]';
    return List<dynamic>.from(jsonDecode(raw))
        .map((e) => PatientCase.fromJson(
              Map<String, dynamic>.from(e)))
        .toList();
  }

  // ── DELETE CASE ────────────────────────────────────────────
  static Future<void> deleteCase(String id) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_casesKey) ?? '[]';
    final list = List<dynamic>.from(jsonDecode(raw));
    list.removeWhere(
        (e) => (e as Map<String, dynamic>)['id'] == id);
    await p.setString(_casesKey, jsonEncode(list));
  }

  // ── CLEAR ALL CASES ────────────────────────────────────────
  static Future<void> clearAllCases() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_casesKey);
  }

  // ── GET ALL USERS (for password reset verification) ────────
  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey) ?? '[]';
    return List<Map<String, dynamic>>.from(
      (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e)),
    );
  }

  // ── UPDATE PASSWORD (forgot password flow) ─────────────────
  static Future<bool> updatePassword({
    required String email,
    required String newPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey) ?? '[]';
    final users = List<Map<String, dynamic>>.from(
      (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e)),
    );
    final cleanEmail = email.trim().toLowerCase();
    bool found = false;
    for (int i = 0; i < users.length; i++) {
      if ((users[i]['email'] as String).trim().toLowerCase() == cleanEmail) {
        users[i] = {...users[i], 'password': newPassword.trim()};
        found = true;
        break;
      }
    }
    if (found) {
      await prefs.setString(_usersKey, jsonEncode(users));
    }
    return found;
  }
}