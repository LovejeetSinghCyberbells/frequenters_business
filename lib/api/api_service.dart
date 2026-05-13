import 'package:business_app/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  // static const String baseUrl = 'https://dev.frequenters.com/api';

  // static const String baseUrl = 'https://6b3d-182-75-59-122.ngrok-free.app/api';

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    debugPrint('Login response status: ${response.statusCode}',
        wrapWidth: 1024);
    debugPrint('Login response body: ${response.body}', wrapWidth: 1024);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Login failed: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> fetchBusinessId(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/business'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('Fetch business_id response status: ${response.statusCode}');
    print('Fetch business_id response body: ${response.body}');

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch business ID: ${response.body}');
    }
  }
}


//