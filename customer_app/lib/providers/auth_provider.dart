import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/api_service.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  static const _tokenKey = 'auth_token';
  final AuthService _service = AuthService();

  UserModel? user;
  AuthStatus status = AuthStatus.unknown;
  bool loading = false;
  String? error;
  VoidCallback? onSessionExpired;

  AuthProvider() {
    ApiService.instance.onUnauthorized = _expired;
  }

  bool get isLoggedIn => status == AuthStatus.authenticated && user != null;

  /// Called by the splash screen: restores the saved session.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    ApiService.instance.token = token;
    try {
      final r = await _service.me();
      user = UserModel.fromJson(Map<String, dynamic>.from(r['user']));
      status = AuthStatus.authenticated;
    } on ApiException catch (e) {
      ApiService.instance.token = null;
      if (e.statusCode == 401 || e.statusCode == 403) await prefs.remove(_tokenKey);
      status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  /// Helper method to fetch user data manually
  Future<void> fetchUserData() async {
    try {
      final r = await _service.me();
      user = UserModel.fromJson(Map<String, dynamic>.from(r['user']));
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _expired() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
    onSessionExpired?.call();
  }

  Future<void> _saveSession(Map<String, dynamic> r) async {
    final token = r['token'] as String;
    ApiService.instance.token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    user = UserModel.fromJson(Map<String, dynamic>.from(r['user']));
    status = AuthStatus.authenticated;
  }

  /// Runs an action with loading/error handling. Returns true on success.
  Future<bool> _run(Future<void> Function() action) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      loading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      error = e.message;
    } catch (e) {
      error = 'Something went wrong. Please try again.';
    }
    loading = false;
    notifyListeners();
    return false;
  }

  Future<bool> login(String email, String password) =>
      _run(() async => _saveSession(await _service.login(email.trim(), password)));

  Future<bool> register(String name, String email, String password) =>
      _run(() async => _saveSession(await _service.register(name.trim(), email.trim(), password)));

  Future<bool> socialLogin(String provider, String email, String name) =>
      _run(() async => _saveSession(await _service.social(provider, email, name)));

  String? devResetCode;
  Future<bool> forgotPassword(String email) => _run(() async {
    final r = await _service.forgotPassword(email.trim());
    devResetCode = r['devCode']?.toString();
  });

  Future<bool> resetPassword(String email, String code, String pass) =>
      _run(() async => _service.resetPassword(email.trim(), code.trim(), pass));

   Future<bool> updateProfile(String name, String phone, {String? avatar}) => _run(() async {
    final r = await _service.updateProfile(name.trim(), phone.trim(), avatar: avatar);
    user = UserModel.fromJson(Map<String, dynamic>.from(r['user']));
  });

  Future<bool> changePassword(String current, String next) =>
      _run(() async => _service.changePassword(current, next));

  // ---- Addresses ----
  void _setAddresses(Map<String, dynamic> r) {
    final list = (r['addresses'] as List? ?? []).map((e) => Address.fromJson(Map<String, dynamic>.from(e))).toList();
    user = user?.copyWith(addresses: list);
  }

  Future<bool> addAddress(Map<String, dynamic> body) => _run(() async => _setAddresses(await _service.addAddress(body)));
  Future<bool> updateAddress(String id, Map<String, dynamic> body) =>
      _run(() async => _setAddresses(await _service.updateAddress(id, body)));
  Future<bool> deleteAddress(String id) => _run(() async => _setAddresses(await _service.deleteAddress(id)));

  // ---- Payment methods ----
  void _setPayments(Map<String, dynamic> r) {
    final list =
    (r['paymentMethods'] as List? ?? []).map((e) => PaymentMethod.fromJson(Map<String, dynamic>.from(e))).toList();
    user = user?.copyWith(paymentMethods: list);
  }

  Future<bool> addPayment(Map<String, dynamic> body) => _run(() async => _setPayments(await _service.addPayment(body)));
  Future<bool> deletePayment(String id) => _run(() async => _setPayments(await _service.deletePayment(id)));

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    ApiService.instance.token = null;
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}