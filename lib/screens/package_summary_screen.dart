// lib/screens/package_summary_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/custom_package_provider.dart';
import '../widgets/selected_service_card.dart';
import '../widgets/budget_progress_widget.dart';
import '../widgets/package_price_summary.dart';

class PackageSummaryScreen extends StatefulWidget {
  final bool isEmbedded;
  final VoidCallback? onContinue;

  const PackageSummaryScreen({super.key, this.isEmbedded = false, this.onContinue});

  @override
  State<PackageSummaryScreen> createState() => _PackageSummaryScreenState();
}

class _PackageSummaryScreenState extends State<PackageSummaryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = Provider.of<CustomPackageProvider>(context, listen: false);
      if (p.activePackage != null) p.calculateTotal();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CustomPackageProvider>(context);
    final pkg      = provider.activePackage;
    final services = provider.activeServices;
    final summary  = provider.summary;

    if (pkg == null) {
      return const Center(
        child: Text('No active package. Start by creating a package from the Home Screen.'),
      );
    }

    final content = RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: () => provider.calculateTotal(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Package title card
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
                  Text(
                    pkg.packageName,
                    style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.calendar_today_rounded, size: 14, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text(pkg.weddingDate, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
                    const SizedBox(width: 16),
                    const Icon(Icons.location_on_rounded, size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    Expanded(child: Text(pkg.weddingLocation, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70), overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.groups_rounded, size: 14, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text('${pkg.guestCount} guests', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
                    const SizedBox(width: 16),
                    Text('ID: ${pkg.packageUid}', style: GoogleFonts.poppins(fontSize: 10, color: Colors.white54)),
                  ]),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      pkg.status,
                      style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Budget indicator
            BudgetProgressWidget(budget: pkg.budget, grandTotal: summary.grandTotal),
            const SizedBox(height: 16),

            // Selected services
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Selected Services (${services.length})',
                  style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (services.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.add_shopping_cart_rounded, size: 48, color: AppTheme.primary.withValues(alpha: 0.3)),
                    const SizedBox(height: 12),
                    Text('No services selected yet', style: GoogleFonts.poppins(color: AppTheme.textMuted)),
                    const SizedBox(height: 8),
                    Text('Go back and select vendors from each category.', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted), textAlign: TextAlign.center),
                  ],
                ),
              )
            else
              ...services.map((svc) => SelectedServiceCard(
                service: svc,
                onRemove: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text('Remove Service', style: GoogleFonts.playfairDisplay()),
                      content: Text('Remove "${svc.serviceName}" from your package?', style: GoogleFonts.poppins(fontSize: 13)),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
                          child: const Text('Remove'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    await provider.removeService(svc.id);
                  }
                },
              )),

            const SizedBox(height: 20),

            // Price summary
            if (services.isNotEmpty) PackagePriceSummary(summary: summary),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );

    if (widget.isEmbedded) {
      return Stack(
        children: [
          content,
          // Sticky bottom CTA
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.1), blurRadius: 16, offset: const Offset(0, -4))],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Grand Total', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                          Text(_fmt(summary.grandTotal), style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                        ],
                      ),
                    ),
                    if (services.isNotEmpty)
                      ElevatedButton.icon(
                        onPressed: widget.onContinue,
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Request Quote'),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Standalone screen
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Package Summary', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
      ),
      body: content,
      bottomNavigationBar: services.isNotEmpty
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                color: AppTheme.cardBg,
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Request Quote from Vendors'),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                ),
              ),
            )
          : null,
    );
  }

  String _fmt(double v) {
    if (v >= 10000000) return '₹${(v / 10000000).toStringAsFixed(2)} Cr';
    if (v >= 100000) return '₹${(v / 100000).toStringAsFixed(2)} L';
    return '₹${v.toStringAsFixed(0)}';
  }
}
