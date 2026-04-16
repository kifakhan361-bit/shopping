import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../models/address.dart';
import '../services/api_service.dart';

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;

  OrderProvider() {
    _loadOrders();
  }

  Future<void> _loadLocalOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = prefs.getStringList('orders') ?? [];
    _orders = ordersJson.map((jsonStr) => Order.fromJson(json.decode(jsonStr))).whereType<Order>().toList();
    _orders.sort((a, b) => b.date.compareTo(a.date));
  }

  Order _mapCartToOrder(Map<String, dynamic> cart) {
    final items = (cart['products'] as List).map((p) => OrderItem(
      productId: p['id'].toString(),
      title: p['title'] ?? 'Synced Product',
      image: p['thumbnail'] ?? p['image'] ?? '',
      price: (p['price'] ?? 0).toDouble(),
      quantity: p['quantity'] ?? 1,
    )).toList();
    final dummyAddress = Address(
      id: 'dummy_${cart['id']}',
      name: 'Synced Address',
      phone: '',
      buildingName: '',
      locality: '',
      street: '',
      city: 'Unknown',
      state: '',
      pincode: '',
      isDefault: false,
    );
    return Order(
      id: cart['id'].toString(),
      items: items,
      total: (cart['total'] ?? 0).toDouble(),
      status: OrderStatus.pending,
      date: DateTime.now(),
      address: dummyAddress,
      paymentMethod: 'Online Payment',
    );
  }

  Future<void> refreshOrders() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson == null) {
        await _loadLocalOrders();
        return;
      }
      final userData = json.decode(userJson) as Map<String, dynamic>;
      final userId = userData['email'] as String;
      final apiCarts = await ApiService.fetchUserCarts(userId);
      _orders = apiCarts.map(_mapCartToOrder).toList();
      _orders.sort((a, b) => b.date.compareTo(a.date));
      // Save synced to local
      final ordersJson = _orders.map((o) => json.encode(o.toJson())).toList();
      await prefs.setStringList('orders', ordersJson);
    } catch (e) {
      await _loadLocalOrders();
      debugPrint('Cloud sync failed, using local: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadOrders() async => await refreshOrders();

  Future<void> addOrder(List<OrderItem> items, double total, Address address, String paymentMethod) async {
    String orderId = Random().nextInt(1000000).toString();
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = json.decode(userJson) as Map<String, dynamic>;
        final userId = userData['email'] as String;
        final cloudId = await ApiService.createCart(userId: userId, items: items, total: total);
        orderId = cloudId;
      }
    } catch (e) {
      debugPrint('Cloud create failed, using local ID: $e');
    }

    final newOrder = Order(
      id: orderId,
      items: items,
      total: total,
      status: OrderStatus.pending,
      date: DateTime.now(),
      address: address,
      paymentMethod: paymentMethod,
    );

    _orders.insert(0, newOrder);
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = _orders.map((o) => json.encode(o.toJson())).toList();
    await prefs.setStringList('orders', ordersJson);
    notifyListeners();
  }
}
