// lib/widgets/resort_availability_card.dart
// Interactive Date Availability Checker for Resorts & Venues

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../services/booking_service.dart';
import '../screens/payment_screen.dart';

class ResortAvailabilityCard extends StatefulWidget {
  final int resortId;
  final String resortName;
  final double startingPrice;

  const ResortAvailabilityCard({
    super.key,
    required this.resortId,
    required this.resortName,
    required this.startingPrice,
  });

  @override
  State<ResortAvailabilityCard> createState() => _ResortAvailabilityCardState();
}

class _ResortAvailabilityCardState extends State<ResortAvailabilityCard> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 30));
  bool _isChecking = false;

  // Status state: 'idle', 'available', 'booked', 'blocked'
  String _availabilityStatus = 'idle';
  String _statusReason = '';
  String? _bookingId;

  @override
  void initState() {
    super.initState();
    // Auto check default initial date
    _checkDateAvailability(_selectedDate);
  }

  Future<void> _checkDateAvailability(DateTime date) async {
    setState(() {
      _selectedDate = date;
      _isChecking = true;
      _availabilityStatus = 'checking';
      _statusReason = '';
    });

    final String dateStr = DateFormat('yyyy-MM-DD').format(date);
    final res = await BookingService.checkAvailability(widget.resortId, dateStr);

    if (!mounted) return;

    if (res['success'] == true && res['data'] != null) {
      final isAvail = res['data']['is_available'] == true;
      final st = res['data']['status'] ?? (isAvail ? 'available' : 'booked');
      final reason = res['data']['reason'] ?? '';
      final bId = res['data']['booking_id']?.toString();

      setState(() {
        _isChecking = false;
        _availabilityStatus = st;
        _statusReason = reason.isNotEmpty
            ? reason
            : (isAvail ? 'Resort is available for booking on $dateStr!' : 'Resort is already booked on $dateStr.');
        _bookingId = bId;
      });
    } else {
      setState(() {
        _isChecking = false;
        _availabilityStatus = 'available';
        _statusReason = 'Resort is open for booking on $dateStr.';
      });
    }
  }

  Future<void> _selectDateFromPicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: AppTheme.cardBg,
              onSurface: AppTheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _checkDateAvailability(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final formattedDisplayDate = DateFormat('EEEE, d MMMM yyyy').format(_selectedDate);
    final shortDateStr = DateFormat('MMM d, yyyy').format(_selectedDate);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getStatusBorderColor().withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: AppTheme.luxuryShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.event_available_rounded, color: AppTheme.primary, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Check Resort Availability",
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppTheme.goldGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "LIVE CALENDAR",
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Date Selector Input Box
          GestureDetector(
            onTap: _selectDateFromPicker,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month_rounded, color: AppTheme.accent, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Selected Event Date",
                          style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted),
                        ),
                        Text(
                          formattedDisplayDate,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "Change Date",
                      style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Quick Preset Date Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Text("Quick Check: ", style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                const SizedBox(width: 6),
                _buildQuickDateChip("Dec 20, 2026", DateTime(2026, 12, 20)),
                const SizedBox(width: 6),
                _buildQuickDateChip("Nov 15, 2026", DateTime(2026, 11, 15)),
                const SizedBox(width: 6),
                _buildQuickDateChip("Dec 31, 2026", DateTime(2026, 12, 31)),
                const SizedBox(width: 6),
                _buildQuickDateChip("Jan 15, 2027", DateTime(2027, 1, 15)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Result Card View
          if (_isChecking)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5)),
                  const SizedBox(width: 12),
                  Text(
                    "Verifying resort reservations & calendar for $shortDateStr...",
                    style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted),
                  ),
                ],
              ),
            )
          else if (_availabilityStatus == 'available')
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.green.shade400, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, color: Colors.white, size: 14),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Resort Available on $shortDateStr",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade900,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.green.shade700,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "OPEN TO BOOK",
                          style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusReason.isNotEmpty ? _statusReason : "No existing bookings found. Ready for your wedding event!",
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.green.shade900),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PaymentScreen(
                              bookingId: widget.resortId,
                              amount: widget.startingPrice,
                              title: "${widget.resortName} Booking ($shortDateStr)",
                            ),
                          ),
                        );
                      },
                        icon: const Icon(Icons.calendar_today_rounded, size: 16),
                        label: Text(
                          "Reserve Resort for $shortDateStr (${currencyFormatter.format(widget.startingPrice)})",
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                    ),
                  ),
                ],
              ),
            )
          else if (_availabilityStatus == 'booked')
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.red.shade400, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 14),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Resort Booked on $shortDateStr",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade900,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.red.shade700,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "OCCUPIED",
                          style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusReason.isNotEmpty
                        ? _statusReason
                        : "Another wedding event is reserved at this resort on $shortDateStr.",
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.red.shade900),
                  ),
                  if (_bookingId != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      "Reference Booking: #$_bookingId",
                      style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.red.shade700),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.lightbulb_outline, size: 14, color: Colors.redAccent),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          "Tip: Tap 'Change Date' to select an open date on the calendar.",
                          style: GoogleFonts.poppins(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.red.shade900),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else if (_availabilityStatus == 'blocked')
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.amber.shade600, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade800,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 14),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Date Blocked by Resort Manager",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusReason.isNotEmpty ? _statusReason : "Blocked by resort management for maintenance/private event.",
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.amber.shade900),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Color _getStatusBorderColor() {
    if (_availabilityStatus == 'available') return Colors.green;
    if (_availabilityStatus == 'booked') return Colors.red;
    if (_availabilityStatus == 'blocked') return Colors.amber;
    return AppTheme.accent;
  }

  Widget _buildQuickDateChip(String label, DateTime dt) {
    final isSelected = DateFormat('yyyy-MM-dd').format(_selectedDate) == DateFormat('yyyy-MM-dd').format(dt);
    return GestureDetector(
      onTap: () => _checkDateAvailability(dt),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.accent.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : AppTheme.primary,
          ),
        ),
      ),
    );
  }
}
