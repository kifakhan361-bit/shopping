import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../models/address.dart';

class ApiService {
  static const String baseUrl = 'https://dummyjson.com';

  static Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products?limit=30'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['products'] as List).map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<String> createCart({
    required String userId,
    required List<OrderItem> items,
    required double total,
  }) async {
    try {
      final products = items.map((item) {
        final id = int.tryParse(item.productId) ?? 1;
        return {
          'id': id,
          'quantity': item.quantity,
        };
      }).toList();
      final response = await http.post(
        Uri.parse('$baseUrl/carts/add'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userId': userId,
          'products': products,
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['id'].toString();
      } else {
        throw Exception('Failed to create cart: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchUserCarts(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/carts?userId=$userId'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['carts']);
      } else {
        throw Exception('Failed to fetch carts');
      }
    } catch (e) {
      return [];
    }
  }
}
