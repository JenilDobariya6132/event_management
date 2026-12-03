// lib/screens/admin/admin_login_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/admin_provider.dart';
import 'admin_main_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final admin = Provider.of<AdminProvider>(context, listen: false);
    final res = await admin.login(_emailCtrl.text.trim(), _passCtrl.text.trim());

    if (!mounted) return;

    if (res['success'] == true) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AdminMainScreen()),
        (r) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text((res['message'] ?? 'Login failed.').toString(),
            style: GoogleFonts.poppins(color: Colors.white)),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AdminProvider>().isLoading;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          child: Stack(
            children: [
              FadeTransition(
                opacity: _fadeAnim,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 60),

                      // Brand
                      Container(
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.accentLight, width: 2),
                        ),
                        child: const Icon(Icons.admin_panel_settings_rounded,
                            size: 46, color: Colors.white),
                      ),
                      const SizedBox(height: 20),
                      Text('Admin Portal', style: GoogleFonts.playfairDisplay(
                        fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white,
                      )),
                      Text('Oversee vendors, customers and bookings', style: GoogleFonts.poppins(
                        fontSize: 14, color: AppTheme.accentLight,
                      )),
                      const SizedBox(height: 40),

                      // Form Card
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 30, offset: const Offset(0, 10),
                          )],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Administrator Sign In', style: GoogleFonts.playfairDisplay(
                                fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primary,
                              )),
                              const SizedBox(height: 4),
                              Text('Restricted to admin accounts', style: GoogleFonts.poppins(
                                fontSize: 13, color: AppTheme.textMuted,
                              )),
                              const SizedBox(height: 24),

                              TextFormField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                style: GoogleFonts.poppins(color: AppTheme.textDark),
                                decoration: InputDecoration(
                                  labelText: 'Admin Email',
                                  labelStyle: GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13),
                                  prefixIcon: const Icon(Icons.email_outlined, color: AppTheme.primary),
                                ),
                                validator: (v) => (v == null || !v.contains('@'))
                                    ? 'Valid email required' : null,
                              ),
                              const SizedBox(height: 16),

                              TextFormField(
                                controller: _passCtrl,
                                obscureText: _obscure,
                                style: GoogleFonts.poppins(color: AppTheme.textDark),
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  labelStyle: GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13),
                                  prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primary),
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                                        color: AppTheme.textMuted),
                                    onPressed: () => setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                validator: (v) => (v == null || v.isEmpty)
                                    ? 'Password required' : null,
                              ),
                              const SizedBox(height: 28),

                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: isLoading ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primary,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14)),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(width: 22, height: 22,
                                          child: CircularProgressIndicator(
                                              color: Colors.white, strokeWidth: 2))
                                      : Text('Sign In', style: GoogleFonts.poppins(
                                          fontSize: 16, fontWeight: FontWeight.w600,
                                          color: Colors.white)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.accentLight.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          '🔑 Demo: admin@wedding.com / Password123',
                          style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.accentLight),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),

              // Back to the customer login
              Positioned(
                top: 8,
                left: 8,
                child: IconButton(
                  tooltip: 'Back',
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
