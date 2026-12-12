class Address {
  final String id;
  final String label;
  final String fullName;
  final String phone;
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;

  Address({
    required this.id,
    required this.label,
    required this.fullName,
    required this.phone,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.isDefault,
  });

  String get oneLine => [street, city, state, postalCode, country].where((e) => e.isNotEmpty).join(', ');

  factory Address.fromJson(Map<String, dynamic> j) => Address(
        id: '${j['id'] ?? ''}',
        label: j['label'] ?? 'Home',
        fullName: j['fullName'] ?? '',
        phone: j['phone'] ?? '',
        street: j['street'] ?? '',
        city: j['city'] ?? '',
        state: j['state'] ?? '',
        postalCode: j['postalCode'] ?? '',
        country: j['country'] ?? '',
        isDefault: j['isDefault'] == true,
      );
}

class PaymentMethod {
  final String id;
  final String brand;
  final String last4;
  final String holderName;
  final String expiry;
  final bool isDefault;

  PaymentMethod({
    required this.id,
    required this.brand,
    required this.last4,
    required this.holderName,
    required this.expiry,
    required this.isDefault,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> j) => PaymentMethod(
        id: '${j['id']}',
        brand: j['brand'] ?? 'Card',
        last4: j['last4'] ?? '0000',
        holderName: j['holderName'] ?? '',
        expiry: j['expiry'] ?? '',
        isDefault: j['isDefault'] == true,
      );
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String avatar;
  final String role;
  final List<Address> addresses;
  final List<PaymentMethod> paymentMethods;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatar,
    required this.role,
    required this.addresses,
    required this.paymentMethods,
  });

  Address? get defaultAddress {
    if (addresses.isEmpty) return null;
    return addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);
  }

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: '${j['id']}',
        name: j['name'] ?? '',
        email: j['email'] ?? '',
        phone: j['phone'] ?? '',
        avatar: j['avatar'] ?? '',
        role: j['role'] ?? 'customer',
        addresses: (j['addresses'] as List? ?? []).map((e) => Address.fromJson(Map<String, dynamic>.from(e))).toList(),
        paymentMethods:
            (j['paymentMethods'] as List? ?? []).map((e) => PaymentMethod.fromJson(Map<String, dynamic>.from(e))).toList(),
      );

  UserModel copyWith({List<Address>? addresses, List<PaymentMethod>? paymentMethods}) => UserModel(
        id: id,
        name: name,
        email: email,
        phone: phone,
        avatar: avatar,
        role: role,
        addresses: addresses ?? this.addresses,
        paymentMethods: paymentMethods ?? this.paymentMethods,
      );
}
