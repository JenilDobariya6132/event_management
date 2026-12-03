// lib/models/admin_stats_model.dart

class AdminStats {
  final int totalCustomers;
  final int totalVendors;
  final int pendingVendors;
  final int totalBookings;
  final double totalRevenue;

  AdminStats({
    required this.totalCustomers,
    required this.totalVendors,
    required this.pendingVendors,
    required this.totalBookings,
    required this.totalRevenue,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalCustomers: _toInt(json['total_customers']),
      totalVendors: _toInt(json['total_vendors']),
      pendingVendors: _toInt(json['pending_vendors']),
      totalBookings: _toInt(json['total_bookings']),
      totalRevenue: _toDouble(json['total_revenue']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}
