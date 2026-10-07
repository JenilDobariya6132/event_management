// lib/screens/package_quote_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/custom_package_provider.dart';
import '../models/package_quote_model.dart';

class PackageQuoteScreen extends StatefulWidget {
  final bool isEmbedded;

  const PackageQuoteScreen({super.key, this.isEmbedded = false});

  @override
  State<PackageQuoteScreen> createState() => _PackageQuoteScreenState();
}

class _PackageQuoteScreenState extends State<PackageQuoteScreen> {
  final _notesCtrl = TextEditingController();
  bool _quoteSent = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CustomPackageProvider>(context);
    final pkg      = provider.activePackage;

    final body = pkg == null
        ? const Center(child: Text('No active package.'))
        : SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppTheme.goldGlowShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Request Quotations', style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 6),
                      Text(
                        'Send your package details to all ${provider.activeServices.map((s) => s.vendorId).toSet().length} selected vendor(s) and receive custom quotes.',
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Quote status (if already sent)
                if (pkg.isQuoteRequested || _quoteSent) ...[
                  _buildQuotesSentBanner(),
                  const SizedBox(height: 16),
                ],

                // Existing quotes
                if (pkg.quotes.isNotEmpty) ...[
                  Text('Vendor Quotations', style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                  const SizedBox(height: 12),
                  ...pkg.quotes.map((q) => _buildQuoteCard(q, provider)),
                  const SizedBox(height: 20),
                ],

                // Selected vendors list
                Text(
                  'Selected Vendors (${provider.activeServices.map((s) => s.vendorId).toSet().length})',
                  style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                ),
                const SizedBox(height: 12),
                ...provider.activeServices.map((svc) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.store_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(svc.vendorName, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                            Text('${svc.categoryName} · ₹${svc.totalPrice.toStringAsFixed(0)}', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),

                const SizedBox(height: 20),

                // Notes field
                if (!pkg.isQuoteRequested && !_quoteSent) ...[
                  Text('Additional Requirements', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Any specific requirements, customizations, or questions for the vendors...',
                      hintStyle: GoogleFonts.poppins(fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          );

    if (widget.isEmbedded) {
      return Stack(
        children: [
          body,
          if (pkg != null && !pkg.isQuoteRequested && !_quoteSent)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildRequestQuoteBar(provider),
            ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Request Quote', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
      ),
      body: body,
      bottomNavigationBar: pkg != null && !pkg.isQuoteRequested && !_quoteSent
          ? SafeArea(child: _buildRequestQuoteBar(provider))
          : null,
    );
  }

  Widget _buildQuotesSentBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quote Request Sent! 🎉', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.success)),
                Text('Vendors will review your request and respond within 24-48 hours. You\'ll receive a notification when they reply.', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteCard(PackageQuoteModel quote, CustomPackageProvider provider) {
    final statusColor = quote.isAccepted
        ? AppTheme.success
        : quote.isRejected
            ? AppTheme.error
            : quote.isSent
                ? AppTheme.warning
                : AppTheme.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
        boxShadow: AppTheme.luxuryShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(quote.vendorName, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textDark)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(quote.status, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Original', style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted)),
                    Text('₹${quote.originalPrice.toStringAsFixed(0)}', style: GoogleFonts.poppins(fontSize: 13, decoration: TextDecoration.lineThrough, color: AppTheme.textMuted)),
                  ],
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quoted', style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted)),
                    Text('₹${quote.quotedPrice.toStringAsFixed(0)}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                  ],
                ),
                if (quote.hasDiscount) ...[
                  const SizedBox(width: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('Save ₹${quote.savings.toStringAsFixed(0)}', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.success)),
                  ),
                ],
              ],
            ),
            if (quote.quoteNotes != null && quote.quoteNotes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(quote.quoteNotes!, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted, fontStyle: FontStyle.italic)),
            ],
            if (quote.isSent) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _rejectQuote(quote, provider),
                      icon: const Icon(Icons.close_rounded, size: 16, color: AppTheme.error),
                      label: const Text('Reject', style: TextStyle(color: AppTheme.error)),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.error), padding: const EdgeInsets.symmetric(vertical: 10)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _acceptQuote(quote, provider),
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Accept Quote'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success, padding: const EdgeInsets.symmetric(vertical: 10)),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRequestQuoteBar(CustomPackageProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.1), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Ready to request quotes?', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                Text(
                  '${provider.activeServices.map((s) => s.vendorId).toSet().length} vendors will be notified',
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textDark),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: provider.isSaving ? null : () => _sendQuoteRequest(provider),
            icon: provider.isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.send_rounded, size: 18),
            label: Text(provider.isSaving ? 'Sending...' : 'Send Requests'),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
          ),
        ],
      ),
    );
  }

  Future<void> _sendQuoteRequest(CustomPackageProvider provider) async {
    final res = await provider.requestQuote(notes: _notesCtrl.text.trim());
    if (mounted) {
      if (res['success'] == true || (res['message'] ?? '').toString().contains('Network')) {
        setState(() => _quoteSent = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quote requests sent to all vendors! 🎉'), backgroundColor: AppTheme.success),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Error sending request'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  Future<void> _acceptQuote(PackageQuoteModel quote, CustomPackageProvider provider) async {
    final res = await provider.acceptQuote(quote.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['success'] == true ? 'Quote from ${quote.vendorName} accepted! ✓' : res['message'] ?? 'Error'),
          backgroundColor: res['success'] == true ? AppTheme.success : AppTheme.error,
        ),
      );
    }
  }

  Future<void> _rejectQuote(PackageQuoteModel quote, CustomPackageProvider provider) async {
    final res = await provider.rejectQuote(quote.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['success'] == true ? 'Quote rejected.' : res['message'] ?? 'Error'), backgroundColor: AppTheme.warning),
      );
    }
  }
}
