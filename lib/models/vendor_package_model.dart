// lib/models/vendor_package_model.dart

class VendorPackageModel {
  final int id;
  final int vendorId;
  final String packageName;
  final String? description;
  final List<String> includedServices;
  final double packagePrice;
  final String? duration;
  final int? capacity;
  final List<String> additionalServices;
  final double discountPercentage;
  final List<String> terms;
  final List<String> images;
  final bool isAvailable;
  final bool isActive;
  final String? createdAt;

  VendorPackageModel({
    required this.id,
    required this.vendorId,
    required this.packageName,
    this.description,
    this.includedServices = const [],
    required this.packagePrice,
    this.duration,
    this.capacity,
    this.additionalServices = const [],
    this.discountPercentage = 0,
    this.terms = const [],
    this.images = const [],
    this.isAvailable = true,
    this.isActive = true,
    this.createdAt,
  });

  double get discountedPrice =>
      discountPercentage > 0 ? packagePrice * (1 - discountPercentage / 100) : packagePrice;

  double get savings => packagePrice - discountedPrice;

  factory VendorPackageModel.fromJson(Map<String, dynamic> json) {
    List<String> parseList(dynamic val) {
      if (val == null) return [];
      if (val is List) return val.map((e) => e.toString()).toList();
      return [];
    }

    return VendorPackageModel(
      id: _parseInt(json['id']),
      vendorId: _parseInt(json['vendor_id']),
      packageName: json['package_name'] ?? '',
      description: json['description'],
      includedServices: parseList(json['included_services']),
      packagePrice: _parseDouble(json['package_price']),
      duration: json['duration'],
      capacity: json['capacity'] != null ? _parseInt(json['capacity']) : null,
      additionalServices: parseList(json['additional_services']),
      discountPercentage: _parseDouble(json['discount_percentage']),
      terms: parseList(json['terms']),
      images: parseList(json['images']),
      isAvailable: json['is_available'] == 1 || json['is_available'] == true,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() => {
    'package_name': packageName,
    'description': description,
    'included_services': includedServices,
    'package_price': packagePrice,
    'duration': duration,
    'capacity': capacity,
    'additional_services': additionalServices,
    'discount_percentage': discountPercentage,
    'terms': terms,
    'images': images,
    'is_available': isAvailable ? 1 : 0,
  };

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
  static double _parseDouble(dynamic val) =>
      val == null ? 0.0 : double.tryParse(val.toString()) ?? 0.0;
}
