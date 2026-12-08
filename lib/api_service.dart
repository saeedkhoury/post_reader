import 'dart:convert';

import 'package:http/http.dart' as http;

import 'post.dart';

class ApiService {
  static const baseUrl = 'https://jsonplaceholder.typicode.com';
  final http.Client _client;
  final Duration timeout;

  ApiService({http.Client? client, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client();

  Future<List<Post>> fetchPosts() async {
    final response = await _client
        .get(Uri.parse('$baseUrl/posts'))
        .timeout(timeout);
    if (response.statusCode != 200) {
      throw Exception('Failed to load posts (${response.statusCode})');
    }
    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Post.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Post> createPost(Post post) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/posts'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(post.toJson()),
        )
        .timeout(timeout);
    if (response.statusCode != 201) {
      throw Exception('Failed to create post (${response.statusCode})');
    }
    return Post.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  void close() => _client.close();
}
