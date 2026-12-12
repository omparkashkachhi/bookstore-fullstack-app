import '../core/network/api_service.dart';

class AuthService {
  final _api = ApiService.instance;

  Future<Map<String, dynamic>> login(String email, String password) =>
      _api.post('/auth/login', {'email': email, 'password': password});

  Future<Map<String, dynamic>> register(String name, String email, String password) =>
      _api.post('/auth/register', {'name': name, 'email': email, 'password': password});

  Future<Map<String, dynamic>> social(String provider, String email, String name) =>
      _api.post('/auth/social', {'provider': provider, 'email': email, 'name': name});

  Future<Map<String, dynamic>> me() => _api.get('/auth/me');

  Future<Map<String, dynamic>> forgotPassword(String email) => _api.post('/auth/forgot-password', {'email': email});

  Future<Map<String, dynamic>> resetPassword(String email, String code, String newPassword) =>
      _api.post('/auth/reset-password', {'email': email, 'code': code, 'newPassword': newPassword});

  Future<Map<String, dynamic>> updateProfile(String name, String phone, {String? avatar}) =>
      _api.put('/profile', {'name': name, 'phone': phone, if (avatar != null) 'avatar': avatar});

  Future<Map<String, dynamic>> changePassword(String current, String next) =>
      _api.put('/profile/password', {'currentPassword': current, 'newPassword': next});

  // addresses
  Future<Map<String, dynamic>> addAddress(Map<String, dynamic> body) => _api.post('/profile/addresses', body);
  Future<Map<String, dynamic>> updateAddress(String id, Map<String, dynamic> body) =>
      _api.put('/profile/addresses/$id', body);
  Future<Map<String, dynamic>> deleteAddress(String id) => _api.delete('/profile/addresses/$id');

  // payment methods (only last 4 digits are ever sent)
  Future<Map<String, dynamic>> addPayment(Map<String, dynamic> body) => _api.post('/profile/payment-methods', body);
  Future<Map<String, dynamic>> deletePayment(String id) => _api.delete('/profile/payment-methods/$id');
}
