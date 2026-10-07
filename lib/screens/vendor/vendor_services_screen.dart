// lib/screens/vendor/vendor_services_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/vendor_service_model.dart';
import '../../providers/vendor_dashboard_provider.dart';

class VendorServicesScreen extends StatefulWidget {
  const VendorServicesScreen({super.key});
  @override
  State<VendorServicesScreen> createState() => _VendorServicesScreenState();
}

class _VendorServicesScreenState extends State<VendorServicesScreen> {
  final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        Provider.of<VendorDashboardProvider>(context, listen: false).fetchServices());
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VendorDashboardProvider>(context);
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('My Services', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _addEditServiceSheet(context, provider),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : provider.services.isEmpty
              ? _empty()
              : RefreshIndicator(
                  onRefresh: () => provider.fetchServices(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.services.length,
                    itemBuilder: (_, i) => _serviceCard(context, provider.services[i], provider),
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        onPressed: () => _addEditServiceSheet(context, provider),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Add Service', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _serviceCard(BuildContext ctx, VendorServiceModel s, VendorDashboardProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg, borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.luxuryShadow,
        border: Border.all(color: s.isActive
            ? AppTheme.primary.withValues(alpha: 0.2) : AppTheme.textMuted.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          // Image header
          if (s.images.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: Image.network(s.images.first, height: 140, width: double.infinity,
                  fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(height: 60)),
            ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(s.serviceName,
                    style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, fontSize: 16))),
                Switch(
                  value: s.isActive, activeColor: AppTheme.success,
                  onChanged: (_) => provider.toggleService(s.id),
                ),
              ]),
              Text(s.categoryName ?? '', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
              if (s.description != null) ...[
                const SizedBox(height: 6),
                Text(s.description!, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textDark),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 10),
              // Details chips
              Wrap(spacing: 6, runSpacing: 6, children: [
                if (s.duration != null) _chip(Icons.schedule, s.duration!),
                if (s.capacity != null) _chip(Icons.people, '${s.capacity} guests'),
                _chip(Icons.currency_rupee, 'From ${_currency.format(s.startingPrice)}'),
              ]),
              if (s.features.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: s.features.take(4).map((f) =>
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppTheme.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6)),
                        child: Text(f, style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.success)))).toList()),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _addEditServiceSheet(ctx, provider, service: s),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: Text('Edit', style: GoogleFonts.poppins(fontSize: 13)),
                    style: TextButton.styleFrom(foregroundColor: AppTheme.primary),
                  ),
                  TextButton.icon(
                    onPressed: () => _deleteDialog(ctx, s, provider),
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: Text('Delete', style: GoogleFonts.poppins(fontSize: 13)),
                    style: TextButton.styleFrom(foregroundColor: AppTheme.error),
                  ),
                ],
              ),
            ]),
          ),
        ],
      ),
    );
  }

  void _addEditServiceSheet(BuildContext ctx, VendorDashboardProvider provider,
      {VendorServiceModel? service}) {
    final nameCtrl  = TextEditingController(text: service?.serviceName ?? '');
    final descCtrl  = TextEditingController(text: service?.description ?? '');
    final priceCtrl = TextEditingController(text: service?.startingPrice.toStringAsFixed(0) ?? '');
    final durCtrl   = TextEditingController(text: service?.duration ?? '');
    final capCtrl   = TextEditingController(text: service?.capacity?.toString() ?? '');
    int catId = service?.categoryId ?? 1;
    final featureCtrl = TextEditingController();
    final features = List<String>.from(service?.features ?? []);

    showModalBottomSheet(
      context: ctx, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (ctx2, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom, left: 16, right: 16, top: 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(service == null ? 'Add New Service' : 'Edit Service',
                    style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, fontSize: 20)),
                const SizedBox(height: 16),
                TextField(controller: nameCtrl, style: GoogleFonts.poppins(fontSize: 13),
                    decoration: const InputDecoration(labelText: 'Service Name *')),
                const SizedBox(height: 10),
                TextField(controller: descCtrl, maxLines: 3, style: GoogleFonts.poppins(fontSize: 13),
                    decoration: const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number,
                      style: GoogleFonts.poppins(fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Starting Price (₹) *'))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: durCtrl, style: GoogleFonts.poppins(fontSize: 13),
                      decoration: const InputDecoration(labelText: 'Duration (e.g. 1 Day)'))),
                ]),
                const SizedBox(height: 10),
                TextField(controller: capCtrl, keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: const InputDecoration(labelText: 'Max Capacity (guests)')),
                const SizedBox(height: 12),
                Text('Features', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
                Wrap(spacing: 6, runSpacing: 6, children: features.map((f) =>
                    Chip(label: Text(f, style: GoogleFonts.poppins(fontSize: 11)),
                        onDeleted: () => setModalState(() => features.remove(f)),
                        backgroundColor: AppTheme.primary.withValues(alpha: 0.1))).toList()),
                Row(children: [
                  Expanded(child: TextField(controller: featureCtrl, style: GoogleFonts.poppins(fontSize: 13),
                      decoration: const InputDecoration(hintText: 'Add feature...'))),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: AppTheme.primary),
                    onPressed: () {
                      if (featureCtrl.text.isNotEmpty) {
                        setModalState(() { features.add(featureCtrl.text.trim()); featureCtrl.clear(); });
                      }
                    },
                  ),
                ]),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;
                      final data = {
                        'service_name': nameCtrl.text, 'description': descCtrl.text,
                        'starting_price': double.tryParse(priceCtrl.text) ?? 0,
                        'duration': durCtrl.text, 'capacity': int.tryParse(capCtrl.text),
                        'category_id': catId, 'features': features,
                        if (service != null) 'service_id': service.id,
                      };
                      Navigator.pop(ctx2);
                      if (service == null) { await provider.addService(data); }
                      else { await provider.updateService(data); }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary, padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(service == null ? 'Add Service' : 'Update Service',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _deleteDialog(BuildContext ctx, VendorServiceModel s, VendorDashboardProvider provider) {
    showDialog(context: ctx, builder: (_) => AlertDialog(
      title: Text('Delete Service?', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
      content: Text('Delete "${s.serviceName}"? This cannot be undone.', style: GoogleFonts.poppins(fontSize: 13)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
          onPressed: () { Navigator.pop(ctx); provider.deleteService(s.id); },
          child: const Text('Delete', style: TextStyle(color: Colors.white)),
        ),
      ],
    ));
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
    const Icon(Icons.add_business_rounded, size: 64, color: AppTheme.accentLight),
    const SizedBox(height: 12),
    Text('No Services Added', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
    Text('Add your first service to start receiving bookings',
        style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
  ]));
}
