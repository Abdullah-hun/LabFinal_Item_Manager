import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/item.dart';

class ItemService {
  ItemService({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://dummyjson.com';
  final http.Client _client;

  Future<List<Item>> fetchItems() async {
    final uri = Uri.parse('$_baseUrl/products?limit=100');
    final response = await _client.get(uri).timeout(const Duration(seconds: 20));
    _checkResponse(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final products = decoded['products'] as List<dynamic>? ?? [];
    return products
        .map((entry) => Item.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<Item> fetchItem(int id) async {
    final uri = Uri.parse('$_baseUrl/products/$id');
    final response = await _client.get(uri).timeout(const Duration(seconds: 20));
    _checkResponse(response);
    return Item.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Item> createItem(Item item) async {
    final uri = Uri.parse('$_baseUrl/products/add');
    final response = await _client
        .post(uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(item.toJson()))
        .timeout(const Duration(seconds: 20));
    _checkResponse(response);
    return Item.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Item> updateItem(Item item) async {
    final uri = Uri.parse('$_baseUrl/products/${item.id}');
    final response = await _client
        .put(uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(item.toJson()))
        .timeout(const Duration(seconds: 20));
    _checkResponse(response);
    return Item.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteItem(int id) async {
    final uri = Uri.parse('$_baseUrl/products/$id');
    final response =
        await _client.delete(uri).timeout(const Duration(seconds: 20));
    _checkResponse(response);
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Server error (${response.statusCode}). Please try again.',
      );
    }
  }

  void dispose() => _client.close();
}
