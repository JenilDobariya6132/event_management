// lib/screens/vendor/vendor_earnings_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/vendor_dashboard_provider.dart';

class VendorEarningsScreen extends StatefulWidget {
  const VendorEarningsScreen({super.key});

  @override
  State<VendorEarningsScreen> createState() => _VendorEarningsScreenState();
}

class _VendorEarningsScreenState extends State<VendorEarningsScreen> {
  final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  String _period = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        Provider.of<VendorDashboardProvider>(context, listen: false).fetchEarnings());
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VendorDashboardProvider>(context);
    final stats = provider.earningsStats;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Earnings & Revenue',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<String>(
            initialValue: _period,
            onSelected: (v) { setState(() => _period = v); provider.fetchEarnings(period: v); },
            itemBuilder: (_) => [
              _menuItem('all', 'All Time'),
              _menuItem('year', 'This Year'),
              _menuItem('month', 'This Month'),
              _menuItem('week', 'This Week'),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                Text({'all': 'All Time', 'year': 'Year', 'month': 'Month', 'week': 'Week'}[_period] ?? 'All',
                    style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.primary)),
                const Icon(Icons.arrow_drop_down, color: AppTheme.primary),
              ]),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.fetchEarnings(period: _period),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero earnings card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Revenue', style: GoogleFonts.poppins(
                        fontSize: 13, color: Colors.white70)),
                    Text(_currency.format(stats?['total_revenue'] ?? 0),
                        style: GoogleFonts.playfairDisplay(
                            fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.accentLight)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _heroStat('Received', _currency.format(stats?['received_amount'] ?? 0), Colors.greenAccent),
                        _heroStat('Pending', _currency.format(stats?['pending_amount'] ?? 0), Colors.orangeAccent),
                        _heroStat('Avg Booking', _currency.format(stats?['avg_booking_value'] ?? 0), Colors.white),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Stats grid
              _sectionTitle('Booking Statistics'),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _statCard('Total Bookings', '${stats?['total_bookings'] ?? 0}',
                    Icons.book_online_rounded, AppTheme.primary)),
                const SizedBox(width: 12),
                Expanded(child: _statCard('Completed Events', '${stats?['completed_events'] ?? 0}',
                    Icons.celebration_rounded, AppTheme.success)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _statCard('Avg Rating', '${provider.avgRating.toStringAsFixed(1)} ⭐',
                    Icons.star_rounded, const Color(0xFFF4B400))),
                const SizedBox(width: 12),
                Expanded(child: _statCard('Total Reviews', '${provider.totalReviews}',
                    Icons.rate_review_rounded, const Color(0xFF7B4DB1))),
              ]),
              const SizedBox(height: 20),

              // Monthly revenue chart (bar visualization)
              if (provider.monthlyRevenue.isNotEmpty) ...[
                _sectionTitle('Monthly Revenue'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.glassCardDecoration,
                  child: Column(
                    children: [
                      ...provider.monthlyRevenue.map((m) {
                        final rev = (m['revenue'] as num?)?.toDouble() ?? 0;
                        final maxRev = provider.monthlyRevenue.fold(0.0,
                            (max, e) => ((e['revenue'] as num?)?.toDouble() ?? 0) > max
                                ? (e['revenue'] as num?)?.toDouble() ?? 0 : max);
                        final pct = maxRev > 0 ? rev / maxRev : 0.0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(children: [
                            SizedBox(width: 60, child: Text(m['month_label'] ?? '',
                                style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted))),
                            Expanded(
                              child: Stack(children: [
                                Container(height: 20, decoration: BoxDecoration(
                                  color: AppTheme.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(4))),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 600),
                                  height: 20, width: (MediaQuery.of(context).size.width - 180) * pct,
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ]),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(width: 70, child: Text(_currency.format(rev),
                                style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600,
                                    color: AppTheme.primary), textAlign: TextAlign.right)),
                          ]),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Transaction history
              if (provider.transactions.isNotEmpty) ...[
                _sectionTitle('Transaction History'),
                const SizedBox(height: 12),
                ...provider.transactions.take(10).map((t) => _transactionRow(t)),
              ],

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroStat(String label, String value, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 10, color: Colors.white60)),
      Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
    ],
  );

  Widget _statCard(String label, String value, IconData icon, Color color) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppTheme.cardBg, borderRadius: BorderRadius.circular(14),
      boxShadow: AppTheme.luxuryShadow,
    ),
    child: Row(children: [
      Container(width: 38, height: 38,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20)),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted)),
      ]),
    ]),
  );

  Widget _transactionRow(Map<String, dynamic> t) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppTheme.cardBg, borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppTheme.success.withValues(alpha: 0.2)),
    ),
    child: Row(children: [
      const Icon(Icons.payment_rounded, color: AppTheme.success, size: 20),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t['booking_number'] ?? '', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
        Text(t['customer_name'] ?? '', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
      ])),
      Text(_currency.format((t['amount'] as num?)?.toDouble() ?? 0),
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppTheme.success)),
    ]),
  );

  Widget _sectionTitle(String t) => Text(t, style: GoogleFonts.playfairDisplay(
      fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.textDark));

  PopupMenuItem<String> _menuItem(String value, String label) =>
      PopupMenuItem(value: value, child: Text(label, style: GoogleFonts.poppins(fontSize: 14)));
}
