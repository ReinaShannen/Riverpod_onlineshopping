import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product_model.dart';

class ProductService {
  ProductService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const String _baseUrl = 'https://api.escuelajs.co/api/v1/products';

  Future<List<Product>> fetchProducts({
    required int offset,
    required int limit,
  }) async {
    try {
      final uri = Uri.parse(
        _baseUrl,
      ).replace(queryParameters: {'offset': '$offset', 'limit': '$limit'});

      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw HttpException(
          'HTTP ${response.statusCode}: Unable to load products',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const FormatException('Unexpected response format for products');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException {
      throw Exception('Request timed out. Please try again.');
    } on FormatException {
      throw Exception('Invalid server response. Please try again later.');
    } on HttpException catch (e) {
      throw Exception(e.message);
    } catch (_) {
      throw Exception('Something went wrong while fetching products.');
    }
  }
}
