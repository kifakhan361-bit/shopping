import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../models/order.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Color _getStatusColor(OrderStatus status) {
    return switch (status) {
      OrderStatus.pending => Colors.orange,
      OrderStatus.processing => Colors.blue,
      OrderStatus.shipped => Colors.purple,
      OrderStatus.delivered => Colors.green,
      OrderStatus.cancelled => Colors.red,
    };
  }

  IconData _getStatusIcon(OrderStatus status) {
    return switch (status) {
      OrderStatus.pending => Icons.schedule,
      OrderStatus.processing => Icons.build,
      OrderStatus.shipped => Icons.local_shipping,
      OrderStatus.delivered => Icons.check_circle,
      OrderStatus.cancelled => Icons.cancel,
    };
  }

  Widget _buildStatusTimeline(Order order) {
    final statuses = [
      OrderStatus.pending,
      OrderStatus.processing,
      OrderStatus.shipped,
      OrderStatus.delivered,
    ];
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: statuses.map((status) => Row(
            children: [
              Icon(_getStatusIcon(status), color: _getStatusColor(status)),
              const SizedBox(width: 12),
              Expanded(child: Text(status.displayName)),
              Icon(
                status.index < order.status.index ? Icons.check_circle : Icons.radio_button_unchecked,
                color: status.index < order.status.index ? Colors.green : Colors.grey,
              ),
            ],
          )).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Orders'),
        backgroundColor: const Color(0xFF232F3E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => Provider.of<OrderProvider>(context, listen: false).refreshOrders(),
          ),
        ],
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProv, child) {
          if (orderProv.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (orderProv.orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No orders yet', style: TextStyle(fontSize: 18)),
                  Text('Your orders will appear here', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => orderProv.refreshOrders(),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: orderProv.orders.length,
              itemBuilder: (ctx, i) {
                final order = orderProv.orders[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(order.status),
                      child: Icon(_getStatusIcon(order.status), color: Colors.white),
                    ),
                    title: Text('Order #${order.id.substring(0, 6)}'),
                    subtitle: Text('₹${order.total.toStringAsFixed(0)} • ${order.date.day}/${order.date.month}'),
                    children: [
                      _buildStatusTimeline(order),
                      ...order.items.map((item) => ListTile(
                        leading: Image.network(item.image, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.image)),
                        title: Text(item.title),
                        subtitle: Text('Qty: ${item.quantity} × ₹${item.price.toStringAsFixed(0)}'),
                        trailing: Text('₹${(item.price * item.quantity).toStringAsFixed(0)}'),
                      )),
                      ListTile(
                        title: Text('Delivered to ${order.address.name}'),
                        subtitle: Text('${order.address.street}, ${order.address.city}'),
                        leading: const Icon(Icons.location_on),
                      ),
                      ListTile(
                        title: Text('Payment: ${order.paymentMethod}'),
                        subtitle: Text('Order Status: ${order.status.displayName}'),
                        leading: const Icon(Icons.payment),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
