// lib/screens/vendor/custom_package_requests_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/custom_package_request_model.dart';
import '../../providers/vendor_dashboard_provider.dart';
import 'create_quotation_screen.dart';

class CustomPackageRequestsScreen extends StatefulWidget {
  const CustomPackageRequestsScreen({super.key});

  @override
  State<CustomPackageRequestsScreen> createState() => _CustomPackageRequestsScreenState();
}

class _CustomPackageRequestsScreenState extends State<CustomPackageRequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<VendorDashboardProvider>(context, listen: false).fetchCustomRequests();
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VendorDashboardProvider>(context);
    final tabs = ['All', 'Pending', 'Quoted', 'Accepted'];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Custom Package Requests',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textMuted,
          indicatorColor: AppTheme.primary,
          labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : TabBarView(
              controller: _tabCtrl,
              children: [
                _buildList(provider.customRequests, context),
                _buildList(provider.customRequests.where((r) => r.isPending).toList(), context),
                _buildList(provider.customRequests.where((r) => r.isQuoted).toList(), context),
                _buildList(provider.customRequests.where((r) => r.isAccepted).toList(), context),
              ],
            ),
    );
  }

  Widget _buildList(List<CustomPackageRequestModel> requests, BuildContext context) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox_rounded, size: 56, color: AppTheme.accentLight),
            const SizedBox(height: 12),
            Text('No requests found', style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => Provider.of<VendorDashboardProvider>(context, listen: false).fetchCustomRequests(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        itemBuilder: (_, i) => _requestCard(context, requests[i]),
      ),
    );
  }

  Widget _requestCard(BuildContext context, CustomPackageRequestModel req) {
    final statusColor = _statusColor(req.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.luxuryShadow,
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.06),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(req.packageName,
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text(req.packageUid,
                          style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                    ],
                  ),
                ),
                _statusChip(req.status),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Service category
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Service: ${req.categoryName}',
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w500)),
                ),
                const SizedBox(height: 12),

                // Customer & event info
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 15, color: AppTheme.textMuted),
                    const SizedBox(width: 8),
                    Text(req.customerName,
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 8),
                    Text('• ${req.customerPhone}',
                        style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.calendar_today_outlined, size: 15, color: AppTheme.textMuted),
                  const SizedBox(width: 8),
                  Text('${req.weddingDate}  •  ${req.weddingLocation}',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textDark)),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.people_outline, size: 15, color: AppTheme.textMuted),
                  const SizedBox(width: 8),
                  Text('${req.guestCount} Guests  •  Budget: ${_currency.format(req.budget)}',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textDark)),
                ]),
                if (req.specialRequirements != null) ...[
                  const SizedBox(height: 6),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.notes_outlined, size: 15, color: AppTheme.textMuted),
                    const SizedBox(width: 8),
                    Expanded(child: Text(req.specialRequirements!,
                        style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted))),
                  ]),
                ],

                // Estimated price
                if (req.estimatedPrice > 0) ...[
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Customer Estimate:',
                          style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
                      Text(_currency.format(req.estimatedPrice),
                          style: GoogleFonts.poppins(
                              fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                    ],
                  ),
                ],

                // Actions
                if (req.isPending || req.isQuoteRequested) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => CreateQuotationScreen(request: req))),
                      icon: const Icon(Icons.request_quote_rounded, size: 16),
                      label: Text(req.hasQuotation ? 'Update Quotation' : 'Create & Send Quotation',
                          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],

                if (req.isQuoted) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(children: [
                      const Icon(Icons.check_circle_outline, color: AppTheme.success, size: 16),
                      const SizedBox(width: 8),
                      Text('Quotation sent. Waiting for customer response.',
                          style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.success)),
                    ]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status,
          style: GoogleFonts.poppins(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
    );
  }

  Color _statusColor(String s) {
    switch (s.toLowerCase()) {
      case 'quoted': return AppTheme.primary;
      case 'accepted': return AppTheme.success;
      case 'rejected': return AppTheme.error;
      case 'pending':
      case 'quote requested': return AppTheme.warning;
      default: return AppTheme.textMuted;
    }
  }
}
