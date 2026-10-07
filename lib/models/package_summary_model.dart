// lib/models/package_summary_model.dart

class PackageSummaryModel {
  final double subtotal;
  final double discount;
  final double tax;
  final double additionalCharges;
  final double grandTotal;
  final double budget;
  final int serviceCount;
  final int vendorCount;

  const PackageSummaryModel({
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.additionalCharges,
    required this.grandTotal,
    required this.budget,
    required this.serviceCount,
    required this.vendorCount,
  });

  factory PackageSummaryModel.empty() => const PackageSummaryModel(
    subtotal: 0,
    discount: 0,
    tax: 0,
    additionalCharges: 0,
    grandTotal: 0,
    budget: 0,
    serviceCount: 0,
    vendorCount: 0,
  );

  factory PackageSummaryModel.fromJson(Map<String, dynamic> json) {
    return PackageSummaryModel(
      subtotal: _d(json['subtotal']),
      discount: _d(json['discount']),
      tax: _d(json['tax']),
      additionalCharges: _d(json['additional_charges']),
      grandTotal: _d(json['grand_total']),
      budget: _d(json['budget']),
      serviceCount: _i(json['service_count']),
      vendorCount: _i(json['vendor_count']),
    );
  }

  double get remainingBudget => budget - grandTotal;
  double get budgetUsedPercent => budget > 0 ? (grandTotal / budget) * 100 : 0;
  bool get isOverBudget => grandTotal > budget;

  static double _d(dynamic v) => v == null ? 0.0 : double.tryParse(v.toString()) ?? 0.0;
  static int _i(dynamic v) => v == null ? 0 : int.tryParse(v.toString()) ?? 0;
}
