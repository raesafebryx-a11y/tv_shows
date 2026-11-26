import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tv_show.dart';

class ApiService {
  static const String _baseUrl = 'https://api.tvmaze.com';

  /// Ambil show berdasarkan halaman (25 item per page, mulai page 0)
  static Future<List<TvShow>> fetchShows({int page = 0}) async {
    final response =
        await http.get(Uri.parse('$_baseUrl/shows?page=$page'));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => TvShow.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat data dari TVmaze');
    }
  }

  /// Cari show berdasarkan kata kunci
  static Future<List<TvShow>> searchShows(String query) async {
    final response = await http.get(
        Uri.parse('$_baseUrl/search/shows?q=${Uri.encodeComponent(query)}'));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => TvShow.fromJson(e['show'])).toList();
    } else {
      throw Exception('Gagal mencari data');
    }
  }
}
