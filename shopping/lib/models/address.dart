class Address {
  final String id;
  final String name;
  final String phone;
  final String buildingName;
  final String locality;
  final String street;
  final String city;
  final String state;
  final String pincode;
bool isDefault;

  Address({
    required this.id,
    required this.name,
    required this.phone,
    required this.buildingName,
    required this.locality,
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
    this.isDefault = false,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      buildingName: json['buildingName'] ?? '',
      locality: json['locality'] ?? '',
      street: json['street'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'buildingName': buildingName,
      'locality': locality,
      'street': street,
      'city': city,
      'state': state,
      'pincode': pincode,
      'isDefault': isDefault,
    };
  }
}
