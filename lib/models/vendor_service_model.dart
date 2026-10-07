// lib/models/vendor_service_model.dart

class VendorServiceModel {
  final int id;
  final int vendorId;
  final String serviceName;
  final int categoryId;
  final String? categoryName;
  final String? description;
  final double startingPrice;
  final String? duration;
  final int? capacity;
  final List<String> features;
  final List<String> inclusions;
  final List<String> exclusions;
  final List<Map<String, dynamic>> additionalCharges;
  final List<String> images;
  final bool isActive;
  final String? createdAt;

  VendorServiceModel({
    required this.id,
    required this.vendorId,
    required this.serviceName,
    required this.categoryId,
    this.categoryName,
    this.description,
    required this.startingPrice,
    this.duration,
    this.capacity,
    this.features = const [],
    this.inclusions = const [],
    this.exclusions = const [],
    this.additionalCharges = const [],
    this.images = const [],
    this.isActive = true,
    this.createdAt,
  });

  factory VendorServiceModel.fromJson(Map<String, dynamic> json) {
    List<String> parseStringList(dynamic val) {
      if (val == null) return [];
      if (val is List) return val.map((e) => e.toString()).toList();
      return [];
    }

    List<Map<String, dynamic>> parseMapList(dynamic val) {
      if (val == null) return [];
      if (val is List) return val.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      return [];
    }

    return VendorServiceModel(
      id: _parseInt(json['id']),
      vendorId: _parseInt(json['vendor_id']),
      serviceName: json['service_name'] ?? '',
      categoryId: _parseInt(json['category_id']),
      categoryName: json['category_name'],
      description: json['description'],
      startingPrice: _parseDouble(json['starting_price']),
      duration: json['duration'],
      capacity: json['capacity'] != null ? _parseInt(json['capacity']) : null,
      features: parseStringList(json['features']),
      inclusions: parseStringList(json['inclusions']),
      exclusions: parseStringList(json['exclusions']),
      additionalCharges: parseMapList(json['additional_charges']),
      images: parseStringList(json['images']),
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() => {
    'service_name': serviceName,
    'category_id': categoryId,
    'description': description,
    'starting_price': startingPrice,
    'duration': duration,
    'capacity': capacity,
    'features': features,
    'inclusions': inclusions,
    'exclusions': exclusions,
    'additional_charges': additionalCharges,
    'images': images,
    'is_active': isActive ? 1 : 0,
  };

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
  static double _parseDouble(dynamic val) =>
      val == null ? 0.0 : double.tryParse(val.toString()) ?? 0.0;
}
