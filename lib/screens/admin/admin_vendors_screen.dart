// lib/screens/admin/admin_vendors_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/admin_provider.dart';
import 'admin_shared.dart';

class AdminVendorsScreen extends StatefulWidget {
  const AdminVendorsScreen({super.key});

  @override
  State<AdminVendorsScreen> createState() => _AdminVendorsScreenState();
}

class _AdminVendorsScreenState extends State<AdminVendorsScreen> {
  static const List<Map<String, String>> _filters = [
    {'label': 'All', 'value': ''},
    {'label': 'Pending', 'value': 'pending'},
    {'label': 'Approved', 'value': 'approved'},
    {'label': 'Rejected', 'value': 'rejected'},
  ];

  String _filter = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Provider.of<AdminProvider>(context, listen: false).loadVendors();
    });
  }

  Future<void> _refresh() {
    return Provider.of<AdminProvider>(context, listen: false)
        .loadVendors(status: _filter.isEmpty ? null : _filter);
  }

  void _applyFilter(String value) {
    setState(() => _filter = value);
    Provider.of<AdminProvider>(context, listen: false)
        .loadVendors(status: value.isEmpty ? null : value);
  }

  Future<void> _updateStatus(Map<String, dynamic> vendor, String action) async {
    final name = (vendor['business_name'] ?? 'this vendor').toString();
    final isApprove = action == 'approve';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(isApprove ? 'Approve Vendor' : 'Reject Vendor',
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.bold, color: AppTheme.primary)),
        content: Text('${isApprove ? 'Approve' : 'Reject'} $name?',
            style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textMuted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.poppins(color: AppTheme.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isApprove ? 'Approve' : 'Reject',
                style: GoogleFonts.poppins(
                    color: isApprove ? AppTheme.success : AppTheme.error,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final admin = Provider.of<AdminProvider>(context, listen: false);
    final ok = await admin.updateVendorStatus(parseInt(vendor['id']), action);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        ok ? '$name ${isApprove ? 'approved' : 'rejected'}.' : (admin.error ?? 'Update failed.'),
        style: GoogleFonts.poppins(color: Colors.white),
      ),
      backgroundColor: ok ? AppTheme.success : AppTheme.error,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final vendors = admin.vendors;

    return Column(
      children: [
        // Status filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: _filters.map((f) {
              final selected = _filter == f['value'];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f['label']!,
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : AppTheme.primary)),
                  selected: selected,
                  onSelected: (_) => _applyFilter(f['value']!),
                  backgroundColor: AppTheme.roseLight,
                  selectedColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  side: BorderSide(color: AppTheme.primary.withValues(alpha: 0.2)),
                  showCheckmark: false,
                ),
              );
            }).toList(),
          ),
        ),

        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            color: AppTheme.primary,
            child: _buildBody(admin, vendors),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(AdminProvider admin, List<Map<String, dynamic>> vendors) {
    if (vendors.isEmpty && admin.isLoading) {
      return ListView(children: const [AdminLoading()]);
    }

    if (vendors.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AdminMessageBox(text: admin.error ?? 'No vendors found.'),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: vendors.length,
      itemBuilder: (context, i) {
        final v = vendors[i];
        final status = (v['status'] ?? 'pending').toString();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.08)),
            boxShadow: AppTheme.luxuryShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text((v['business_name'] ?? '').toString(),
                            style: GoogleFonts.poppins(
                                fontSize: 15, fontWeight: FontWeight.w600,
                                color: AppTheme.textDark)),
                        const SizedBox(height: 2),
                        Text((v['category_name'] ?? '').toString(),
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                  StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: 10),
              _line(Icons.person_outline, (v['owner_name'] ?? '').toString()),
              _line(Icons.email_outlined, (v['email'] ?? '').toString()),
              _line(Icons.location_on_outlined, (v['city'] ?? '').toString()),
              _line(Icons.currency_rupee, formatCurrency(v['starting_price'])),

              if (status == 'pending') ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _updateStatus(v, 'reject'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.error,
                          side: const BorderSide(color: AppTheme.error),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('Reject', style: GoogleFonts.poppins(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _updateStatus(v, 'approve'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.success,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('Approve', style: GoogleFonts.poppins(
                            fontSize: 13, fontWeight: FontWeight.w600,
                            color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _line(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppTheme.textMuted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
          ),
        ],
      ),
    );
  }
}
