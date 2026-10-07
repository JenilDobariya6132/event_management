// lib/screens/vendor/vendor_packages_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/vendor_package_model.dart';
import '../../providers/vendor_dashboard_provider.dart';

class VendorPackagesScreen extends StatefulWidget {
  const VendorPackagesScreen({super.key});
  @override
  State<VendorPackagesScreen> createState() => _VendorPackagesScreenState();
}

class _VendorPackagesScreenState extends State<VendorPackagesScreen> {
  final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        Provider.of<VendorDashboardProvider>(context, listen: false).fetchPackages());
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VendorDashboardProvider>(context);
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Wedding Packages', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _sheet(context, provider)),
        ],
      ),
      body: provider.packages.isEmpty
          ? _empty()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.packages.length,
              itemBuilder: (_, i) => _pkgCard(context, provider.packages[i], provider),
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        onPressed: () => _sheet(context, provider),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Add Package', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _pkgCard(BuildContext ctx, VendorPackageModel pkg, VendorDashboardProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg, borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.luxuryShadow,
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          // Gradient header
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(pkg.packageName,
                      style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  if (pkg.duration != null)
                    Text(pkg.duration!,
                        style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.accentLight)),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  if (pkg.discountPercentage > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppTheme.success, borderRadius: BorderRadius.circular(10)),
                      child: Text('${pkg.discountPercentage.toStringAsFixed(0)}% OFF',
                          style: GoogleFonts.poppins(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  Text(_currency.format(pkg.discountedPrice),
                      style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.accentLight)),
                  if (pkg.discountPercentage > 0)
                    Text(_currency.format(pkg.packagePrice),
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.white60,
                            decoration: TextDecoration.lineThrough)),
                ]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (pkg.description != null)
                Text(pkg.description!, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 10),
              if (pkg.capacity != null)
                _chip(Icons.people, 'Up to ${pkg.capacity} guests'),
              const SizedBox(height: 10),
              if (pkg.includedServices.isNotEmpty) ...[
                Text('Includes:', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12)),
                const SizedBox(height: 6),
                ...pkg.includedServices.take(5).map((s) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    const Icon(Icons.check_rounded, color: AppTheme.success, size: 14),
                    const SizedBox(width: 6),
                    Text(s, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textDark)),
                  ]),
                )),
              ],
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [
                  Text('Available: ', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
                  Switch(
                    value: pkg.isAvailable, activeColor: AppTheme.success,
                    onChanged: (_) => provider.updatePackage({
                      'package_id': pkg.id, 'is_available': pkg.isAvailable ? 0 : 1,
                    }),
                  ),
                ]),
                Row(children: [
                  TextButton.icon(
                    onPressed: () => _sheet(ctx, provider, pkg: pkg),
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: Text('Edit', style: GoogleFonts.poppins(fontSize: 12)),
                    style: TextButton.styleFrom(foregroundColor: AppTheme.primary),
                  ),
                  TextButton.icon(
                    onPressed: () { provider.deletePackage(pkg.id); },
                    icon: const Icon(Icons.delete_outline, size: 15),
                    label: Text('Delete', style: GoogleFonts.poppins(fontSize: 12)),
                    style: TextButton.styleFrom(foregroundColor: AppTheme.error),
                  ),
                ]),
              ]),
            ]),
          ),
        ],
      ),
    );
  }

  void _sheet(BuildContext ctx, VendorDashboardProvider provider, {VendorPackageModel? pkg}) {
    final nameCtrl  = TextEditingController(text: pkg?.packageName ?? '');
    final descCtrl  = TextEditingController(text: pkg?.description ?? '');
    final priceCtrl = TextEditingController(text: pkg?.packagePrice.toStringAsFixed(0) ?? '');
    final discCtrl  = TextEditingController(text: pkg?.discountPercentage.toStringAsFixed(0) ?? '0');
    final durCtrl   = TextEditingController(text: pkg?.duration ?? '');
    final capCtrl   = TextEditingController(text: pkg?.capacity?.toString() ?? '');
    final serviceCtrl = TextEditingController();
    final services = List<String>.from(pkg?.includedServices ?? []);

    showModalBottomSheet(
      context: ctx, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (ctx2, setS) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom + 16, left: 16, right: 16, top: 20),
          child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(pkg == null ? 'Add Wedding Package' : 'Edit Package',
                style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, fontSize: 20)),
            const SizedBox(height: 14),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Package Name *')),
            const SizedBox(height: 10),
            TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description')),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Base Price (₹) *'))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: discCtrl, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Discount %'))),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextField(controller: durCtrl, decoration: const InputDecoration(labelText: 'Duration'))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: capCtrl, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Max Guests'))),
            ]),
            const SizedBox(height: 12),
            Text('Included Services', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
            Wrap(spacing: 6, runSpacing: 6, children: services.map((s) =>
                Chip(label: Text(s, style: GoogleFonts.poppins(fontSize: 11)),
                    onDeleted: () => setS(() => services.remove(s)))).toList()),
            Row(children: [
              Expanded(child: TextField(controller: serviceCtrl,
                  decoration: const InputDecoration(hintText: 'Add included service...'))),
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppTheme.primary),
                onPressed: () { if (serviceCtrl.text.isNotEmpty) setS(() { services.add(serviceCtrl.text.trim()); serviceCtrl.clear(); }); },
              ),
            ]),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;
                final data = {
                  'package_name': nameCtrl.text, 'description': descCtrl.text,
                  'package_price': double.tryParse(priceCtrl.text) ?? 0,
                  'discount_percentage': double.tryParse(discCtrl.text) ?? 0,
                  'duration': durCtrl.text, 'capacity': int.tryParse(capCtrl.text),
                  'included_services': services,
                  if (pkg != null) 'package_id': pkg.id,
                };
                Navigator.pop(ctx2);
                if (pkg == null) {
                  await provider.addPackage(data);
                } else {
                  await provider.updatePackage(data);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: Text(pkg == null ? 'Create Package' : 'Update Package',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
            )),
            const SizedBox(height: 20),
          ])),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 12, color: AppTheme.primary),
      const SizedBox(width: 4),
      Text(text, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.primary)),
    ]),
  );

  Widget _empty() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Icon(Icons.inventory_2_rounded, size: 64, color: AppTheme.accentLight),
    const SizedBox(height: 12),
    Text('No Packages Created', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
    Text('Bundle your services into attractive packages', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
  ]));
}
