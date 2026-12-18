import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/post.dart';

class ApiService {
  static const String _baseUrl =
      'https://jsonplaceholder.typicode.com';

  static const Duration _timeout = Duration(seconds: 10);

  // Mengambil daftar post dari API (GET).
  Future<List<Post>> fetchPosts() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/posts'),
            headers: {
              'Accept': 'application/json',
            },
          )
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP ${response.statusCode}: gagal mengambil data.',
        );
      }

      final data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (data is! List) {
        throw const FormatException(
          'Format data postingan tidak valid.',
        );
      }

      return data.map((item) {
        if (item is! Map) {
          throw const FormatException(
            'Format item postingan tidak valid.',
          );
        }

        return Post.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();

    } on TimeoutException {
      throw Exception(
        'Koneksi timeout. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw Exception(
        'Tidak dapat terhubung ke server.',
      );
    } on FormatException {
      throw Exception(
        'Format data dari server tidak valid.',
      );
    }
  }

  // Menambahkan post baru ke API (POST).
    Future<Post> createPost(
      String title, 
      String body
      ) async {
  

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/posts'),
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'title': title,
              'body': body,
              'userId': 1,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode != 201) {
        throw Exception(
          'HTTP ${response.statusCode}: gagal menambahkan post.',
        );
      }

      final data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (data is! Map) {
        throw const FormatException(
          'Format respons post tidak valid.',
        );
      }

      return Post.fromJson(
        Map<String, dynamic>.from(data),
      );

    } on TimeoutException {
      throw Exception(
        'Koneksi timeout. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw Exception(
        'Tidak dapat terhubung ke server.',
      );
    } on FormatException {
      throw Exception(
        'Format respons dari server tidak valid.',
      );
    }
  }
}
