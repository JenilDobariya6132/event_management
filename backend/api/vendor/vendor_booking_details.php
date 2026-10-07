<?php
// backend/api/vendor/vendor_booking_details.php
// Retrieves complete booking details for an authenticated vendor.

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();

// Authenticate Vendor
$currentUser = requireRole('vendor');
$userId = (int)$currentUser['user_id'];

// Get Vendor Record
$stmtV = $db->prepare("SELECT id, business_name FROM vendors WHERE user_id = ? LIMIT 1");
$stmtV->execute([$userId]);
$vendorRow = $stmtV->fetch(PDO::FETCH_ASSOC);

if (!$vendorRow) {
    sendResponse(false, "Vendor record not found for authenticated user.", null, 404);
}
$vendorId = (int)$vendorRow['id'];

// Retrieve Booking ID
$bookingId = isset($_GET['booking_id']) ? (int)$_GET['booking_id'] : 0;
if ($bookingId <= 0) {
    sendResponse(false, "Valid Booking ID is required.", null, 400);
}

// SQL Query with JOINs to fetch complete booking information
$query = "SELECT 
            b.id AS booking_id,
            b.booking_number,
            b.customer_id,
            b.vendor_id,
            b.package_id,
            b.destination_package_id,
            b.custom_package_id,
            b.service_listing_id,
            b.package_listing_id,
            b.wedding_date,
            b.venue_location,
            b.guest_count,
            b.special_requirements,
            b.total_price,
            b.advance_paid,
            b.cancellation_reason,
            b.vendor_notes,
            b.completed_at,
            b.status AS booking_status,
            b.payment_status,
            b.created_at AS booking_date,
            b.updated_at,
            u.full_name AS customer_name,
            u.phone AS customer_phone,
            u.email AS customer_email,
            v.business_name AS selected_vendor_name,
            c.name AS service_category_name,
            COALESCE(vpl.package_name, vp.title, 'Standard Event Service') AS package_name,
            COALESCE(vpl.description, vp.description, 'Custom tailored wedding management service') AS package_description,
            cp.package_uid AS custom_package_uid,
            cp.package_name AS custom_package_name,
            cp.wedding_type,
            cp.wedding_style,
            cp.budget AS custom_package_budget,
            cp.subtotal AS custom_package_subtotal,
            cp.discount AS custom_package_discount,
            cp.tax AS custom_package_tax,
            cp.additional_charges AS custom_package_additional_charges,
            cp.grand_total AS custom_package_grand_total,
            cp.status AS custom_package_status,
            cp.special_requirements AS custom_package_special_requirements,
            cp.notes AS custom_package_notes,
            w.bride_name,
            w.groom_name,
            w.style AS wedding_style_name
          FROM bookings b
          JOIN users u ON u.id = b.customer_id
          JOIN vendors v ON v.id = b.vendor_id
          LEFT JOIN categories c ON c.id = v.category_id
          LEFT JOIN vendor_packages vp ON vp.id = b.package_id
          LEFT JOIN vendor_package_listings vpl ON vpl.id = b.package_listing_id
          LEFT JOIN custom_packages cp ON cp.id = b.custom_package_id
          LEFT JOIN weddings w ON w.id = cp.wedding_id OR w.customer_id = b.customer_id
          WHERE b.id = ? AND b.vendor_id = ?
          LIMIT 1";

$stmt = $db->prepare($query);
$stmt->execute([$bookingId, $vendorId]);
$bookingData = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$bookingData) {
    sendResponse(false, "Booking not found or unauthorized access.", null, 403);
}

// 1. Fetch Line Items / Selected Services for this booking
$stmtItems = $db->prepare("SELECT id, service_name, quantity, unit_price, subtotal FROM booking_details WHERE booking_id = ?");
$stmtItems->execute([$bookingId]);
$selectedServices = $stmtItems->fetchAll(PDO::FETCH_ASSOC);

if (empty($selectedServices)) {
    // Fallback line item if booking_details has no records yet
    $selectedServices = [
        [
            'id' => 1,
            'service_name' => $bookingData['package_name'],
            'quantity' => 1,
            'unit_price' => (float)$bookingData['total_price'],
            'subtotal' => (float)$bookingData['total_price']
        ]
    ];
}

// 2. Fetch Payment Information
$stmtPay = $db->prepare("SELECT transaction_id, payment_gateway, amount, payment_method, payment_status, payment_date FROM payments WHERE booking_id = ? ORDER BY payment_date DESC");
$stmtPay->execute([$bookingId]);
$payments = $stmtPay->fetchAll(PDO::FETCH_ASSOC);

$totalPaid = 0.0;
foreach ($payments as $p) {
    if (strtolower($p['payment_status']) === 'completed') {
        $totalPaid += (float)$p['amount'];
    }
}
if ($totalPaid == 0.0 && (float)$bookingData['advance_paid'] > 0) {
    $totalPaid = (float)$bookingData['advance_paid'];
}

$grandTotal = (float)$bookingData['total_price'];
$remainingAmount = max(0.0, $grandTotal - $totalPaid);

// 3. Customize Package Details & Other Vendors if applicable
$customizedPackageInfo = null;
if (!empty($bookingData['custom_package_id'])) {
    $cpId = (int)$bookingData['custom_package_id'];
    
    // Fetch all services included in the customer's customized package
    $stmtCpServices = $db->prepare(
        "SELECT cps.id, cps.service_name, cps.category_name, cps.vendor_id, cps.vendor_name, 
                cps.quantity, cps.unit_price, cps.additional_price, cps.total_price, cps.notes, cps.status
         FROM custom_package_services cps
         WHERE cps.package_id = ?
         ORDER BY cps.id ASC"
    );
    $stmtCpServices->execute([$cpId]);
    $cpServices = $stmtCpServices->fetchAll(PDO::FETCH_ASSOC);

    // Extract list of other vendors in this custom package
    $otherVendors = [];
    foreach ($cpServices as $cps) {
        if (!empty($cps['vendor_name']) && (int)$cps['vendor_id'] !== $vendorId) {
            if (!in_array($cps['vendor_name'], $otherVendors)) {
                $otherVendors[] = $cps['vendor_name'];
            }
        }
    }

    // Fetch Quotation Information
    $stmtQuote = $db->prepare(
        "SELECT id, quotation_number, vendor_id, vendor_name, original_price, quoted_price, 
                discount_offered, quote_notes, status, created_at
         FROM custom_package_quotes
         WHERE package_id = ? AND (vendor_id = ? OR vendor_id IS NULL)
         ORDER BY created_at DESC LIMIT 1"
    );
    $stmtQuote->execute([$cpId, $vendorId]);
    $quoteInfo = $stmtQuote->fetch(PDO::FETCH_ASSOC);

    if (!$quoteInfo) {
        // Fallback check in standalone quotations table
        $stmtQuote2 = $db->prepare(
            "SELECT id, quotation_number, vendor_id, subtotal AS original_price, grand_total AS quoted_price,
                    discount_amount AS discount_offered, notes AS quote_notes, status, created_at
             FROM quotations
             WHERE (booking_id = ? OR custom_package_id = ?) AND vendor_id = ?
             ORDER BY created_at DESC LIMIT 1"
        );
        $stmtQuote2->execute([$bookingId, $cpId, $vendorId]);
        $quoteInfo = $stmtQuote2->fetch(PDO::FETCH_ASSOC);
    }

    $customizedPackageInfo = [
        'custom_package_id' => $cpId,
        'package_uid' => $bookingData['custom_package_uid'],
        'package_name' => $bookingData['custom_package_name'],
        'wedding_type' => $bookingData['wedding_type'],
        'wedding_style' => $bookingData['wedding_style'],
        'budget' => (float)$bookingData['custom_package_budget'],
        'package_total' => (float)$bookingData['custom_package_grand_total'],
        'services_included' => $cpServices,
        'other_vendors' => $otherVendors,
        'quotation' => $quoteInfo ? [
            'quotation_id' => (int)$quoteInfo['id'],
            'quotation_number' => $quoteInfo['quotation_number'] ?? 'QT-'.(1000 + (int)$quoteInfo['id']),
            'original_price' => (float)$quoteInfo['original_price'],
            'quoted_price' => (float)$quoteInfo['quoted_price'],
            'discount_offered' => (float)$quoteInfo['discount_offered'],
            'quotation_notes' => $quoteInfo['quote_notes'] ?? '',
            'quotation_status' => $quoteInfo['status'] ?? 'Accepted',
            'created_at' => $quoteInfo['created_at']
        ] : null
    ];
}

// 4. Reference Images
$stmtImg = $db->prepare("SELECT image_url, caption FROM vendor_images WHERE vendor_id = ? LIMIT 5");
$stmtImg->execute([$vendorId]);
$images = $stmtImg->fetchAll(PDO::FETCH_ASSOC);
$referenceImages = array_map(function($img) { return $img['image_url']; }, $images);
if (empty($referenceImages)) {
    $referenceImages = [
        "https://images.unsplash.com/photo-1519167758481-83f550bb49b3?w=800",
        "https://images.unsplash.com/photo-1519225421980-715cb0215aed?w=800"
    ];
}

// Calculate Price Breakdown
$subtotal = $grandTotal;
$discount = 0.0;
$tax = 0.0;
$additionalCharges = 0.0;

if ($customizedPackageInfo && !empty($bookingData['custom_package_subtotal'])) {
    $subtotal = (float)$bookingData['custom_package_subtotal'];
    $discount = (float)$bookingData['custom_package_discount'];
    $tax = (float)$bookingData['custom_package_tax'];
    $additionalCharges = (float)$bookingData['custom_package_additional_charges'];
}

// Construct Final Payload Response
$responsePayload = [
    'booking_id' => (int)$bookingData['booking_id'],
    'booking_number' => $bookingData['booking_number'],
    'booking_date' => $bookingData['booking_date'],
    'booking_status' => $bookingData['booking_status'],
    
    // Customer Info
    'customer' => [
        'customer_id' => (int)$bookingData['customer_id'],
        'customer_name' => $bookingData['customer_name'],
        'customer_phone' => $bookingData['customer_phone'],
        'customer_email' => $bookingData['customer_email'],
    ],

    // Wedding Info
    'wedding' => [
        'wedding_date' => $bookingData['wedding_date'],
        'wedding_time' => '10:00 AM', // Default event time
        'wedding_location' => $bookingData['venue_location'],
        'guest_count' => (int)$bookingData['guest_count'],
        'wedding_type' => $bookingData['wedding_type'] ?? 'Full Wedding',
        'wedding_style' => $bookingData['wedding_style'] ?? 'Royal Traditional',
        'bride_name' => $bookingData['bride_name'] ?? 'Bride',
        'groom_name' => $bookingData['groom_name'] ?? 'Groom',
    ],

    // Service & Package Info
    'service' => [
        'selected_vendor' => $bookingData['selected_vendor_name'],
        'service_category' => $bookingData['service_category_name'] ?? 'Venue & Event Management',
        'service_name' => $bookingData['package_name'],
        'package_name' => $bookingData['package_name'],
        'package_description' => $bookingData['package_description'],
    ],

    // Selected Services List
    'selected_services' => array_map(function($s) {
        return [
            'id' => (int)$s['id'],
            'service_name' => $s['service_name'],
            'quantity' => (int)$s['quantity'],
            'unit_price' => (float)$s['unit_price'],
            'subtotal' => (float)$s['subtotal'],
        ];
    }, $selectedServices),

    // Price Summary
    'price_summary' => [
        'subtotal' => $subtotal,
        'additional_charges' => $additionalCharges,
        'discount' => $discount,
        'tax' => $tax,
        'grand_total' => $grandTotal,
        'advance_payment' => $totalPaid,
        'remaining_amount' => $remainingAmount,
    ],

    // Payment Info
    'payment' => [
        'payment_status' => $bookingData['payment_status'],
        'payment_method' => !empty($payments) ? $payments[0]['payment_method'] : 'UPI / Card',
        'transaction_id' => !empty($payments) ? $payments[0]['transaction_id'] : 'PAY-RZP-' . sprintf("%07d", $bookingData['booking_id']),
        'payment_history' => $payments,
    ],

    // Special Requirements & Notes
    'notes' => [
        'customer_special_requirements' => $bookingData['special_requirements'] ?? 'No special requirements provided.',
        'customer_notes' => $bookingData['custom_package_notes'] ?? '',
        'vendor_notes' => $bookingData['vendor_notes'] ?? '',
        'cancellation_reason' => $bookingData['cancellation_reason'] ?? '',
    ],

    // Customized Package Data (if applicable)
    'customized_package' => $customizedPackageInfo,

    // Reference Images
    'reference_images' => $referenceImages,
];

sendResponse(true, "Booking details loaded successfully", $responsePayload);
?>
