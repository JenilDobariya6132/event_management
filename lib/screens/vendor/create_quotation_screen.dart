// lib/screens/vendor/create_quotation_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/custom_package_request_model.dart';
import '../../models/quotation_model.dart';
import '../../providers/vendor_dashboard_provider.dart';

class CreateQuotationScreen extends StatefulWidget {
  final CustomPackageRequestModel? request;
  final int? customerId;
  const CreateQuotationScreen({super.key, this.request, this.customerId});

  @override
  State<CreateQuotationScreen> createState() => _CreateQuotationScreenState();
}

class _CreateQuotationScreenState extends State<CreateQuotationScreen> {
  final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  final _notesCtrl  = TextEditingController();
  final _termsCtrl  = TextEditingController(text: '50% advance payment required. Remaining 50% on event day.');
  final _payTermCtrl = TextEditingController(text: '50% advance + 50% before event');
  int _validityDays = 7;
  double _additionalCharges = 0;
  double _discountAmount = 0;
  double _taxAmount = 0;

  final List<Map<String, dynamic>> _items = [];
  final _itemNameCtrl = TextEditingController();
  final _itemDescCtrl = TextEditingController();
  final _itemQtyCtrl  = TextEditingController(text: '1');
  final _itemPriceCtrl = TextEditingController();

  double get _subtotal => _items.fold(0, (s, i) => s + (i['subtotal'] as double));
  double get _grandTotal => _subtotal + _additionalCharges - _discountAmount + _taxAmount;

  @override
  void initState() {
    super.initState();
    // Pre-fill with estimated price if from request
    if (widget.request != null && widget.request!.estimatedPrice > 0) {
      _items.add({
        'item_name': '${widget.request!.categoryName} Service - ${widget.request!.packageName}',
        'description': widget.request!.customDescription ?? '',
        'quantity': 1,
        'unit_price': widget.request!.estimatedPrice,
        'subtotal': widget.request!.estimatedPrice,
      });
    }
  }

  void _addItem() {
    final name  = _itemNameCtrl.text.trim();
    final price = double.tryParse(_itemPriceCtrl.text.trim()) ?? 0;
    final qty   = int.tryParse(_itemQtyCtrl.text.trim()) ?? 1;
    if (name.isEmpty || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Item name and price required'), backgroundColor: AppTheme.error));
      return;
    }
    setState(() {
      _items.add({
        'item_name': name,
        'description': _itemDescCtrl.text.trim(),
        'quantity': qty,
        'unit_price': price,
        'subtotal': qty * price,
      });
      _itemNameCtrl.clear();
      _itemDescCtrl.clear();
      _itemQtyCtrl.text = '1';
      _itemPriceCtrl.clear();
    });
  }

  Future<void> _submit({bool sendNow = false}) async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Add at least one item'), backgroundColor: AppTheme.error));
      return;
    }
    final provider = Provider.of<VendorDashboardProvider>(context, listen: false);

    // Determine customerId
    int? cId = widget.customerId;
    if (cId == null && widget.request != null) {
      // Will be resolved server-side via package lookup
      cId = 1; // placeholder
    }

    final data = {
      'customer_id': cId ?? 1,
      'items': _items,
      'additional_charges': _additionalCharges,
      'discount_amount': _discountAmount,
      'tax_amount': _taxAmount,
      'payment_terms': _payTermCtrl.text,
      'validity_days': _validityDays,
      'notes': _notesCtrl.text,
      'terms_conditions': _termsCtrl.text,
      'quotation_type': widget.request != null ? 'custom_package' : 'inquiry',
      if (widget.request != null) 'package_service_id': widget.request!.id,
      if (widget.request != null) 'custom_package_id': widget.request!.packageId,
    };

    final ok = await provider.createQuotation(data);
    if (!mounted) return;

    if (ok) {
      if (sendNow) {
        // Send the last created quotation
        final latest = provider.quotations.isNotEmpty ? provider.quotations.first : null;
        if (latest != null) await provider.sendQuotation(latest.id);
        if (!mounted) return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(sendNow ? 'Quotation sent to customer! 🎉' : 'Quotation saved as draft.'),
        backgroundColor: AppTheme.success, behavior: SnackBarBehavior.floating,
      ));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Failed to create quotation'), backgroundColor: AppTheme.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Create Quotation', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Request info (if from custom package)
            if (widget.request != null) _buildRequestSummary(),

            // Items section
            _sectionTitle('Service Items'),
            const SizedBox(height: 12),
            ..._items.asMap().entries.map((e) => _buildItemRow(e.key, e.value)),

            // Add item form
            _buildAddItemForm(),
            const SizedBox(height: 20),

            // Charges
            _sectionTitle('Charges & Discounts'),
            const SizedBox(height: 12),
            _chargesCard(),
            const SizedBox(height: 20),

            // Grand total
            _grandTotalCard(),
            const SizedBox(height: 20),

            // Terms & notes
            _sectionTitle('Terms & Notes'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _payTermCtrl, maxLines: 2,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: const InputDecoration(labelText: 'Payment Terms'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _validityDays,
              decoration: const InputDecoration(labelText: 'Quotation Valid For'),
              items: [3, 5, 7, 10, 14, 30].map((d) =>
                  DropdownMenuItem(value: d, child: Text('$d Days',
                      style: GoogleFonts.poppins(fontSize: 14)))).toList(),
              onChanged: (v) => setState(() => _validityDays = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl, maxLines: 3,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: const InputDecoration(labelText: 'Additional Notes (optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _termsCtrl, maxLines: 4,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: const InputDecoration(labelText: 'Terms & Conditions'),
            ),
            const SizedBox(height: 28),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _submit(sendNow: false),
                    icon: const Icon(Icons.save_outlined),
                    label: Text('Save Draft', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _submit(sendNow: true),
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: Text('Send to Customer', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestSummary() {
    final req = widget.request!;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('📋 Request: ${req.packageName}',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primary)),
        const SizedBox(height: 6),
        Text('Customer: ${req.customerName} • ${req.customerPhone}',
            style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textDark)),
        Text('Wedding: ${req.weddingDate}  •  ${req.guestCount} guests',
            style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textDark)),
        Text('Location: ${req.weddingLocation}',
            style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textDark)),
        Text('Budget: ${_currency.format(req.budget)}  •  Service: ${req.categoryName}',
            style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _buildItemRow(int idx, Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item['item_name'], style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
              if ((item['description'] as String).isNotEmpty)
                Text(item['description'], style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
              Text('Qty: ${item['quantity']}  ×  ${_currency.format(item['unit_price'])}',
                  style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(_currency.format(item['subtotal']),
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppTheme.primary)),
            GestureDetector(
              onTap: () => setState(() => _items.removeAt(idx)),
              child: const Icon(Icons.delete_outline, size: 18, color: AppTheme.error),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildAddItemForm() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15), style: BorderStyle.solid),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('+ Add Item', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppTheme.primary)),
          const SizedBox(height: 10),
          TextFormField(controller: _itemNameCtrl, style: GoogleFonts.poppins(fontSize: 13),
              decoration: const InputDecoration(labelText: 'Item / Service Name', isDense: true)),
          const SizedBox(height: 8),
          TextFormField(controller: _itemDescCtrl, style: GoogleFonts.poppins(fontSize: 13),
              decoration: const InputDecoration(labelText: 'Description (optional)', isDense: true)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextFormField(controller: _itemQtyCtrl, keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(fontSize: 13),
                decoration: const InputDecoration(labelText: 'Qty', isDense: true))),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: TextFormField(controller: _itemPriceCtrl,
                keyboardType: TextInputType.number, style: GoogleFonts.poppins(fontSize: 13),
                decoration: const InputDecoration(labelText: 'Unit Price (₹)', isDense: true))),
          ]),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _addItem,
            icon: const Icon(Icons.add, size: 16),
            label: Text('Add Item', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chargesCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.glassCardDecoration,
      child: Column(children: [
        _chargeRow('Additional Charges', _additionalCharges,
            (v) => setState(() => _additionalCharges = v ?? 0)),
        const SizedBox(height: 10),
        _chargeRow('Discount Amount', _discountAmount,
            (v) => setState(() => _discountAmount = v ?? 0), isDiscount: true),
        const SizedBox(height: 10),
        _chargeRow('Tax Amount', _taxAmount,
            (v) => setState(() => _taxAmount = v ?? 0)),
      ]),
    );
  }

  Widget _chargeRow(String label, double value, void Function(double?) onChanged,
      {bool isDiscount = false}) {
    return Row(children: [
      Expanded(child: Text(label, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textDark))),
      const SizedBox(width: 12),
      SizedBox(
        width: 120,
        child: TextFormField(
          initialValue: value > 0 ? value.toStringAsFixed(0) : '',
          keyboardType: TextInputType.number,
          style: GoogleFonts.poppins(
              fontSize: 13, color: isDiscount ? AppTheme.success : AppTheme.textDark),
          decoration: InputDecoration(
            prefixText: isDiscount ? '-₹ ' : '₹ ',
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          ),
          onChanged: (v) => onChanged(double.tryParse(v)),
        ),
      ),
    ]);
  }

  Widget _grandTotalCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: [
        _totalRow('Subtotal', _subtotal, Colors.white70),
        if (_additionalCharges > 0) _totalRow('Additional Charges', _additionalCharges, Colors.white70),
        if (_discountAmount > 0) _totalRow('Discount', -_discountAmount, Colors.greenAccent),
        if (_taxAmount > 0) _totalRow('Tax', _taxAmount, Colors.white70),
        const Divider(color: Colors.white30, height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Grand Total', style: GoogleFonts.playfairDisplay(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          Text(_currency.format(_grandTotal), style: GoogleFonts.playfairDisplay(
              fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.accentLight)),
        ]),
      ]),
    );
  }

  Widget _totalRow(String label, double amount, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 13, color: color)),
      Text(_currency.format(amount), style: GoogleFonts.poppins(
          fontSize: 13, color: color, fontWeight: FontWeight.w500)),
    ]),
  );

  Widget _sectionTitle(String t) => Text(t, style: GoogleFonts.playfairDisplay(
      fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark));
}
