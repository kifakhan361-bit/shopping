import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/address_provider.dart';
import '../providers/order_provider.dart';
import '../models/order_item.dart';
import '../screens/add_address_screen.dart';
import '../screens/orders_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String? _selectedAddressId;
  String _paymentMethod = 'Cash on Delivery';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: const Color(0xFF232F3E),
        foregroundColor: Colors.white,
      ),
      body: Consumer3<CartProvider, AddressProvider, AuthProvider>(
        builder: (context, cart, addressProv, auth, child) {
          if (cart.items.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pop();
            });
            return const SizedBox();
          }

          final total = cart.totalAmount;
          final defaultAddress = addressProv.addresses.isNotEmpty
              ? addressProv.addresses.firstWhere((a) => a.isDefault, orElse: () => addressProv.addresses.first)
              : null;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Order Summary', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 16),
                        ...cart.items.map((item) => ListTile(
                          leading: Image.network(item.product.thumbnail, width: 50, height: 50, fit: BoxFit.cover),
                          title: Text(item.product.title),
                          subtitle: Text('Qty: ${item.quantity}'),
                          trailing: Text('₹${item.totalPrice.toStringAsFixed(0)}'),
                        )),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            Text('₹${total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text('Delivery Address', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedAddressId ?? (defaultAddress?.id),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: addressProv.addresses.map((a) => DropdownMenuItem(
                            value: a.id,
                            child: Text('${a.name} | ${a.street}, ${a.city}'),
                          )).toList(),
                          onChanged: (value) => setState(() => _selectedAddressId = value),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) => const AddAddressScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add, size: 20),
                          label: const Text('Add new address'),
                        ),
                        const SizedBox(height: 24),
                        Text('Payment Method', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        RadioListTile<String>(
                          title: const Text('Cash on Delivery'),
                          value: 'Cash on Delivery',
                          groupValue: _paymentMethod,
                          onChanged: (value) => setState(() => _paymentMethod = value!),
                        ),
                        RadioListTile<String>(
                          title: const Text('Card'),
                          value: 'Card',
                          groupValue: _paymentMethod,
                          onChanged: (value) => setState(() => _paymentMethod = value!),
                        ),
                        RadioListTile<String>(
                          title: const Text('UPI'),
                          value: 'UPI',
                          groupValue: _paymentMethod,
                          onChanged: (value) => setState(() => _paymentMethod = value!),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          Text('₹${total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF232F3E),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: auth.isLoggedIn && _selectedAddressId != null
                              ? () async {
                                  final cartProv = Provider.of<CartProvider>(context, listen: false);
                                  final addressProv = Provider.of<AddressProvider>(context, listen: false);
                                  final orderProv = Provider.of<OrderProvider>(context, listen: false);
                                  final selectedAddr = addressProv.addresses.firstWhere((a) => a.id == _selectedAddressId);
                                  final items = cartProv.items.map((item) => OrderItem(
                                    productId: item.product.id.toString(),
                                    title: item.product.title,
                                    image: item.product.thumbnail,
                                    price: item.product.price,
                                    quantity: item.quantity,
                                  )).toList();
                                  await orderProv.addOrder(items, total, selectedAddr, _paymentMethod);
                                  cartProv.clear();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Order placed successfully! Track your order below.')),
                                    );
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(builder: (ctx) => const OrdersScreen()),
                                    );
                                  }
                                }
                              : null,
                          child: const Text('Place Order', style: TextStyle(fontSize: 18)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
