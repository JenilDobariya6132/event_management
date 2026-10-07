// lib/models/vendor_staff_model.dart

class VendorStaffModel {
  final int id;
  final int vendorId;
  final String staffName;
  final String role;
  final String? phone;
  final String? email;
  final List<String> permissions;
  final bool isActive;
  final String? createdAt;

  VendorStaffModel({
    required this.id,
    required this.vendorId,
    required this.staffName,
    required this.role,
    this.phone,
    this.email,
    this.permissions = const [],
    required this.isActive,
    this.createdAt,
  });

  factory VendorStaffModel.fromJson(Map<String, dynamic> json) {
    List<String> perms = [];
    if (json['permissions'] != null && json['permissions'] is List) {
      perms = (json['permissions'] as List).map((e) => e.toString()).toList();
    }
    return VendorStaffModel(
      id: _parseInt(json['id']),
      vendorId: _parseInt(json['vendor_id']),
      staffName: json['staff_name'] ?? '',
      role: json['role'] ?? '',
      phone: json['phone'],
      email: json['email'],
      permissions: perms,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      createdAt: json['created_at'],
    );
  }

  static int _parseInt(dynamic val) =>
      val is int ? val : int.tryParse(val.toString()) ?? 0;
}
