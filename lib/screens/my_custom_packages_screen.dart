// lib/screens/my_custom_packages_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/custom_package_provider.dart';
import '../models/custom_package_model.dart';
import 'custom_package_screen.dart';
import 'package_summary_screen.dart';
import 'compare_packages_screen.dart';
import 'package_invoice_screen.dart';

class MyCustomPackagesScreen extends StatefulWidget {
  const MyCustomPackagesScreen({super.key});

  @override
  State<MyCustomPackagesScreen> createState() => _MyCustomPackagesScreenState();
}

class _MyCustomPackagesScreenState extends State<MyCustomPackagesScreen> {
  String _filterStatus = 'All';
  final Set<int> _selectedForCompare = {};

  static const _statuses = ['All', 'Draft', 'Quote Requested', 'Confirmed', 'Completed', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CustomPackageProvider>(context, listen: false).fetchPackages();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CustomPackageProvider>(context);
    final allPkgs  = provider.packages;
    final filtered = _filterStatus == 'All'
        ? allPkgs
        : allPkgs.where((p) => p.status == _filterStatus).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('My Customized Packages', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        actions: [
          if (_selectedForCompare.length >= 2)
            TextButton.icon(
              onPressed: _compareSelected,
              icon: const Icon(Icons.compare_arrows_rounded, color: AppTheme.primary),
              label: Text('Compare (${_selectedForCompare.length})', style: GoogleFonts.poppins(color: AppTheme.primary, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Provider.of<CustomPackageProvider>(context, listen: false).startNewPackage();
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CustomPackageScreen()));
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Package'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Stats Banner
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                _StatChip(label: 'Total', count: allPkgs.length, color: AppTheme.primary),
                const SizedBox(width: 8),
                _StatChip(label: 'Draft', count: allPkgs.where((p) => p.isDraft).length, color: AppTheme.textMuted),
                const SizedBox(width: 8),
                _StatChip(label: 'Confirmed', count: allPkgs.where((p) => p.isConfirmed).length, color: AppTheme.success),
                const SizedBox(width: 8),
                _StatChip(label: 'Quoted', count: allPkgs.where((p) => p.isQuoteRequested).length, color: AppTheme.warning),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Status filter chips
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _statuses.length,
              itemBuilder: (_, i) {
                final s        = _statuses[i];
                final selected = _filterStatus == s;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s, style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: selected ? FontWeight.bold : FontWeight.w500, color: selected ? Colors.white : AppTheme.primary)),
                    selected: selected,
                    selectedColor: AppTheme.primary,
                    backgroundColor: AppTheme.roseLight,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    side: BorderSide(color: selected ? AppTheme.primary : AppTheme.accent.withValues(alpha: 0.3)),
                    onSelected: (v) { if (v) setState(() => _filterStatus = s); },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          // Compare tip
          if (_selectedForCompare.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 15, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    '${_selectedForCompare.length} selected for comparison. Select 2 or more, then tap Compare.',
                    style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.primary),
                  ),
                ],
              ),
            ),
          // Package list
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                : filtered.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        color: AppTheme.primary,
                        onRefresh: () => provider.fetchPackages(),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => _PackageListCard(
                            package: filtered[i],
                            isSelectedForCompare: _selectedForCompare.contains(filtered[i].id),
                            onToggleCompare: () => setState(() {
                              if (_selectedForCompare.contains(filtered[i].id)) {
                                _selectedForCompare.remove(filtered[i].id);
                              } else {
                                _selectedForCompare.add(filtered[i].id);
                              }
                            }),
                            onTap: () => _openPackage(filtered[i]),
                            onDelete: () => _deletePackage(filtered[i]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _openPackage(CustomPackageModel pkg) {
    final provider = Provider.of<CustomPackageProvider>(context, listen: false);
    provider.setActivePackage(pkg);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PackageSummaryScreen()));
  }

  void _compareSelected() {
    final provider = Provider.of<CustomPackageProvider>(context, listen: false);
    final pkgs = provider.packages.where((p) => _selectedForCompare.contains(p.id)).toList();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ComparePackagesScreen(packages: pkgs),
    ));
  }

  Future<void> _deletePackage(CustomPackageModel pkg) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Package?', style: GoogleFonts.playfairDisplay()),
        content: Text('Delete "${pkg.packageName}"? This cannot be undone.', style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await Provider.of<CustomPackageProvider>(context, listen: false).deletePackage(pkg.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Package deleted.'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.card_giftcard_rounded, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text('No Custom Packages Yet', style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
          const SizedBox(height: 8),
          Text('Build your dream wedding package\nby selecting from 20+ service categories.', textAlign: TextAlign.center, style: GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Provider.of<CustomPackageProvider>(context, listen: false).startNewPackage();
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CustomPackageScreen()));
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Build Custom Package'),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
          ),
        ],
      ),
    );
  }
}

// ─── Package List Card ────────────────────────────────────────────
class _PackageListCard extends StatelessWidget {
  final CustomPackageModel package;
  final bool isSelectedForCompare;
  final VoidCallback onToggleCompare;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PackageListCard({
    required this.package,
    required this.isSelectedForCompare,
    required this.onToggleCompare,
    required this.onTap,
    required this.onDelete,
  });

  Color _statusColor(String s) {
    switch (s) {
      case 'Confirmed': return AppTheme.success;
      case 'Completed': return AppTheme.primary;
      case 'Cancelled': return AppTheme.error;
      case 'Quote Requested': return AppTheme.warning;
      case 'Draft': return AppTheme.textMuted;
      default: return AppTheme.accent;
    }
  }

  String _fmtPrice(double v) {
    if (v >= 10000000) return '₹${(v / 10000000).toStringAsFixed(2)}Cr';
    if (v >= 100000) return '₹${(v / 100000).toStringAsFixed(2)}L';
    return '₹${v.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(package.status);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelectedForCompare ? AppTheme.primary : AppTheme.primary.withValues(alpha: 0.1),
            width: isSelectedForCompare ? 2 : 1,
          ),
          boxShadow: AppTheme.luxuryShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Compare checkbox
                  GestureDetector(
                    onTap: onToggleCompare,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isSelectedForCompare ? AppTheme.primary : Colors.transparent,
                        border: Border.all(color: isSelectedForCompare ? AppTheme.primary : AppTheme.textMuted.withValues(alpha: 0.4), width: 1.5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: isSelectedForCompare ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      package.packageName,
                      style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(package.status, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(children: [
                const Icon(Icons.calendar_today_rounded, size: 13, color: AppTheme.textMuted),
                const SizedBox(width: 6),
                Text(package.weddingDate, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
                const SizedBox(width: 14),
                const Icon(Icons.location_on_outlined, size: 13, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Expanded(child: Text(package.weddingLocation, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted), overflow: TextOverflow.ellipsis)),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.groups_outlined, size: 13, color: AppTheme.textMuted),
                const SizedBox(width: 6),
                Text('${package.guestCount} guests', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
                const SizedBox(width: 14),
                const Icon(Icons.layers_rounded, size: 13, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text('${package.serviceCount} services', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
              ]),
              const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Grand Total', style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted)),
                      Text(_fmtPrice(package.grandTotal), style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: package.isOverBudget ? AppTheme.error : AppTheme.primary)),
                      if (package.isOverBudget)
                        Text('Over budget!', style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.error, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => PackageInvoiceScreen(package: package),
                        )),
                        icon: const Icon(Icons.receipt_long_rounded, color: AppTheme.primary),
                        tooltip: 'Invoice',
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.roseLight,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
                        tooltip: 'Delete',
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.error.withValues(alpha: 0.08),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatChip({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$count', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(width: 4),
          Text(label, style: GoogleFonts.poppins(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}
