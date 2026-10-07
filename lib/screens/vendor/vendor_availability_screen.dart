// lib/screens/vendor/vendor_availability_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/vendor_dashboard_provider.dart';

class VendorAvailabilityScreen extends StatefulWidget {
  const VendorAvailabilityScreen({super.key});

  @override
  State<VendorAvailabilityScreen> createState() => _VendorAvailabilityScreenState();
}

class _VendorAvailabilityScreenState extends State<VendorAvailabilityScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  late String _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateFormat('yyyy-MM').format(_focusedDay);
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        Provider.of<VendorDashboardProvider>(context, listen: false)
            .fetchAvailability(_currentMonth));
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _previousMonth(VendorDashboardProvider provider) {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1, 1);
      _currentMonth = DateFormat('yyyy-MM').format(_focusedDay);
    });
    provider.fetchAvailability(_currentMonth);
  }

  void _nextMonth(VendorDashboardProvider provider) {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1, 1);
      _currentMonth = DateFormat('yyyy-MM').format(_focusedDay);
    });
    provider.fetchAvailability(_currentMonth);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VendorDashboardProvider>(context);
    final bookedDates = provider.bookedDates
        .map((b) => DateFormat('yyyy-MM-dd').parse(b.weddingDate))
        .toSet();
    final blockedDates = provider.availability
        .where((a) => !a.isAvailable)
        .map((a) => DateFormat('yyyy-MM-dd').parse(a.date))
        .toSet();

    final daysInMonth = DateTime(_focusedDay.year, _focusedDay.month + 1, 0).day;
    final firstWeekday = DateTime(_focusedDay.year, _focusedDay.month, 1).weekday; // 1 = Mon, 7 = Sun
    final startingPadding = firstWeekday - 1; // 0 for Mon

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          'Availability Calendar',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _bulkBlockDialog(context, provider),
            icon: const Icon(Icons.block, size: 16, color: AppTheme.error),
            label: Text(
              'Block Dates',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppTheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Legend
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _legendItem(AppTheme.success, 'Available'),
                  _legendItem(AppTheme.error, 'Booked'),
                  _legendItem(AppTheme.textMuted, 'Blocked'),
                  _legendItem(AppTheme.primary, 'Selected'),
                ],
              ),
            ),

            // Calendar Container
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.glassCardDecoration,
              child: Column(
                children: [
                  // Month Navigation Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left, color: AppTheme.primary),
                        onPressed: () => _previousMonth(provider),
                      ),
                      Text(
                        DateFormat('MMMM yyyy').format(_focusedDay),
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right, color: AppTheme.primary),
                        onPressed: () => _nextMonth(provider),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Weekday Labels Header
                  Row(
                    children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                        .map(
                          (day) => Expanded(
                            child: Center(
                              child: Text(
                                day,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),

                  // Calendar Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      childAspectRatio: 1.0,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                    ),
                    itemCount: startingPadding + daysInMonth,
                    itemBuilder: (context, index) {
                      if (index < startingPadding) {
                        return const SizedBox.shrink();
                      }
                      final dayNum = index - startingPadding + 1;
                      final dayDate = DateTime(_focusedDay.year, _focusedDay.month, dayNum);

                      final isToday = _isSameDay(dayDate, DateTime.now());
                      final isSelected = _selectedDay != null && _isSameDay(dayDate, _selectedDay!);
                      final isBooked = bookedDates.any((b) => _isSameDay(b, dayDate));
                      final isBlocked = blockedDates.any((b) => _isSameDay(b, dayDate));

                      Color bgColor = Colors.transparent;
                      Color textColor = AppTheme.textDark;

                      if (isSelected) {
                        bgColor = AppTheme.primary;
                        textColor = Colors.white;
                      } else if (isBooked) {
                        bgColor = AppTheme.error.withValues(alpha: 0.15);
                        textColor = AppTheme.error;
                      } else if (isBlocked) {
                        bgColor = AppTheme.textMuted.withValues(alpha: 0.15);
                        textColor = AppTheme.textMuted;
                      } else if (isToday) {
                        bgColor = AppTheme.primary.withValues(alpha: 0.15);
                        textColor = AppTheme.primary;
                      }

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedDay = dayDate;
                          });
                          _showDayOptions(context, dayDate, provider, bookedDates, blockedDates);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: isToday && !isSelected
                                ? Border.all(color: AppTheme.primary, width: 1.5)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$dayNum',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: isSelected || isToday
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: textColor,
                                ),
                              ),
                              if (isBooked && !isSelected)
                                Container(
                                  width: 4,
                                  height: 4,
                                  margin: const EdgeInsets.only(top: 2),
                                  decoration: const BoxDecoration(
                                    color: AppTheme.error,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Booked events list
            if (provider.bookedDates.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Booked Weddings This Month',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ...provider.bookedDates.map(
                (b) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
                    boxShadow: AppTheme.luxuryShadow,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded, color: AppTheme.error, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.bookingNumber,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              b.customerName,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            b.weddingDate,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            b.status,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: AppTheme.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  void _showDayOptions(
    BuildContext ctx,
    DateTime day,
    VendorDashboardProvider provider,
    Set<DateTime> bookedDates,
    Set<DateTime> blockedDates,
  ) {
    final dateStr = DateFormat('yyyy-MM-dd').format(day);
    final isBooked = bookedDates.any((b) => _isSameDay(b, day));

    if (day.isBefore(DateTime.now().subtract(const Duration(days: 1)))) return;
    if (isBooked) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text('$dateStr has a confirmed booking.'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateFormat('EEEE, d MMMM yyyy').format(day),
              style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.check_circle_rounded, color: AppTheme.success),
              title: Text('Mark Available', style: GoogleFonts.poppins()),
              onTap: () {
                Navigator.pop(ctx);
                provider.setAvailability(dateStr, true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.block_rounded, color: AppTheme.error),
              title: Text('Block This Date', style: GoogleFonts.poppins()),
              onTap: () {
                Navigator.pop(ctx);
                provider.setAvailability(dateStr, false, notes: 'Blocked');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _bulkBlockDialog(BuildContext ctx, VendorDashboardProvider provider) {
    final notesCtrl = TextEditingController(text: 'Holiday / Personal Leave');
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text(
          'Block Date Range',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Block specific dates to mark them unavailable.',
              style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(labelText: 'Reason / Note'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: const Text('Select in Calendar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) => Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted),
          ),
        ],
      );
}
