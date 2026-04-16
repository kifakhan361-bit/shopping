import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/address_provider.dart';

class AddressListScreen extends StatelessWidget {
  const AddressListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Addresses'),
        backgroundColor: const Color(0xFF232F3E),
        foregroundColor: Colors.white,
      ),
      body: Consumer<AddressProvider>(
        builder: (context, addressProv, child) {
          if (addressProv.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: addressProv.addresses.length,
            itemBuilder: (ctx, i) {
              final address = addressProv.addresses[i];
              return Card(
                child: ListTile(
                  title: Text(address.name),
                  subtitle: Text('${address.street}\n${address.city}, ${address.state} ${address.pincode}\n${address.phone}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (address.isDefault) const Icon(Icons.radio_button_checked, color: Colors.blue),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          // Edit stub
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Edit coming soon')));
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => addressProv.deleteAddress(address.id),
                      ),
                    ],
                  ),
                  onTap: () => addressProv.setDefault(address.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add address stub
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add address coming soon')));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
