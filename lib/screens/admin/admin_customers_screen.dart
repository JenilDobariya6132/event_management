// lib/screens/admin/admin_customers_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/admin_provider.dart';
import 'admin_shared.dart';

class AdminCustomersScreen extends StatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  State<AdminCustomersScreen> createState() => _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends State<AdminCustomersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Provider.of<AdminProvider>(context, listen: false).loadCustomers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final customers = admin.customers;

    return RefreshIndicator(
      onRefresh: admin.loadCustomers,
      color: AppTheme.primary,
      child: _buildBody(admin, customers),
    );
  }

  Widget _buildBody(AdminProvider admin, List<Map<String, dynamic>> customers) {
    if (customers.isEmpty && admin.isLoading) {
      return ListView(children: const [AdminLoading()]);
    }

    if (customers.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AdminMessageBox(text: admin.error ?? 'No customers registered yet.'),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: customers.length,
      itemBuilder: (context, i) {
        final c = customers[i];
        final weddingDate = (c['wedding_date'] ?? '').toString();
        final bride = (c['bride_name'] ?? '').toString();
        final groom = (c['groom_name'] ?? '').toString();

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
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                    child: Text(
                      _initials((c['full_name'] ?? '').toString()),
                      style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: AppTheme.primary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text((c['full_name'] ?? '').toString(),
                            style: GoogleFonts.poppins(
                                fontSize: 15, fontWeight: FontWeight.w600,
                                color: AppTheme.textDark)),
                        const SizedBox(height: 2),
                        Text((c['email'] ?? '').toString(),
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                  StatusBadge(status: (c['status'] ?? 'active').toString()),
                ],
              ),
              const SizedBox(height: 10),
              if ((c['phone'] ?? '').toString().isNotEmpty)
                _line(Icons.phone_outlined, (c['phone'] ?? '').toString()),
              if (bride.isNotEmpty || groom.isNotEmpty)
                _line(Icons.favorite_border, '$bride & $groom'),
              if (weddingDate.isNotEmpty)
                _line(Icons.event_outlined, weddingDate),
              if ((c['location'] ?? '').toString().isNotEmpty)
                _line(Icons.location_on_outlined, (c['location'] ?? '').toString()),
            ],
          ),
        );
      },
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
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
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
          ),
        ],
      ),
    );
  }
}
