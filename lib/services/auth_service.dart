import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // Kirim sebagai form-urlencoded (lebih kompatibel dengan Laravel Sanctum/Passport)
      final response = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: {
          'email': email,
          'password': password,
        },
      );

      // Debug: tampilkan response body jika gagal
      Map<String, dynamic> data = {};
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        return {'success': false, 'message': 'Respons server tidak valid (${response.statusCode})'};
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Tangkap token dari berbagai format response Laravel
        final token = data['token'] ??
            data['access_token'] ??
            data['data']?['token'] ??
            data['data']?['access_token'] ??
            '';
        final user = data['user'] ?? data['data']?['user'] ?? {};
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token.toString());
        await prefs.setString('user', jsonEncode(user));
        return {'success': true, 'message': 'Login berhasil'};
      } else {
        // Tampilkan pesan error beserta status code agar mudah debug
        final msg = data['message'] ?? data['error'] ?? 'Login gagal';
        return {
          'success': false,
          'message': '$msg (${response.statusCode})',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server:\n$e'};
    }
  }

  static Future<Map<String, dynamic>> register(
      String name, String email, String password, String passwordConfirmation) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.register),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      Map<String, dynamic> data = {};
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        return {'success': false, 'message': 'Respons server tidak valid (${response.statusCode})'};
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'Registrasi berhasil! Silakan login.'};
      } else {
        if (data['errors'] != null) {
          final errors = data['errors'] as Map<String, dynamic>;
          final firstError = (errors.values.first as List).first.toString();
          return {'success': false, 'message': firstError};
        }
        return {
          'success': false,
          'message': '${data['message'] ?? 'Registrasi gagal'} (${response.statusCode})',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server:\n$e'};
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    try {
      await http.post(
        Uri.parse(ApiConstants.logout),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
    } catch (_) {}
    await prefs.remove('token');
    await prefs.remove('user');
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return token.isNotEmpty;
  }
}

