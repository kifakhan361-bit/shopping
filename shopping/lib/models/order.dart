import 'order_item.dart';
import 'address.dart';

enum OrderStatus {
  pending('Pending'),
  processing('Processing'),
  shipped('Shipped'),
  delivered('Delivered'),
  cancelled('Cancelled');

  const OrderStatus(this.displayName);
  final String displayName;
}

class Order {
  final String id;
  final List<OrderItem> items;
  final double total;
  final OrderStatus status;
  final DateTime date;
  final Address address;
  final String paymentMethod;

  const Order({
    required this.id,
    required this.items,
    required this.total,
    required this.status,
    required this.date,
    required this.address,
    required this.paymentMethod,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      items: (json['items'] as List).map((i) => OrderItem.fromJson(i)).toList(),
      total: json['total'].toDouble(),
      status: OrderStatus.values.firstWhere((e) => e.name == json['status']),
      date: DateTime.parse(json['date']),
      address: Address.fromJson(json['address']),
      paymentMethod: json['paymentMethod'] ?? 'Cash on Delivery',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((i) => i.toJson()).toList(),
      'total': total,
      'status': status.name,
      'date': date.toIso8601String(),
      'address': address.toJson(),
      'paymentMethod': paymentMethod,
    };
  }
}
