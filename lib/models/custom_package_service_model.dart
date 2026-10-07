// lib/models/custom_package_service_model.dart

import 'dart:convert';

class CustomPackageServiceModel {
  final int id;
  final int packageId;
  final int? categoryId;
  final String categoryName;
  final int? vendorId;
  final String vendorName;
  final int? serviceId;
  final int? vendorPackageId;
  final String serviceName;
  final String? packageOptionName;
  final int quantity;
  final double unitPrice;
  final double additionalPrice;
  final double totalPrice;
  final double? pricePerPlate;
  final Map<String, dynamic> options;
  final String? notes;
  final String status;
  // Vendor extra fields from JOIN
  final double vendorRating;
  final String? vendorImage;
  final String? vendorCity;

  CustomPackageServiceModel({
    required this.id,
    required this.packageId,
    this.categoryId,
    required this.categoryName,
    this.vendorId,
    required this.vendorName,
    this.serviceId,
    this.vendorPackageId,
    required this.serviceName,
    this.packageOptionName,
    required this.quantity,
    required this.unitPrice,
    required this.additionalPrice,
    required this.totalPrice,
    this.pricePerPlate,
    required this.options,
    this.notes,
    required this.status,
    this.vendorRating = 0.0,
    this.vendorImage,
    this.vendorCity,
  });

  factory CustomPackageServiceModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> opts = {};
    if (json['options'] != null && json['options'] is Map) {
      opts = Map<String, dynamic>.from(json['options']);
    } else if (json['options_json'] != null && json['options_json'] is String) {
      try {
        opts = jsonDecode(json['options_json']) as Map<String, dynamic>;
      } catch (_) {}
    }

    return CustomPackageServiceModel(
      id: _parseInt(json['id']),
      packageId: _parseInt(json['package_id']),
      categoryId: json['category_id'] != null ? _parseInt(json['category_id']) : null,
      categoryName: json['category_name'] ?? '',
      vendorId: json['vendor_id'] != null ? _parseInt(json['vendor_id']) : null,
      vendorName: json['vendor_name'] ?? '',
      serviceId: json['service_id'] != null ? _parseInt(json['service_id']) : null,
      vendorPackageId: json['vendor_package_id'] != null ? _parseInt(json['vendor_package_id']) : null,
      serviceName: json['service_name'] ?? '',
      packageOptionName: json['package_option_name'],
      quantity: json['quantity'] != null ? _parseInt(json['quantity']) : 1,
      unitPrice: _parseDouble(json['unit_price']),
      additionalPrice: _parseDouble(json['additional_price']),
      totalPrice: _parseDouble(json['total_price']),
      pricePerPlate: json['price_per_plate'] != null ? _parseDouble(json['price_per_plate']) : null,
      options: opts,
      notes: json['notes'],
      status: json['status'] ?? 'Active',
      vendorRating: _parseDouble(json['vendor_rating']),
      vendorImage: json['vendor_image'],
      vendorCity: json['vendor_city'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'package_id': packageId,
    'category_id': categoryId,
    'category_name': categoryName,
    'vendor_id': vendorId,
    'vendor_name': vendorName,
    'service_id': serviceId,
    'vendor_package_id': vendorPackageId,
    'service_name': serviceName,
    'package_option_name': packageOptionName,
    'quantity': quantity,
    'unit_price': unitPrice,
    'additional_price': additionalPrice,
    'total_price': totalPrice,
    'price_per_plate': pricePerPlate,
    'options': options,
    'notes': notes,
    'status': status,
  };

  CustomPackageServiceModel copyWith({
    int? quantity,
    double? unitPrice,
    double? additionalPrice,
    double? totalPrice,
    Map<String, dynamic>? options,
    String? packageOptionName,
  }) {
    return CustomPackageServiceModel(
      id: id,
      packageId: packageId,
      categoryId: categoryId,
      categoryName: categoryName,
      vendorId: vendorId,
      vendorName: vendorName,
      serviceId: serviceId,
      vendorPackageId: vendorPackageId,
      serviceName: serviceName,
      packageOptionName: packageOptionName ?? this.packageOptionName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      additionalPrice: additionalPrice ?? this.additionalPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      pricePerPlate: pricePerPlate,
      options: options ?? this.options,
      notes: notes,
      status: status,
      vendorRating: vendorRating,
      vendorImage: vendorImage,
      vendorCity: vendorCity,
    );
  }

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;

  static double _parseDouble(dynamic val) =>
      val == null ? 0.0 : double.tryParse(val.toString()) ?? 0.0;
}
