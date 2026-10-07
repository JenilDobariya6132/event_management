// lib/providers/custom_package_provider.dart

import 'package:flutter/material.dart';
import '../models/custom_package_model.dart';
import '../models/custom_package_service_model.dart';
import '../models/package_summary_model.dart';
import '../services/custom_package_service.dart';

class CustomPackageProvider with ChangeNotifier {
  // ─── State ───────────────────────────────────────────────────
  List<CustomPackageModel> _packages = [];
  CustomPackageModel? _activePackage;
  PackageSummaryModel _summary = PackageSummaryModel.empty();

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  int _currentStep = 0; // 0 = details, 1-7 = categories, 8 = review, 9 = quote

  // ─── Getters ─────────────────────────────────────────────────
  List<CustomPackageModel> get packages => _packages;
  CustomPackageModel? get activePackage => _activePackage;
  PackageSummaryModel get summary => _summary;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  int get currentStep => _currentStep;

  List<CustomPackageServiceModel> get activeServices =>
      _activePackage?.services.where((s) => s.status == 'Active').toList() ?? [];

  // ─── Step Navigation ─────────────────────────────────────────
  void setStep(int step) {
    _currentStep = step;
    notifyListeners();
  }

  void nextStep() {
    _currentStep++;
    notifyListeners();
  }

  void prevStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  // ─── Load All Packages ───────────────────────────────────────
  Future<void> fetchPackages({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await CustomPackageService.getPackages(status: status);
    _isLoading = false;

    if (res['success'] == true && res['data'] != null) {
      _packages = (res['data'] as List)
          .map((p) => CustomPackageModel.fromJson(p))
          .toList();
    } else {
      final msg = (res['message'] ?? '').toString();
      if (msg.contains('Network') || msg.contains('Timeout') || msg.contains('ClientException')) {
        _packages = _getDemoPackages();
      } else {
        _errorMessage = res['message'];
      }
    }
    notifyListeners();
  }

  // ─── Load Package Details ─────────────────────────────────────
  Future<void> fetchPackageDetails(int packageId) async {
    _isLoading = true;
    notifyListeners();

    final res = await CustomPackageService.getPackageDetails(packageId);
    _isLoading = false;

    if (res['success'] == true && res['data'] != null) {
      _activePackage = CustomPackageModel.fromJson(res['data']);
      _rebuildSummary();
    } else {
      _errorMessage = res['message'];
    }
    notifyListeners();
  }

  // ─── Create Package ──────────────────────────────────────────
  Future<Map<String, dynamic>> createPackage(Map<String, dynamic> data) async {
    _isSaving = true;
    notifyListeners();

    final res = await CustomPackageService.createPackage(data);
    _isSaving = false;

    if (res['success'] == true && res['data'] != null) {
      _activePackage = CustomPackageModel.fromJson(res['data']);
      _packages.insert(0, _activePackage!);
      _currentStep = 1;
      _rebuildSummary();
    }
    notifyListeners();
    return res;
  }

  // ─── Update Package Details ───────────────────────────────────
  Future<Map<String, dynamic>> updatePackage(Map<String, dynamic> data) async {
    _isSaving = true;
    notifyListeners();

    final res = await CustomPackageService.updatePackage(data);
    _isSaving = false;

    if (res['success'] == true && res['data'] != null) {
      _activePackage = CustomPackageModel.fromJson(res['data']);
      _updatePackageInList(_activePackage!);
    }
    notifyListeners();
    return res;
  }

  // ─── Delete Package ───────────────────────────────────────────
  Future<Map<String, dynamic>> deletePackage(int packageId) async {
    _isSaving = true;
    notifyListeners();

    final res = await CustomPackageService.deletePackage(packageId);
    _isSaving = false;

    if (res['success'] == true) {
      _packages.removeWhere((p) => p.id == packageId);
      if (_activePackage?.id == packageId) _activePackage = null;
    }
    notifyListeners();
    return res;
  }

  // ─── Add Service ─────────────────────────────────────────────
  Future<Map<String, dynamic>> addService(Map<String, dynamic> data) async {
    _isSaving = true;
    notifyListeners();

    final res = await CustomPackageService.addService(data);
    _isSaving = false;

    if (res['success'] == true && res['data'] != null) {
      final svcData = res['data']['service'];
      final totals  = res['data']['package_totals'];

      if (_activePackage != null && svcData != null) {
        final newSvc = CustomPackageServiceModel.fromJson(svcData);
        final existingIdx = _activePackage!.services.indexWhere(
            (s) => s.id == newSvc.id || (s.categoryId == newSvc.categoryId && s.vendorId == newSvc.vendorId));

        List<CustomPackageServiceModel> updatedServices;
        if (existingIdx >= 0) {
          updatedServices = List.from(_activePackage!.services);
          updatedServices[existingIdx] = newSvc;
        } else {
          updatedServices = [..._activePackage!.services, newSvc];
        }

        _activePackage = _rebuildActivePackage(updatedServices: updatedServices, totals: totals);
        _rebuildSummary();
        _updatePackageInList(_activePackage!);
      }
    }
    notifyListeners();
    return res;
  }

  // ─── Remove Service ───────────────────────────────────────────
  Future<Map<String, dynamic>> removeService(int serviceId) async {
    _isSaving = true;
    notifyListeners();

    final res = await CustomPackageService.removeService(serviceId);
    _isSaving = false;

    if (res['success'] == true && _activePackage != null) {
      final totals = res['data']?['package_totals'];
      final updatedServices = _activePackage!.services
          .map((s) => s.id == serviceId ? s.copyWith() : s)
          .where((s) => s.id != serviceId)
          .toList();

      _activePackage = _rebuildActivePackage(updatedServices: updatedServices, totals: totals);
      _rebuildSummary();
      _updatePackageInList(_activePackage!);
    }
    notifyListeners();
    return res;
  }

  // ─── Calculate Total (server-authoritative) ───────────────────
  Future<Map<String, dynamic>> calculateTotal() async {
    if (_activePackage == null) return {'success': false, 'message': 'No active package'};

    final res = await CustomPackageService.calculateTotal(_activePackage!.id);
    if (res['success'] == true && res['data'] != null) {
      _summary = PackageSummaryModel.fromJson({
        ...res['data'],
        'vendor_count': _getVendorCount(),
      });
    }
    notifyListeners();
    return res;
  }

  // ─── Request Quote ────────────────────────────────────────────
  Future<Map<String, dynamic>> requestQuote({String? notes}) async {
    if (_activePackage == null) return {'success': false, 'message': 'No active package'};
    _isSaving = true;
    notifyListeners();

    final res = await CustomPackageService.requestQuote(_activePackage!.id, notes: notes);
    _isSaving = false;

    if (res['success'] == true) {
      await fetchPackageDetails(_activePackage!.id);
    }
    notifyListeners();
    return res;
  }

  // ─── Accept Quote ─────────────────────────────────────────────
  Future<Map<String, dynamic>> acceptQuote(int quoteId) async {
    _isSaving = true;
    notifyListeners();
    final res = await CustomPackageService.acceptQuote(quoteId);
    _isSaving = false;
    if (res['success'] == true && _activePackage != null) {
      await fetchPackageDetails(_activePackage!.id);
    }
    notifyListeners();
    return res;
  }

  // ─── Reject Quote ─────────────────────────────────────────────
  Future<Map<String, dynamic>> rejectQuote(int quoteId, {String? reason}) async {
    _isSaving = true;
    notifyListeners();
    final res = await CustomPackageService.rejectQuote(quoteId, reason: reason);
    _isSaving = false;
    if (res['success'] == true && _activePackage != null) {
      await fetchPackageDetails(_activePackage!.id);
    }
    notifyListeners();
    return res;
  }

  // ─── Confirm Package ──────────────────────────────────────────
  Future<Map<String, dynamic>> confirmPackage() async {
    if (_activePackage == null) return {'success': false, 'message': 'No active package'};
    _isSaving = true;
    notifyListeners();
    final res = await CustomPackageService.confirmPackage(_activePackage!.id);
    _isSaving = false;
    if (res['success'] == true && _activePackage != null) {
      await fetchPackageDetails(_activePackage!.id);
    }
    notifyListeners();
    return res;
  }

  // ─── Start New Builder ────────────────────────────────────────
  void startNewPackage() {
    _activePackage = null;
    _summary = PackageSummaryModel.empty();
    _currentStep = 0;
    notifyListeners();
  }

  void setActivePackage(CustomPackageModel pkg) {
    _activePackage = pkg;
    _currentStep = 0;
    _rebuildSummary();
    notifyListeners();
  }

  // ─── Category check helpers ───────────────────────────────────
  bool hasServiceForCategory(String categoryName) {
    return activeServices.any(
        (s) => s.categoryName.toLowerCase() == categoryName.toLowerCase());
  }

  int serviceCountForCategory(String categoryName) {
    return activeServices
        .where((s) => s.categoryName.toLowerCase() == categoryName.toLowerCase())
        .length;
  }

  List<CustomPackageServiceModel> servicesForCategory(String categoryName) {
    return activeServices
        .where((s) => s.categoryName.toLowerCase() == categoryName.toLowerCase())
        .toList();
  }

  // ─── Private Helpers ──────────────────────────────────────────
  void _rebuildSummary() {
    if (_activePackage == null) {
      _summary = PackageSummaryModel.empty();
      return;
    }
    final pkg = _activePackage!;
    _summary = PackageSummaryModel(
      subtotal: pkg.subtotal,
      discount: pkg.discount,
      tax: pkg.tax,
      additionalCharges: pkg.additionalCharges,
      grandTotal: pkg.grandTotal,
      budget: pkg.budget,
      serviceCount: activeServices.length,
      vendorCount: _getVendorCount(),
    );
  }

  int _getVendorCount() {
    return activeServices.map((s) => s.vendorId).toSet().length;
  }

  void _updatePackageInList(CustomPackageModel pkg) {
    final idx = _packages.indexWhere((p) => p.id == pkg.id);
    if (idx >= 0) {
      _packages[idx] = pkg;
    }
  }

  CustomPackageModel _rebuildActivePackage({
    List<CustomPackageServiceModel>? updatedServices,
    Map<String, dynamic>? totals,
  }) {
    final pkg = _activePackage!;
    final svcs = updatedServices ?? pkg.services;
    final subtotal = totals != null ? _d(totals['subtotal']) : pkg.subtotal;
    final tax      = totals != null ? _d(totals['tax']) : pkg.tax;
    final discount = totals != null ? _d(totals['discount']) : pkg.discount;
    final additional = totals != null ? _d(totals['additional_charges']) : pkg.additionalCharges;
    final grand  = totals != null ? _d(totals['grand_total']) : pkg.grandTotal;

    return CustomPackageModel(
      id: pkg.id,
      packageUid: pkg.packageUid,
      userId: pkg.userId,
      packageName: pkg.packageName,
      weddingId: pkg.weddingId,
      brideName: pkg.brideName,
      groomName: pkg.groomName,
      weddingDate: pkg.weddingDate,
      weddingLocation: pkg.weddingLocation,
      guestCount: pkg.guestCount,
      weddingType: pkg.weddingType,
      weddingStyle: pkg.weddingStyle,
      budget: pkg.budget,
      subtotal: subtotal,
      discount: discount,
      tax: tax,
      additionalCharges: additional,
      grandTotal: grand,
      status: pkg.status,
      specialRequirements: pkg.specialRequirements,
      notes: pkg.notes,
      createdAt: pkg.createdAt,
      updatedAt: pkg.updatedAt,
      services: svcs,
      quotes: pkg.quotes,
      serviceCount: svcs.where((s) => s.status == 'Active').length,
      quoteCount: pkg.quoteCount,
      budgetUsedPercent: pkg.budget > 0 ? (grand / pkg.budget) * 100 : 0,
      isOverBudget: grand > pkg.budget,
    );
  }

  static double _d(dynamic v) => v == null ? 0.0 : double.tryParse(v.toString()) ?? 0.0;

  // ─── Demo Fallback Data ───────────────────────────────────────
  List<CustomPackageModel> _getDemoPackages() {
    return [
      CustomPackageModel(
        id: 1001,
        packageUid: 'CP-2026-00001',
        userId: 1,
        packageName: "Aarav & Ananya's Royal Udaipur Package",
        brideName: 'Ananya Kapoor',
        groomName: 'Aarav Sharma',
        weddingDate: '2026-12-15',
        weddingLocation: 'Udaipur, Rajasthan',
        guestCount: 450,
        weddingType: 'Full Wedding',
        weddingStyle: 'Royal Traditional',
        budget: 5000000,
        subtotal: 3200000,
        discount: 100000,
        tax: 576000,
        additionalCharges: 0,
        grandTotal: 3676000,
        status: 'Draft',
        serviceCount: 6,
        quoteCount: 0,
        budgetUsedPercent: 73.5,
        isOverBudget: false,
        createdAt: '2026-09-20',
        updatedAt: '2026-09-22',
      ),
      CustomPackageModel(
        id: 1002,
        packageUid: 'CP-2026-00002',
        userId: 1,
        packageName: "Beach Wedding - Goa Bliss Package",
        brideName: 'Priya Mehta',
        groomName: 'Rohan Mehta',
        weddingDate: '2027-01-20',
        weddingLocation: 'Goa',
        guestCount: 200,
        weddingType: 'Reception',
        weddingStyle: 'Contemporary',
        budget: 2500000,
        subtotal: 2800000,
        discount: 0,
        tax: 504000,
        additionalCharges: 0,
        grandTotal: 3304000,
        status: 'Quote Requested',
        serviceCount: 5,
        quoteCount: 3,
        budgetUsedPercent: 132.2,
        isOverBudget: true,
        createdAt: '2026-09-18',
        updatedAt: '2026-09-21',
      ),
    ];
  }
}
