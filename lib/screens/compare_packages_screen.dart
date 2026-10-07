// lib/screens/compare_packages_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import '../models/custom_package_model.dart';

class ComparePackagesScreen extends StatelessWidget {
  final List<CustomPackageModel> packages;

  const ComparePackagesScreen({super.key, required this.packages});

  String _fmtPrice(double v) {
    if (v >= 10000000) return '₹${(v / 10000000).toStringAsFixed(2)} Cr';
    if (v >= 100000) return '₹${(v / 100000).toStringAsFixed(2)} L';
    return '₹${v.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final pkg1 = packages.isNotEmpty ? packages[0] : null;
    final pkg2 = packages.length > 1 ? packages[1] : null;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Compare Packages', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Package headers
            Row(
              children: [
                const SizedBox(width: 110),
                if (pkg1 != null)
                  Expanded(child: _PkgHeader(package: pkg1, color: AppTheme.primary)),
                const SizedBox(width: 8),
                if (pkg2 != null)
                  Expanded(child: _PkgHeader(package: pkg2, color: AppTheme.rose)),
              ],
            ),
            const SizedBox(height: 16),

            // Comparison rows
            _CompareSection(title: 'Overview', rows: [
              _CompareRow(label: 'Wedding Date', v1: pkg1?.weddingDate, v2: pkg2?.weddingDate),
              _CompareRow(label: 'Location', v1: pkg1?.weddingLocation, v2: pkg2?.weddingLocation),
              _CompareRow(label: 'Guests', v1: '${pkg1?.guestCount}', v2: '${pkg2?.guestCount}'),
              _CompareRow(label: 'Wedding Type', v1: pkg1?.weddingType, v2: pkg2?.weddingType),
              _CompareRow(label: 'Style', v1: pkg1?.weddingStyle, v2: pkg2?.weddingStyle),
              _CompareRow(label: 'Status', v1: pkg1?.status, v2: pkg2?.status),
            ]),

            _CompareSection(title: '💰 Pricing', rows: [
              _CompareRow(label: 'Budget', v1: _fmtPrice(pkg1?.budget ?? 0), v2: _fmtPrice(pkg2?.budget ?? 0)),
              _CompareRow(label: 'Subtotal', v1: _fmtPrice(pkg1?.subtotal ?? 0), v2: _fmtPrice(pkg2?.subtotal ?? 0)),
              _CompareRow(label: 'Discount', v1: _fmtPrice(pkg1?.discount ?? 0), v2: _fmtPrice(pkg2?.discount ?? 0)),
              _CompareRow(label: 'Tax (18%)', v1: _fmtPrice(pkg1?.tax ?? 0), v2: _fmtPrice(pkg2?.tax ?? 0)),
              _CompareRow(
                label: 'Grand Total',
                v1: _fmtPrice(pkg1?.grandTotal ?? 0),
                v2: _fmtPrice(pkg2?.grandTotal ?? 0),
                isBold: true,
              ),
              _CompareRow(
                label: 'Over Budget?',
                v1: (pkg1?.isOverBudget ?? false) ? '⚠️ Yes' : '✅ No',
                v2: (pkg2?.isOverBudget ?? false) ? '⚠️ Yes' : '✅ No',
              ),
            ]),

            _CompareSection(title: '🛎️ Services', rows: [
              _CompareRow(label: '# Services', v1: '${pkg1?.serviceCount}', v2: '${pkg2?.serviceCount}'),
              _CompareRow(label: '# Vendors', v1: '${pkg1?.services.map((s) => s.vendorId).toSet().length}', v2: '${pkg2?.services.map((s) => s.vendorId).toSet().length}'),
            ]),

            if ((pkg1?.services.isNotEmpty ?? false) || (pkg2?.services.isNotEmpty ?? false)) ...[
              const SizedBox(height: 4),
              Container(
                decoration: AppTheme.glassCardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Text('Service Comparison', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textDark)),
                    ),
                    // Compare each category
                    ..._buildCategoryComparison(pkg1, pkg2),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCategoryComparison(CustomPackageModel? p1, CustomPackageModel? p2) {
    final categories = <String>{};
    for (final s in [...(p1?.services ?? []), ...(p2?.services ?? [])]) {
      categories.add(s.categoryName);
    }

    return categories.map((cat) {
      final s1 = p1?.services.where((s) => s.categoryName == cat && s.status == 'Active').firstOrNull;
      final s2 = p2?.services.where((s) => s.categoryName == cat && s.status == 'Active').firstOrNull;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 90,
              child: Text(cat, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted), maxLines: 2),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: s1 != null ? AppTheme.primary.withValues(alpha: 0.06) : AppTheme.roseLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  s1 != null ? s1.vendorName : '—',
                  style: GoogleFonts.poppins(fontSize: 11, color: s1 != null ? AppTheme.primary : AppTheme.textMuted),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: s2 != null ? AppTheme.rose.withValues(alpha: 0.1) : AppTheme.roseLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  s2 != null ? s2.vendorName : '—',
                  style: GoogleFonts.poppins(fontSize: 11, color: s2 != null ? AppTheme.rose : AppTheme.textMuted),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}

class _PkgHeader extends StatelessWidget {
  final CustomPackageModel package;
  final Color color;

  const _PkgHeader({required this.package, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            package.packageName,
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: color),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(package.packageUid, style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted)),
        ],
      ),
    );
  }
}

class _CompareSection extends StatelessWidget {
  final String title;
  final List<Widget> rows;

  const _CompareSection({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(title, style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
        ),
        Container(
          decoration: AppTheme.glassCardDecoration,
          child: Column(children: rows),
        ),
      ],
    );
  }
}

class _CompareRow extends StatelessWidget {
  final String label;
  final String? v1;
  final String? v2;
  final bool isBold;

  const _CompareRow({required this.label, this.v1, this.v2, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: GoogleFonts.poppins(fontSize: 11.5, color: AppTheme.textMuted)),
          ),
          Expanded(
            child: Text(
              v1 ?? '—',
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.w500, color: AppTheme.primary),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              v2 ?? '—',
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.w500, color: AppTheme.rose),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
