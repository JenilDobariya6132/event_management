// lib/providers/admin_provider.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/admin_stats_model.dart';
import '../services/admin_api_service.dart';

class AdminProvider with ChangeNotifier {
  static const _tokenKey = 'admin_token';
  static const _userKey = 'admin_user';

  String? _token;
  Map<String, dynamic>? _admin;
  AdminStats? _stats;
  List<Map<String, dynamic>> _recentBookings = [];
  List<Map<String, dynamic>> _vendors = [];
  List<Map<String, dynamic>> _customers = [];
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = false;
  String? _error;

  String? get token => _token;
  AdminStats? get stats => _stats;
  List<Map<String, dynamic>> get recentBookings => _recentBookings;
  List<Map<String, dynamic>> get vendors => _vendors;
  List<Map<String, dynamic>> get customers => _customers;
  List<Map<String, dynamic>> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  String get adminName => (_admin?['full_name'] ?? 'Admin').toString();
  String get adminRoleTitle => (_admin?['role_title'] ?? 'Administrator').toString();

  AdminProvider() {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);

    final raw = prefs.getString(_userKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _admin = jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {
        _admin = null;
      }
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final res = await AdminApiService.login(email, password);
    _isLoading = false;

    if (res['success'] == true && res['data'] != null) {
      _token = res['data']['token']?.toString();
      _admin = Map<String, dynamic>.from(res['data']['user'] ?? {});

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, _token ?? '');
      await prefs.setString(_userKey, jsonEncode(_admin));
      notifyListeners();
      return res;
    }

    _error = (res['message'] ?? 'Login failed.').toString();
    notifyListeners();
    return res;
  }

  Future<void> logout() async {
    _token = null;
    _admin = null;
    _stats = null;
    _recentBookings = [];
    _vendors = [];
    _customers = [];
    _bookings = [];
    _error = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    notifyListeners();
  }

  Future<void> loadDashboard() async {
    if (_token == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    final res = await AdminApiService.getDashboard(_token!);
    _isLoading = false;

    if (res['success'] == true && res['data'] != null) {
      final data = Map<String, dynamic>.from(res['data']);
      _stats = AdminStats.fromJson(Map<String, dynamic>.from(data['stats'] ?? {}));
      _recentBookings = _asList(data['recent_bookings']);
    } else {
      _error = (res['message'] ?? 'Unable to load dashboard.').toString();
    }
    notifyListeners();
  }

  Future<void> loadVendors({String? status}) async {
    if (_token == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    final res = await AdminApiService.getVendors(_token!, status: status);
    _isLoading = false;

    if (res['success'] == true) {
      _vendors = _asList(res['data']);
    } else {
      _error = (res['message'] ?? 'Unable to load vendors.').toString();
    }
    notifyListeners();
  }

  /// Returns true when the vendor status was changed on the server.
  Future<bool> updateVendorStatus(int vendorId, String action) async {
    if (_token == null) return false;

    final res = await AdminApiService.updateVendorStatus(_token!, vendorId, action);
    if (res['success'] != true) {
      _error = (res['message'] ?? 'Unable to update vendor.').toString();
      notifyListeners();
      return false;
    }

    await loadVendors();
    return true;
  }

  Future<void> loadCustomers() async {
    if (_token == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    final res = await AdminApiService.getCustomers(_token!);
    _isLoading = false;

    if (res['success'] == true) {
      _customers = _asList(res['data']);
    } else {
      _error = (res['message'] ?? 'Unable to load customers.').toString();
    }
    notifyListeners();
  }

  Future<void> loadBookings() async {
    if (_token == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    final res = await AdminApiService.getBookings(_token!);
    _isLoading = false;

    if (res['success'] == true) {
      _bookings = _asList(res['data']);
    } else {
      _error = (res['message'] ?? 'Unable to load bookings.').toString();
    }
    notifyListeners();
  }

  List<Map<String, dynamic>> _asList(dynamic value) {
    if (value is List) {
      return value.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }
}
