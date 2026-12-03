// lib/screens/admin/admin_shared.dart
// Small formatting + badge helpers shared by the admin screens.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';

double parseAmount(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}

int parseInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

/// Formats an amount as Indian-grouped currency, e.g. 1250000 -> ₹12,50,000.00
String formatCurrency(dynamic value) {
  final amount = parseAmount(value);
  final parts = amount.toStringAsFixed(2).split('.');
  final whole = parts[0];

  final buffer = StringBuffer();
  for (int i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.write(whole[i]);
  }
  return '₹${buffer.toString()}.${parts[1]}';
}

Color statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'approved':
    case 'confirmed':
    case 'completed':
    case 'paid':
    case 'active':
      return AppTheme.success;
    case 'pending':
    case 'partial':
      return AppTheme.warning;
    case 'rejected':
    case 'cancelled':
    case 'suspended':
    case 'failed':
      return AppTheme.error;
    default:
      return AppTheme.textMuted;
  }
}

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        status,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

/// Boxed message used for empty states and errors in the admin screens.
class AdminMessageBox extends StatelessWidget {
  final String text;

  const AdminMessageBox({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.08)),
      ),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted),
        ),
      ),
    );
  }
}

/// Centered spinner shown while an admin list is loading for the first time.
class AdminLoading extends StatelessWidget {
  const AdminLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 60),
      child: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
    );
  }
}
