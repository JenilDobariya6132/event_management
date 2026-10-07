// lib/screens/package_invoice_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import '../models/custom_package_model.dart';

class PackageInvoiceScreen extends StatelessWidget {
  final CustomPackageModel package;

  const PackageInvoiceScreen({super.key, required this.package});

  String _fmt(double v) {
    if (v >= 10000000) return '₹${(v / 10000000).toStringAsFixed(2)} Cr';
    if (v >= 100000) return '₹${(v / 100000).toStringAsFixed(2)} L';
    return '₹${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{2})+(?!\d))'), (m) => '${m[1]},')}';
  }

  @override
  Widget build(BuildContext context) {
    final services = package.services.where((s) => s.status == 'Active').toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Package Invoice', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Share invoice feature coming soon.')),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Invoice header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppTheme.goldGlowShadow,
              ),
              child: Column(
                children: [
                  Text('WEDDING PACKAGE INVOICE', style: GoogleFonts.poppins(fontSize: 11, letterSpacing: 2, color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text('Royal Wedding Events', style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(package.packageUid, style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                    child: Text(_statusLabel(), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Customer & Wedding Details
            _InvoiceSection(
              title: '👤 Customer & Wedding Details',
              child: Column(
                children: [
                  _InvoiceRow(label: 'Bride', value: package.brideName),
                  _InvoiceRow(label: 'Groom', value: package.groomName),
                  _InvoiceRow(label: 'Wedding Date', value: package.weddingDate),
                  _InvoiceRow(label: 'Location', value: package.weddingLocation),
                  _InvoiceRow(label: 'Guests', value: '${package.guestCount} persons'),
                  _InvoiceRow(label: 'Wedding Type', value: package.weddingType),
                  _InvoiceRow(label: 'Wedding Style', value: package.weddingStyle),
                  _InvoiceRow(label: 'Package Name', value: package.packageName, isBold: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Services table
            _InvoiceSection(
              title: '🛎️ Selected Services',
              child: Column(
                children: [
                  // Table header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      children: [
                        Expanded(flex: 3, child: Text('Service / Vendor', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primary))),
                        Expanded(child: Text('Qty', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primary))),
                        Expanded(child: Text('Unit', textAlign: TextAlign.right, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primary))),
                        Expanded(child: Text('Total', textAlign: TextAlign.right, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primary))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (services.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('No services selected.', style: GoogleFonts.poppins(color: AppTheme.textMuted)),
                    )
                  else
                    ...services.asMap().entries.map((e) {
                      final svc = e.value;
                      final isOdd = e.key % 2 == 1;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isOdd ? AppTheme.roseLight.withValues(alpha: 0.5) : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(svc.serviceName, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textDark), maxLines: 2),
                                  Text(svc.vendorName, style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted)),
                                  Text(svc.categoryName, style: GoogleFonts.poppins(fontSize: 9, color: AppTheme.primary, fontStyle: FontStyle.italic)),
                                ],
                              ),
                            ),
                            Expanded(child: Text('${svc.quantity}', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 12))),
                            Expanded(child: Text(_fmt(svc.unitPrice), textAlign: TextAlign.right, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted))),
                            Expanded(child: Text(_fmt(svc.totalPrice), textAlign: TextAlign.right, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primary))),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Price breakdown
            _InvoiceSection(
              title: '💵 Payment Summary',
              child: Column(
                children: [
                  _InvoiceRow(label: 'Subtotal', value: _fmt(package.subtotal)),
                  if (package.discount > 0)
                    _InvoiceRow(label: 'Discount', value: '− ${_fmt(package.discount)}', valueColor: AppTheme.success),
                  _InvoiceRow(label: 'GST (18%)', value: _fmt(package.tax)),
                  if (package.additionalCharges > 0)
                    _InvoiceRow(label: 'Additional Charges', value: _fmt(package.additionalCharges)),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
                  _InvoiceRow(
                    label: 'GRAND TOTAL',
                    value: _fmt(package.grandTotal),
                    isBold: true,
                    valueColor: AppTheme.primary,
                    fontSize: 16,
                  ),
                  const SizedBox(height: 8),
                  _InvoiceRow(label: 'Payment Status', value: 'Pending', valueColor: AppTheme.warning),
                  _InvoiceRow(label: 'Booking Status', value: package.status),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Terms
            _InvoiceSection(
              title: '📋 Terms & Conditions',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _termItem('• 50% advance payment required to confirm the package.'),
                  _termItem('• Cancellation within 30 days of wedding: 25% refund only.'),
                  _termItem('• Final pricing subject to vendor confirmation and availability.'),
                  _termItem('• All prices are inclusive of 18% GST as applicable.'),
                  _termItem('• This invoice is system-generated. Package ID: ${package.packageUid}'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Confirm CTA
            if (package.isDraft || package.isSubmitted || package.isQuoteRequested)
              Column(
                children: [
                  Text('Accept all terms to proceed with booking.', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please accept quotes from vendors first before confirming.'), backgroundColor: AppTheme.warning),
                      ),
                      icon: const Icon(Icons.verified_rounded),
                      label: const Text('Confirm & Book Package'),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _statusLabel() {
    switch (package.status) {
      case 'Draft': return '📝 DRAFT';
      case 'Quote Requested': return '📩 QUOTE REQUESTED';
      case 'Confirmed': return '✅ CONFIRMED';
      case 'Completed': return '🎉 COMPLETED';
      case 'Cancelled': return '❌ CANCELLED';
      default: return package.status.toUpperCase();
    }
  }

  Widget _termItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: GoogleFonts.poppins(fontSize: 11.5, color: AppTheme.textMuted)),
    );
  }
}

class _InvoiceSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _InvoiceSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.glassCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.04),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(bottom: BorderSide(color: AppTheme.primary.withValues(alpha: 0.1))),
            ),
            child: Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primary)),
          ),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;
  final double fontSize;

  const _InvoiceRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: valueColor ?? AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
