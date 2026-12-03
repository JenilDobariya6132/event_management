// lib/screens/admin/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/admin_stats_model.dart';
import '../../providers/admin_provider.dart';
import 'admin_shared.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final stats = admin.stats;

    return RefreshIndicator(
      onRefresh: admin.loadDashboard,
      color: AppTheme.primary,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Greeting
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome back,', style: GoogleFonts.poppins(
                  fontSize: 13, color: AppTheme.accentLight)),
                const SizedBox(height: 2),
                Text(admin.adminName, style: GoogleFonts.playfairDisplay(
                  fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text(admin.adminRoleTitle, style: GoogleFonts.poppins(
                  fontSize: 12, color: AppTheme.accentLight)),
              ],
            ),
          ),

          const SizedBox(height: 20),

          if (stats == null && admin.isLoading) const AdminLoading(),

          if (stats == null && !admin.isLoading && admin.error != null)
            AdminMessageBox(text: admin.error!),

          if (stats != null) ...[
            Text('Overview', style: GoogleFonts.playfairDisplay(
              fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = (constraints.maxWidth - 12) / 2;
                final items = <_StatItem>[
                  _StatItem('Total Customers', stats.totalCustomers.toString(),
                      Icons.people_alt_rounded, AppTheme.primary),
                  _StatItem('Active Vendors', stats.totalVendors.toString(),
                      Icons.storefront_rounded, AppTheme.accent),
                  _StatItem('Pending Approvals', stats.pendingVendors.toString(),
                      Icons.hourglass_top_rounded, AppTheme.warning),
                  _StatItem('Total Bookings', stats.totalBookings.toString(),
                      Icons.event_note_rounded, AppTheme.primaryLight),
                  _StatItem('Total Revenue', formatCurrency(stats.totalRevenue),
                      Icons.payments_rounded, AppTheme.success),
                ];

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: items
                      .map((item) => SizedBox(
                            width: cardWidth,
                            child: _StatCard(item: item),
                          ))
                      .toList(),
                );
              },
            ),
          ],

          const SizedBox(height: 28),

          Text('Recent Bookings', style: GoogleFonts.playfairDisplay(
            fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primary)),
          const SizedBox(height: 12),

          if (admin.recentBookings.isEmpty)
            AdminMessageBox(
              text: stats == null
                  ? 'Pull down to load dashboard data.'
                  : 'No bookings recorded yet.',
            )
          else
            ...admin.recentBookings.map((b) => _RecentBookingCard(booking: b)),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _StatItem {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  _StatItem(this.label, this.value, this.icon, this.color);
}

class _StatCard extends StatelessWidget {
  final _StatItem item;

  const _StatCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.08)),
        boxShadow: AppTheme.luxuryShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, size: 20, color: item.color),
          ),
          const SizedBox(height: 12),
          Text(item.value, style: GoogleFonts.poppins(
            fontSize: 19, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
          const SizedBox(height: 2),
          Text(item.label, style: GoogleFonts.poppins(
            fontSize: 12, color: AppTheme.textMuted)),
        ],
      ),
    );
  }
}

class _RecentBookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;

  const _RecentBookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text((booking['booking_number'] ?? 'Booking').toString(),
                    style: GoogleFonts.poppins(
                        fontSize: 14, fontWeight: FontWeight.w600,
                        color: AppTheme.textDark)),
                const SizedBox(height: 4),
                Text('${booking['customer_name'] ?? ''} • ${booking['business_name'] ?? ''}',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppTheme.textMuted)),
                const SizedBox(height: 4),
                Text(
                  '${booking['wedding_date'] ?? ''}  •  ${formatCurrency(booking['total_price'])}',
                  style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(status: (booking['status'] ?? 'Pending').toString()),
        ],
      ),
    );
  }
}
