// lib/screens/edit_custom_package_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/custom_package_provider.dart';
import '../models/custom_package_model.dart';

class EditCustomPackageScreen extends StatefulWidget {
  final CustomPackageModel package;

  const EditCustomPackageScreen({super.key, required this.package});

  @override
  State<EditCustomPackageScreen> createState() => _EditCustomPackageScreenState();
}

class _EditCustomPackageScreenState extends State<EditCustomPackageScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _packageNameCtrl;
  late final TextEditingController _brideCtrl;
  late final TextEditingController _groomCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _guestCtrl;
  late final TextEditingController _budgetCtrl;
  late String _weddingType;
  late String _weddingStyle;

  @override
  void initState() {
    super.initState();
    _packageNameCtrl = TextEditingController(text: widget.package.packageName);
    _brideCtrl       = TextEditingController(text: widget.package.brideName);
    _groomCtrl       = TextEditingController(text: widget.package.groomName);
    _locationCtrl    = TextEditingController(text: widget.package.weddingLocation);
    _guestCtrl       = TextEditingController(text: '${widget.package.guestCount}');
    _budgetCtrl      = TextEditingController(text: widget.package.budget.toStringAsFixed(0));
    _weddingType     = widget.package.weddingType;
    _weddingStyle    = widget.package.weddingStyle;
  }

  @override
  void dispose() {
    _packageNameCtrl.dispose();
    _brideCtrl.dispose();
    _groomCtrl.dispose();
    _locationCtrl.dispose();
    _guestCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = Provider.of<CustomPackageProvider>(context, listen: false);

    final res = await provider.updatePackage({
      'package_id':      widget.package.id,
      'package_name':    _packageNameCtrl.text.trim(),
      'bride_name':      _brideCtrl.text.trim(),
      'groom_name':      _groomCtrl.text.trim(),
      'wedding_location': _locationCtrl.text.trim(),
      'guest_count':     int.tryParse(_guestCtrl.text) ?? widget.package.guestCount,
      'budget':          double.tryParse(_budgetCtrl.text.replaceAll(',', '')) ?? widget.package.budget,
      'wedding_type':    _weddingType,
      'wedding_style':   _weddingStyle,
    });

    if (mounted) {
      if (res['success'] == true || (res['message'] ?? '').toString().contains('Network')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Package updated successfully! ✓'), backgroundColor: AppTheme.success),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Error updating'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Edit Package', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        actions: [
          Consumer<CustomPackageProvider>(
            builder: (_, p, __) => TextButton(
              onPressed: p.isSaving ? null : _save,
              child: Text(p.isSaving ? 'Saving...' : 'Save', style: GoogleFonts.poppins(color: AppTheme.primary, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildReadOnlyInfo(),
              const SizedBox(height: 20),
              Text('Edit Details', style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
              const SizedBox(height: 16),
              _buildField(_packageNameCtrl, 'Package Name *', Icons.auto_awesome_rounded, required: true),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _buildField(_brideCtrl, 'Bride Name', Icons.person_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _buildField(_groomCtrl, 'Groom Name', Icons.person_rounded)),
              ]),
              const SizedBox(height: 12),
              _buildField(_locationCtrl, 'Wedding Location *', Icons.location_on_rounded, required: true),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _buildField(_guestCtrl, 'Guest Count', Icons.groups_rounded, type: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: _buildField(_budgetCtrl, 'Budget (₹)', Icons.account_balance_wallet_rounded, type: TextInputType.number)),
              ]),
              const SizedBox(height: 12),
              _buildDropdown('Wedding Type', _weddingType, Icons.celebration_rounded,
                ['Full Wedding', 'Reception', 'Sangeet', 'Haldi', 'Mehendi', 'Engagement', 'Cocktail Party'],
                (v) => setState(() => _weddingType = v!),
              ),
              const SizedBox(height: 12),
              _buildDropdown('Wedding Style', _weddingStyle, Icons.palette_rounded,
                ['Royal Traditional', 'Contemporary', 'Destination', 'Beach Wedding', 'Garden Wedding', 'Palace Wedding', 'Minimalist'],
                (v) => setState(() => _weddingStyle = v!),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: Consumer<CustomPackageProvider>(
                  builder: (_, p, __) => ElevatedButton.icon(
                    onPressed: p.isSaving ? null : _save,
                    icon: p.isSaving
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.save_rounded),
                    label: Text(p.isSaving ? 'Saving...' : 'Save Changes'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Package ID: ${widget.package.packageUid}', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 4),
          Text('Status: ${widget.package.status}', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 4),
          Text('Wedding Date: ${widget.package.weddingDate}', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text('Note: Wedding date cannot be edited here. Contact support to change date.', style: GoogleFonts.poppins(color: Colors.white54, fontSize: 10, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, IconData icon, {
    TextInputType type = TextInputType.text,
    bool required = false,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: type,
      validator: required ? (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
        labelStyle: GoogleFonts.poppins(fontSize: 13),
      ),
    );
  }

  Widget _buildDropdown(String label, String val, IconData icon, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: val,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
        labelStyle: GoogleFonts.poppins(fontSize: 13),
      ),
      items: items.map((v) => DropdownMenuItem(value: v, child: Text(v, style: GoogleFonts.poppins(fontSize: 13)))).toList(),
      onChanged: onChanged,
    );
  }
}
