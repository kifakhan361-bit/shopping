import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'address_list_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFF131921),
        foregroundColor: Colors.white,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: Color(0xFFFFD814),
                child: Icon(Icons.person, size: 60, color: Colors.black),
              ),
              const SizedBox(height: 16),
              if (auth.currentUser != null) ...[
                Text(
                  'Welcome ${auth.currentUser!.name}',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                Text(
                  auth.currentUser!.email,
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => auth.logout(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Log out'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
              ] else ...[
                const Text(
                  'Welcome Guest',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in for personalized recommendations',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 32),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.account_circle),
                  title: const Text('Sign in'),
                  subtitle: const Text('Access your orders and more'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: auth.isLoggedIn 
                    ? null
                    : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (ctx) => const LoginScreen()),
                      );
                    },
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.favorite),
                  title: const Text('Your Orders'),
                  subtitle: const Text('Track or manage orders'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (ctx) => const OrdersScreen()),
                    );
                  },
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on),
                  title: const Text('Your Addresses'),
                  subtitle: const Text('Add or edit addresses'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (ctx) => const AddressListScreen()),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
