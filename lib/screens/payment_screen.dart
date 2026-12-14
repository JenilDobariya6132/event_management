// lib/screens/payment_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../config/theme.dart';
import '../providers/booking_provider.dart';
import 'main_navigation_screen.dart';

class PaymentScreen extends StatefulWidget {
  final int bookingId;
  final double amount;
  final String title;

  const PaymentScreen({
    super.key,
    required this.bookingId,
    required this.amount,
    required this.title,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  // Merchant UPI details shown as a scannable QR code
  static const String _merchantUpiId = 'jenildobariya47-1@oksbi';
  static const String _merchantName = 'jenil dobariya';

  // Gateways
  String _selectedGateway = 'Razorpay';

  // Payment Option Categories: 'upi', 'card', 'saved', 'netbanking', 'wallet', 'emi', 'cash'
  String _selectedCategory = 'upi';

  // Form Controllers
  final TextEditingController _upiController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _cardHolderController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _couponController = TextEditingController();

  // Selections
  String _selectedUpiApp = 'Google Pay';
  String _selectedBank = 'HDFC Bank';
  String _selectedWallet = 'Paytm Wallet';
  String _selectedEmiPlan = 'Simpl Pay Later (30 Days @ 0%)';
  String? _selectedSavedMethod = 'HDFC Visa Card ending in 4242';
  bool _saveCard = true;

  // Coupon state
  String? _appliedCoupon;
  double _discountAmount = 0.0;

  final Map<String, dynamic> _availableCoupons = {
    'WEDDING10': {'type': 'percent', 'value': 0.10, 'max': 5000.0, 'desc': '10% OFF on Wedding Bookings'},
    'WELCOME500': {'type': 'flat', 'value': 500.0, 'desc': 'Flat ₹500 Instant Discount'},
    'ROYALVIP': {'type': 'percent', 'value': 0.15, 'max': 10000.0, 'desc': '15% VIP Luxury Package Discount'},
  };

  final List<Map<String, String>> _gateways = [
    {'id': 'Razorpay', 'name': 'Razorpay', 'subtitle': 'UPI, Cards, NetBanking', 'badge': 'Popular'},
    {'id': 'Stripe', 'name': 'Stripe', 'subtitle': 'International Cards & Apple Pay', 'badge': 'Global'},
    {'id': 'Paytm', 'name': 'Paytm PG', 'subtitle': 'Paytm Wallet & UPI AutoPay', 'badge': 'Instant'},
    {'id': 'PhonePe', 'name': 'PhonePe', 'subtitle': 'Instant UPI Checkout', 'badge': 'Fast'},
    {'id': 'PayPal', 'name': 'PayPal', 'subtitle': 'USD / International Payments', 'badge': 'Secure'},
    {'id': 'Cashfree', 'name': 'Cashfree', 'subtitle': 'Multi-Option & No Cost EMI', 'badge': 'Flexi'},
  ];

  final List<Map<String, dynamic>> _savedMethods = [
    {
      'id': 'card_1',
      'title': 'HDFC Visa Credit Card',
      'subtitle': '•••• •••• •••• 4242 | Exp 08/28',
      'icon': Icons.credit_card_rounded,
    },
    {
      'id': 'upi_1',
      'title': 'Google Pay UPI',
      'subtitle': 'user@okaxis',
      'icon': Icons.account_balance_wallet_rounded,
    },
  ];

  final List<String> _popularBanks = [
    'HDFC Bank', 'ICICI Bank', 'State Bank of India', 'Axis Bank', 'Kotak Mahindra', 'Punjab National Bank'
  ];

  @override
  void dispose() {
    _upiController.dispose();
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  double get _finalAmount {
    final net = widget.amount - _discountAmount;
    return net > 0 ? net : 0;
  }

  void _applyCoupon() {
    final code = _couponController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    if (_availableCoupons.containsKey(code)) {
      final coupon = _availableCoupons[code];
      double discount = 0;
      if (coupon['type'] == 'percent') {
        discount = widget.amount * coupon['value'];
        if (coupon.containsKey('max') && discount > coupon['max']) {
          discount = coupon['max'];
        }
      } else {
        discount = coupon['value'];
      }

      setState(() {
        _appliedCoupon = code;
        _discountAmount = discount;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Coupon '$code' applied! You saved ₹${discount.toStringAsFixed(0)}"),
          backgroundColor: AppTheme.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid promo code. Try 'WEDDING10' or 'WELCOME500'"),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  void _removeCoupon() {
    setState(() {
      _appliedCoupon = null;
      _discountAmount = 0.0;
      _couponController.clear();
    });
  }

  String _getPaymentMethodSummary() {
    switch (_selectedCategory) {
      case 'upi':
        return _upiController.text.isNotEmpty ? 'UPI (${_upiController.text})' : 'UPI ($_selectedUpiApp)';
      case 'card':
        final last4 = _cardNumberController.text.length >= 4
            ? _cardNumberController.text.substring(_cardNumberController.text.length - 4)
            : '4242';
        return 'Card (Ending in $last4)';
      case 'saved':
        return _selectedSavedMethod ?? 'Saved Payment Method';
      case 'netbanking':
        return 'NetBanking ($_selectedBank)';
      case 'wallet':
        return 'Wallet ($_selectedWallet)';
      case 'emi':
        return 'EMI / Pay Later ($_selectedEmiPlan)';
      case 'cash':
        return 'Pay at Venue / Cash on Event';
      default:
        return 'Online Payment';
    }
  }

  // Builds a standard UPI deep link that any UPI app can scan & pay
  String get _upiPayUri {
    final amount = _finalAmount.toStringAsFixed(2);
    return 'upi://pay'
        '?pa=$_merchantUpiId'
        '&pn=${Uri.encodeComponent(_merchantName)}'
        '&am=$amount'
        '&cu=INR'
        '&tn=${Uri.encodeComponent('Wedding Booking Payment')}';
  }

  void _copyUpiId() {
    Clipboard.setData(const ClipboardData(text: _merchantUpiId));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("UPI ID copied to clipboard"), backgroundColor: AppTheme.success),
    );
  }

  void _handlePayment() async {
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    final paymentMethodStr = _getPaymentMethodSummary();

    final res = await bookingProvider.processPayment(
      bookingId: widget.bookingId,
      amount: _finalAmount,
      paymentGateway: _selectedGateway,
      paymentMethod: paymentMethodStr,
    );

    if (!mounted) return;

    if (res['success'] == true) {
      final txnId = res['data']?['transaction_id'] ?? "PAY-${DateTime.now().millisecondsSinceEpoch}";
      final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            contentPadding: const EdgeInsets.all(24),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: AppTheme.roseLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded, size: 64, color: AppTheme.success),
                ),
                const SizedBox(height: 16),
                Text(
                  "Payment Successful!",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Your booking deposit is confirmed.",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15)),
                  ),
                  child: Column(
                    children: [
                      _dialogDetailRow("Transaction ID", txnId, isBold: true),
                      const Divider(height: 16),
                      _dialogDetailRow("Amount Paid", currencyFormatter.format(_finalAmount)),
                      const Divider(height: 16),
                      _dialogDetailRow("Gateway", _selectedGateway),
                      const Divider(height: 16),
                      _dialogDetailRow("Method", paymentMethodStr),
                      const Divider(height: 16),
                      _dialogDetailRow("Status", "COMPLETED", color: AppTheme.success),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Go to My Dashboard"),
                  ),
                )
              ],
            ),
          );
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Payment failed. Please try again.'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  Widget _dialogDetailRow(String label, String value, {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: color ?? AppTheme.textDark,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = Provider.of<BookingProvider>(context);
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(widget.title),
        elevation: 0,
        backgroundColor: AppTheme.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 1. Amount & Payment Summary Card ──────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.goldBorderDecoration,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Total Payable Amount", style: TextStyle(fontSize: 13, color: AppTheme.textMuted)),
                          const SizedBox(height: 4),
                          Row(
                            children: const [
                              Icon(Icons.shield_outlined, size: 14, color: AppTheme.success),
                              SizedBox(width: 4),
                              Text("Instant Verification & Confirmation",
                                  style: TextStyle(fontSize: 11, color: AppTheme.success, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (_discountAmount > 0)
                            Text(
                              currencyFormatter.format(widget.amount),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          Text(
                            currencyFormatter.format(_finalAmount),
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (_discountAmount > 0) ...[
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.local_offer_rounded, size: 16, color: AppTheme.success),
                            const SizedBox(width: 6),
                            Text("Discount Applied ($_appliedCoupon)",
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.success)),
                          ],
                        ),
                        Text("- ${currencyFormatter.format(_discountAmount)}",
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.success)),
                      ],
                    ),
                  ]
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── 2. Select Payment Gateway ──────────────────────────────────────
            const Text("Select Payment Gateway",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 6),
            const Text("Choose your preferred acquiring payment provider",
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            const SizedBox(height: 12),

            SizedBox(
              height: 70,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _gateways.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final g = _gateways[index];
                  final isSelected = _selectedGateway == g['id'];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedGateway = g['id']!),
                    child: Container(
                      width: 140,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primary : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? AppTheme.primary : AppTheme.primary.withValues(alpha: 0.15),
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected ? AppTheme.luxuryShadow : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                g['name']!,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isSelected ? Colors.white : AppTheme.textDark,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white.withValues(alpha: 0.2) : AppTheme.roseLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  g['badge']!,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : AppTheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            g['subtitle']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: isSelected ? Colors.white70 : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // ── 3. Promo / Discount Code ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Have a Promo Code or Voucher?",
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _couponController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: "Enter code (e.g. WEDDING10)",
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (_appliedCoupon != null)
                        TextButton.icon(
                          onPressed: _removeCoupon,
                          icon: const Icon(Icons.close, size: 16, color: AppTheme.error),
                          label: const Text("Remove", style: TextStyle(color: AppTheme.error)),
                        )
                      else
                        ElevatedButton(
                          onPressed: _applyCoupon,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            minimumSize: Size.zero,
                          ),
                          child: const Text("Apply", style: TextStyle(fontSize: 13)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── 4. Select Payment Method Categories ────────────────────────────
            const Text("Select Payment Method",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 12),

            // Tabs / Option selector
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildCategoryTab('upi', 'UPI / QR', Icons.qr_code_scanner_rounded),
                _buildCategoryTab('card', 'Credit / Debit Card', Icons.credit_card_rounded),
                _buildCategoryTab('saved', 'Saved Methods', Icons.bookmark_rounded),
                _buildCategoryTab('netbanking', 'NetBanking', Icons.account_balance_rounded),
                _buildCategoryTab('wallet', 'Wallets', Icons.account_balance_wallet_rounded),
                _buildCategoryTab('emi', 'EMI / Pay Later', Icons.access_time_filled_rounded),
                _buildCategoryTab('cash', 'Pay at Venue', Icons.payments_rounded),
              ],
            ),
            const SizedBox(height: 16),

            // Category Details Body
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15)),
                boxShadow: AppTheme.luxuryShadow,
              ),
              child: _buildCategoryContent(),
            ),

            const SizedBox(height: 28),

            // ── 5. Pay Button & Security Badges ──────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: bookingProvider.isLoading ? null : _handlePayment,
                style: ElevatedButton.styleFrom(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: bookingProvider.isLoading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                          SizedBox(width: 12),
                          Text("Processing Payment...", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      )
                    : Text(
                        "Pay ${currencyFormatter.format(_finalAmount)} via $_selectedGateway",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // Security Badges Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline_rounded, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 6),
                Text(
                  "256-bit Encrypted • 100% Refundable Deposit Terms Apply",
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTab(String id, String label, IconData icon) {
    final isSelected = _selectedCategory == id;
    return ChoiceChip(
      showCheckmark: false,
      avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : AppTheme.primary),
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? Colors.white : AppTheme.textDark,
      ),
      selected: isSelected,
      selectedColor: AppTheme.primary,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? AppTheme.primary : Colors.grey.shade300,
        ),
      ),
      onSelected: (val) => setState(() => _selectedCategory = id),
    );
  }

  Widget _buildCategoryContent() {
    switch (_selectedCategory) {
      case 'upi':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Scannable UPI QR Code ──────────────────────────────────────
            Center(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15)),
                  boxShadow: AppTheme.luxuryShadow,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppTheme.roseLight,
                          child: const Icon(Icons.person, size: 20, color: AppTheme.primary),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          _merchantName,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textDark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: QrImageView(
                        data: _upiPayUri,
                        version: QrVersions.auto,
                        size: 210,
                        gapless: true,
                        backgroundColor: Colors.white,
                        errorStateBuilder: (context, error) => const SizedBox(
                          width: 210,
                          height: 210,
                          child: Center(child: Text("Unable to generate QR")),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      "UPI ID: $_merchantUpiId",
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _copyUpiId,
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: const Text("Copy UPI ID", style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        minimumSize: Size.zero,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Scan to pay with any UPI app",
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 14),

            const Text("Quick Pay via Installed UPI Apps",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ['Google Pay', 'PhonePe', 'Paytm', 'BHIM', 'Amazon Pay'].map((app) {
                final isSelected = _selectedUpiApp == app;
                return InkWell(
                  onTap: () => setState(() => _selectedUpiApp = app),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.roseLight : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : Colors.grey.shade300,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? Icons.check_circle_rounded : Icons.account_balance_wallet_outlined,
                          size: 16,
                          color: isSelected ? AppTheme.primary : Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(app, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 12),
            const Text("Or Enter VPA / UPI ID",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _upiController,
                    decoration: const InputDecoration(
                      hintText: "username@okaxis / username@paytm",
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    if (_upiController.text.contains('@')) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("UPI ID Verified Successfully!"), backgroundColor: AppTheme.success),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please enter a valid UPI ID (e.g. mobile@upi)"), backgroundColor: AppTheme.error),
                      );
                    }
                  },
                  child: const Text("Verify", style: TextStyle(fontSize: 12)),
                )
              ],
            ),
          ],
        );

      case 'card':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text("Enter Card Details", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                Row(
                  children: [
                    Icon(Icons.credit_card, size: 20, color: AppTheme.primary),
                    SizedBox(width: 4),
                    Text("Visa / Mastercard / RuPay / Amex", style: TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cardNumberController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Card Number",
                hintText: "4532 •••• •••• 8892",
                prefixIcon: Icon(Icons.credit_card_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cardHolderController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: "Cardholder Name",
                hintText: "As printed on card",
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _expiryController,
                    keyboardType: TextInputType.datetime,
                    decoration: const InputDecoration(
                      labelText: "Expiry (MM/YY)",
                      hintText: "08/28",
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _cvvController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "CVV / CVC",
                      hintText: "123",
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Checkbox(
                  value: _saveCard,
                  activeColor: AppTheme.primary,
                  onChanged: (val) => setState(() => _saveCard = val ?? true),
                ),
                const Text("Save card securely for future fast payments", style: TextStyle(fontSize: 12)),
              ],
            )
          ],
        );

      case 'saved':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select Saved Payment Option",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 10),
            ..._savedMethods.map((m) {
              final isSelected = _selectedSavedMethod == m['title'];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.roseLight : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppTheme.primary : Colors.grey.shade300,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: ListTile(
                  leading: Icon(m['icon'] as IconData, color: AppTheme.primary),
                  title: Text(m['title']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: Text(m['subtitle']!, style: const TextStyle(fontSize: 11)),
                  trailing: Radio<String>(
                    value: m['title']!,
                    groupValue: _selectedSavedMethod,
                    activeColor: AppTheme.primary,
                    onChanged: (val) => setState(() => _selectedSavedMethod = val),
                  ),
                  onTap: () => setState(() => _selectedSavedMethod = m['title']!),
                ),
              );
            }),
          ],
        );

      case 'netbanking':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Popular Indian Banks",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3.2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _popularBanks.length,
              itemBuilder: (context, index) {
                final bank = _popularBanks[index];
                final isSelected = _selectedBank == bank;
                return InkWell(
                  onTap: () => setState(() => _selectedBank = bank),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.roseLight : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : Colors.grey.shade300,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.account_balance,
                          size: 16,
                          color: isSelected ? AppTheme.primary : Colors.grey.shade600,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            bank,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isSelected ? AppTheme.primary : AppTheme.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );

      case 'wallet':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select Mobile Wallet",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 10),
            Column(
              children: ['Paytm Wallet', 'PhonePe Wallet', 'Amazon Pay Balance', 'Mobikwik'].map((wallet) {
                final isSelected = _selectedWallet == wallet;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.roseLight : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppTheme.primary : Colors.grey.shade300,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: ListTile(
                    dense: true,
                    title: Text(wallet, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    trailing: Icon(
                      isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                      color: isSelected ? AppTheme.primary : Colors.grey,
                    ),
                    onTap: () => setState(() => _selectedWallet = wallet),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case 'emi':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("No Cost EMI & Buy Now Pay Later Options",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 10),
            Column(
              children: [
                'Simpl Pay Later (30 Days @ 0%)',
                'LazyPay Instant Credit',
                'Credit Card EMI (3 Months @ ₹${(_finalAmount / 3).toStringAsFixed(0)}/mo)',
                'Credit Card EMI (6 Months @ ₹${(_finalAmount / 6).toStringAsFixed(0)}/mo)',
              ].map((plan) {
                final isSelected = _selectedEmiPlan == plan;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.roseLight : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppTheme.primary : Colors.grey.shade300,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: ListTile(
                    dense: true,
                    title: Text(plan, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    trailing: Icon(
                      isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                      color: isSelected ? AppTheme.primary : Colors.grey,
                    ),
                    onTap: () => setState(() => _selectedEmiPlan = plan),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case 'cash':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.storefront_rounded, color: AppTheme.primary, size: 24),
                SizedBox(width: 8),
                Text("Pay at Venue / Cash on Event",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primary)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "You can confirm this booking now and pay the deposit directly to the venue / vendor manager upon venue visit or on event date.",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.roseLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppTheme.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Verification step: Payment status will mark as 'Pending Confirmation' until vendor receives cash.",
                      style: TextStyle(fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
