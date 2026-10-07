// lib/widgets/budget_progress_widget.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class BudgetProgressWidget extends StatelessWidget {
  final double budget;
  final double grandTotal;

  const BudgetProgressWidget({
    super.key,
    required this.budget,
    required this.grandTotal,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = budget - grandTotal;
    final progress  = budget > 0 ? (grandTotal / budget).clamp(0.0, 1.5) : 0.0;
    final isOver    = grandTotal > budget;
    final percent   = budget > 0 ? ((grandTotal / budget) * 100).toStringAsFixed(1) : '0';

    final barColor = isOver
        ? AppTheme.error
        : progress > 0.85
            ? AppTheme.warning
            : AppTheme.success;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isOver
            ? AppTheme.error.withValues(alpha: 0.06)
            : AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOver
              ? AppTheme.error.withValues(alpha: 0.3)
              : AppTheme.primary.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isOver ? Icons.warning_rounded : Icons.account_balance_wallet_rounded,
                    color: barColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isOver ? 'Over Budget!' : 'Budget Tracker',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: barColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$percent% used',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: barColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: AppTheme.accentLight,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _BudgetStat(
                label: 'Total Budget',
                amount: budget,
                color: AppTheme.primary,
              ),
              _BudgetStat(
                label: 'Package Cost',
                amount: grandTotal,
                color: barColor,
              ),
              _BudgetStat(
                label: isOver ? 'Over By' : 'Remaining',
                amount: remaining.abs(),
                color: isOver ? AppTheme.error : AppTheme.success,
                isNegative: isOver,
              ),
            ],
          ),
          if (isOver) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppTheme.error, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your package exceeds the budget by ₹${_fmt(remaining.abs())}. Consider removing some services or increasing your budget.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppTheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _fmt(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}

class _BudgetStat extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final bool isNegative;

  const _BudgetStat({
    required this.label,
    required this.amount,
    required this.color,
    this.isNegative = false,
  });

  @override
  Widget build(BuildContext context) {
    String formatted;
    if (amount >= 10000000) {
      formatted = '₹${(amount / 10000000).toStringAsFixed(2)}Cr';
    } else if (amount >= 100000) {
      formatted = '₹${(amount / 100000).toStringAsFixed(2)}L';
    } else if (amount >= 1000) {
      formatted = '₹${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      formatted = '₹${amount.toStringAsFixed(0)}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted)),
        const SizedBox(height: 2),
        Text(
          '${isNegative ? '+' : ''}$formatted',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
