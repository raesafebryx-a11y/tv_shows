import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';

class AuthService {
  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    return {};
  }

  static Map<String, dynamic> _userFromResponse(Map<String, dynamic> response) {
    final nestedData = _asMap(response['data']);
    final candidates = [
      response['user'],
      nestedData['user'],
      response['data'],
      response,
    ];

    for (final candidate in candidates) {
      final user = _asMap(candidate);
      if (user.containsKey('name') ||
          user.containsKey('email') ||
          user.containsKey('username') ||
          user.containsKey('full_name') ||
          user.containsKey('nama')) {
        return user;
      }
    }
    return {};
  }

  // Fungsi pembantu untuk menerjemahkan angka bulan ke nama bulan bahasa Indonesia
  static String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: {'email': email, 'password': password},
      );

      Map<String, dynamic> data = {};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map) {
          return {
            'success': false,
            'message': 'Respons server tidak valid (${response.statusCode})',
          };
        }
        data = _asMap(decoded);
      } catch (_) {
        return {
          'success': false,
          'message': 'Respons server tidak valid (${response.statusCode})',
        };
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final nestedData = _asMap(data['data']);
        final token =
            data['token'] ??
            data['access_token'] ??
            nestedData['token'] ??
            nestedData['access_token'] ??
            '';

        final userMap = _userFromResponse(data);
        userMap.putIfAbsent('email', () => email);

        // Membuat format waktu login terakhir (Contoh: 27 Nov 2026, 14:30)
        final now = DateTime.now();
        final formattedDate =
            "${now.day} ${_getMonthName(now.month)} ${now.year}, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token.toString());
        await prefs.setString('user', jsonEncode(userMap));
        await prefs.setString(
          'last_login_time',
          formattedDate,
        ); // Simpan waktu login

        return {'success': true, 'message': 'Login berhasil'};
      } else {
        final msg = data['message'] ?? data['error'] ?? 'Login gagal';
        return {'success': false, 'message': '$msg (${response.statusCode})'};
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server:\n$e',
      };
    }
  }

  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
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
        return {
          'success': false,
          'message': 'Respons server tidak valid (${response.statusCode})',
        };
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Registrasi berhasil! Silakan login.',
        };
      } else {
        if (data['errors'] != null) {
          final errors = data['errors'] as Map<String, dynamic>;
          final firstError = (errors.values.first as List).first.toString();
          return {'success': false, 'message': firstError};
        }
        return {
          'success': false,
          'message':
              '${data['message'] ?? 'Registrasi gagal'} (${response.statusCode})',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server:\n$e',
      };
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
    await prefs.remove(
      'last_login_time',
    ); // Hapus juga riwayat login saat keluar
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return token.isNotEmpty;
  }
}
