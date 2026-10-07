// lib/screens/vendor/vendor_quotation_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/quotation_model.dart';
import '../../providers/vendor_dashboard_provider.dart';
import 'create_quotation_screen.dart';

class VendorQuotationScreen extends StatefulWidget {
  const VendorQuotationScreen({super.key});

  @override
  State<VendorQuotationScreen> createState() => _VendorQuotationScreenState();
}

class _VendorQuotationScreenState extends State<VendorQuotationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static const _tabs = ['All', 'Draft', 'Sent', 'Accepted', 'Rejected'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        Provider.of<VendorDashboardProvider>(context, listen: false).fetchQuotations());
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  List<QuotationModel> _filter(List<QuotationModel> all, String tab) =>
      tab == 'All' ? all : all.where((q) => q.status == tab).toList();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VendorDashboardProvider>(context);
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Quotations', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabCtrl, isScrollable: true, tabAlignment: TabAlignment.start,
          labelColor: AppTheme.primary, unselectedLabelColor: AppTheme.textMuted,
          indicatorColor: AppTheme.primary,
          labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CreateQuotationScreen())),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: _tabs.map((tab) {
          final filtered = _filter(provider.quotations, tab);
          if (filtered.isEmpty) return _empty();
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filtered.length,
            itemBuilder: (_, i) => _card(context, filtered[i], provider),
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const CreateQuotationScreen())),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('New Quote', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _card(BuildContext ctx, QuotationModel q, VendorDashboardProvider provider) {
    final color = _statusColor(q.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg, borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.luxuryShadow,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(q.quotationNumber,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(q.customerName ?? 'Customer',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
              ])),
              _chip(q.status, color),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (q.items.isNotEmpty) ...[
                Text('Services:', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                ...q.items.map((i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Expanded(child: Text('• ${i.itemName}',
                        style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textDark))),
                    Text(_currency.format(i.subtotal),
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500)),
                  ]),
                )),
                const Divider(height: 16),
              ],
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Grand Total', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                  Text(_currency.format(q.grandTotal),
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('Valid Until', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                  Text(q.validUntil ?? '${q.validityDays} days',
                      style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500,
                          color: q.isExpiredByDate ? AppTheme.error : AppTheme.textDark)),
                ]),
              ]),
              if (q.isDraft) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await provider.sendQuotation(q.id);
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                          content: const Text('Quotation sent! 🎉'),
                          backgroundColor: AppTheme.success, behavior: SnackBarBehavior.floating));
                      }
                    },
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: Text('Send to Customer', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary, padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
              if (q.isSent) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    const Icon(Icons.timer_outlined, color: AppTheme.primary, size: 16),
                    const SizedBox(width: 8),
                    Text('Awaiting customer response...',
                        style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.primary)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => provider.withdrawQuotation(q.id),
                      child: Text('Withdraw', style: GoogleFonts.poppins(
                          fontSize: 11, color: AppTheme.error, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ),
              ],
            ]),
          ),
        ],
      ),
    );
  }

  Widget _chip(String status, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
    child: Text(status, style: GoogleFonts.poppins(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
  );

  Widget _empty() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Icon(Icons.request_quote_outlined, size: 56, color: AppTheme.accentLight),
    const SizedBox(height: 12),
    Text('No quotations', style: GoogleFonts.poppins(color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
  ]));

  Color _statusColor(String s) {
    switch (s) {
      case 'Accepted': return AppTheme.success;
      case 'Rejected': return AppTheme.error;
      case 'Sent': return AppTheme.primary;
      case 'Draft': return AppTheme.textMuted;
      case 'Withdrawn': return AppTheme.error;
      default: return AppTheme.warning;
    }
  }
}
