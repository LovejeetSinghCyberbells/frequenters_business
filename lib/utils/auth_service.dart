import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _businessIdKey = 'business_id';
  static const String _userIdKey = 'user_id';
  static const String _userKey = 'user';
  static const String _isLoginKey = 'isLogin';

  // Save auth token and business ID
  static Future<void> saveAuthData(String token, dynamic businessId,
      String userId, Map<String, dynamic> user, bool isLogin) async {
    final prefs = await SharedPreferences.getInstance();
    final int? id = businessId is int
        ? businessId
        : int.tryParse(businessId.toString());

    await prefs.setString(_tokenKey, token);
    if (id != null) await prefs.setInt(_businessIdKey, id);
    await prefs.setString(_userIdKey, userId);
    await prefs.setBool(_isLoginKey, isLogin);
    await prefs.setString(_userKey, jsonEncode(user));
  }

  static Future<Map<String, dynamic>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();

    // Safely get business_id whether stored as int or string
    int? businessId;
    try {
      businessId = prefs.getInt(_businessIdKey);
    } catch (_) {
      final raw = prefs.getString(_businessIdKey);
      businessId = int.tryParse(raw ?? '');
    }

    return {
      _tokenKey: prefs.getString(_tokenKey),
      _businessIdKey: businessId,
      _userIdKey: prefs.getString(_userIdKey),
      _isLoginKey: prefs.getBool(_isLoginKey),
      _userKey: prefs.getString(_userKey),
    };
  }

  // Get auth token
  static Future<String?> getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Get business ID
  static Future<int?> getBusinessId() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      int? businessId;
      try {
        businessId = prefs.getInt(_businessIdKey);
      } catch (_) {
        final raw = prefs.getString(_businessIdKey);
        businessId = int.tryParse(raw ?? '');
      }

      return businessId;
    } catch (e) {
      debugPrint('Error getting business ID: $e');
      return null;
    }
  }

  // Clear auth data on logout
  static Future<void> clearAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_businessIdKey);
      await prefs.remove(_userIdKey);
      await prefs.remove(_isLoginKey);
      await prefs.remove(_userKey);
    } catch (e) {
      debugPrint('Error clearing auth data: $e');
    }
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getAuthToken();
    final isLogin =
        await getUserData().then((data) => data[_isLoginKey] ?? false);
    return token != null && token.isNotEmpty && isLogin;
  }

  static Future<void> saveBusinessId(dynamic businessId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? id = businessId is int
          ? businessId
          : int.tryParse(businessId.toString());
      if (id != null) {
        await prefs.setInt(_businessIdKey, id);
        debugPrint('Business ID saved: $id');
      } else {
        debugPrint('Invalid business ID: $businessId');
      }
    } catch (e) {
      debugPrint('Error saving business ID: $e');
    }
  }
}