import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/address.dart';

class AddressProvider with ChangeNotifier {
  List<Address> _addresses = [];
  bool _isLoading = false;

  List<Address> get addresses => _addresses;
  bool get isLoading => _isLoading;

  AddressProvider() {
    _loadAddresses();
    _ensureDummyAddress();
  }

  Future<void> _ensureDummyAddress() async {
    final prefs = await SharedPreferences.getInstance();
    final addressesJson = prefs.getStringList('addresses') ?? [];
    if (addressesJson.isEmpty) {
      final dummy = Address(
        id: 'dummy1',
        name: 'John Doe',
        phone: '1234567890',
        buildingName: 'Apt 101',
        locality: 'Downtown',
        street: 'Main St',
        city: 'Mumbai',
        state: 'Maharashtra',
        pincode: '400001',
        isDefault: true,
      );
      await addAddress(dummy);
    }
  }

  Future<void> _loadAddresses() async {
    _isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final addressesJson = prefs.getStringList('addresses') ?? [];
    _addresses = [];
    for (final jsonStr in addressesJson) {
      try {
        final decodedJson = json.decode(jsonStr) as Map<String, dynamic>;
        final address = Address.fromJson(decodedJson);
        _addresses.add(address);
      } catch (e) {
        debugPrint('Failed to load address: $e');
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addAddress(Address address) async {
    if (_addresses.isEmpty || address.isDefault) {
      // Clear all defaults
      _addresses = _addresses.map((a) {
        return Address(
          id: a.id,
          name: a.name,
          phone: a.phone,
          buildingName: a.buildingName,
          locality: a.locality,
          street: a.street,
          city: a.city,
          state: a.state,
          pincode: a.pincode,
          isDefault: false,
        );
      }).toList();
    }
    _addresses.add(address);
    final prefs = await SharedPreferences.getInstance();
    final addressesJson = _addresses.map((a) => json.encode(a.toJson())).toList();
    await prefs.setStringList('addresses', addressesJson);
    notifyListeners();
  }

  Future<void> deleteAddress(String id) async {
    _addresses.removeWhere((a) => a.id == id);
    if (_addresses.isEmpty) return;
    if (!_addresses.any((a) => a.isDefault)) {
      _addresses.first = Address(
        id: _addresses.first.id,
        name: _addresses.first.name,
        phone: _addresses.first.phone,
        buildingName: _addresses.first.buildingName,
        locality: _addresses.first.locality,
        street: _addresses.first.street,
        city: _addresses.first.city,
        state: _addresses.first.state,
        pincode: _addresses.first.pincode,
        isDefault: true,
      );
    }
    final prefs = await SharedPreferences.getInstance();
    final addressesJson = _addresses.map((a) => json.encode(a.toJson())).toList();
    await prefs.setStringList('addresses', addressesJson);
    notifyListeners();
  }

  Future<void> setDefault(String id) async {
    _addresses = _addresses.map((a) {
      return Address(
        id: a.id,
        name: a.name,
        phone: a.phone,
        buildingName: a.buildingName,
        locality: a.locality,
        street: a.street,
        city: a.city,
        state: a.state,
        pincode: a.pincode,
        isDefault: a.id == id,
      );
    }).toList();
    final prefs = await SharedPreferences.getInstance();
    final addressesJson = _addresses.map((a) => json.encode(a.toJson())).toList();
    await prefs.setStringList('addresses', addressesJson);
    notifyListeners();
  }

  String generateId() => Random().nextInt(1000000).toString();
}
