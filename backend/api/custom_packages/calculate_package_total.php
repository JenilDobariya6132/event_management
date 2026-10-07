<?php
// backend/api/custom_packages/calculate_package_total.php
// Authoritative server-side price calculator — prevents client-side price manipulation

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = verifyToken();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, "Method not allowed.", null, 405);
}

$input     = json_decode(file_get_contents("php://input"), true) ?? [];
$packageId = isset($input['package_id']) ? (int)$input['package_id'] : 0;

if ($packageId <= 0) {
    sendResponse(false, "Package ID is required.", null, 400);
}

// Ownership check
$ownerStmt = $db->prepare("SELECT user_id, budget, guest_count FROM custom_packages WHERE id = ? LIMIT 1");
$ownerStmt->execute([$packageId]);
$pkg = $ownerStmt->fetch();

if (!$pkg) {
    sendResponse(false, "Package not found.", null, 404);
}

if ($currentUser['role'] === 'customer' && (int)$pkg['user_id'] !== (int)$currentUser['user_id']) {
    sendResponse(false, "Unauthorized.", null, 403);
}

$guestCount = (int)$pkg['guest_count'];
$budget     = (float)$pkg['budget'];

// Fetch all active services
$svcStmt = $db->prepare("
    SELECT id, unit_price, quantity, additional_price, price_per_plate, total_price, category_name, service_name
    FROM custom_package_services
    WHERE package_id = ? AND status = 'Active'
");
$svcStmt->execute([$packageId]);
$services = $svcStmt->fetchAll();

$subtotal = 0.0;
$serviceBreakdown = [];

foreach ($services as $svc) {
    $pricePerPlate = (float)$svc['price_per_plate'];
    $unitPrice     = (float)$svc['unit_price'];
    $qty           = (int)$svc['quantity'];
    $addl          = (float)$svc['additional_price'];

    if ($pricePerPlate > 0) {
        // Catering: recalculate based on current guest_count
        $lineTotal = ($pricePerPlate * $guestCount * $qty) + $addl;
        $unitPrice = $pricePerPlate * $guestCount;
    } else {
        $lineTotal = ($unitPrice * $qty) + $addl;
    }

    // Update stored total if it differs (recalculate)
    if (abs($lineTotal - (float)$svc['total_price']) > 0.01) {
        $db->prepare("UPDATE custom_package_services SET unit_price = ?, total_price = ? WHERE id = ?")
           ->execute([$unitPrice, $lineTotal, $svc['id']]);
    }

    $subtotal += $lineTotal;
    $serviceBreakdown[] = [
        'category'    => $svc['category_name'],
        'service'     => $svc['service_name'],
        'unit_price'  => round($unitPrice, 2),
        'quantity'    => $qty,
        'additional'  => round($addl, 2),
        'total'       => round($lineTotal, 2),
    ];
}

// Apply discount (optional coupon — placeholder 0% for now)
$discountRate = 0.0;
$discount     = round($subtotal * $discountRate, 2);

// GST 18%
$taxRate      = 0.18;
$tax          = round(($subtotal - $discount) * $taxRate, 2);

$additionalCharges = 0.00; // Booking fees, convenience charges etc.

$grandTotal = round($subtotal - $discount + $tax + $additionalCharges, 2);

// Save authoritative totals
$db->prepare("
    UPDATE custom_packages
    SET subtotal = ?, discount = ?, tax = ?, additional_charges = ?, grand_total = ?
    WHERE id = ?
")->execute([$subtotal, $discount, $tax, $additionalCharges, $grandTotal, $packageId]);

$budgetUsedPercent = $budget > 0 ? round(($grandTotal / $budget) * 100, 1) : 0;

sendResponse(true, "Package total calculated.", [
    'package_id'           => $packageId,
    'service_count'        => count($services),
    'service_breakdown'    => $serviceBreakdown,
    'subtotal'             => round($subtotal, 2),
    'discount'             => $discount,
    'tax'                  => $tax,
    'additional_charges'   => $additionalCharges,
    'grand_total'          => $grandTotal,
    'budget'               => $budget,
    'remaining_budget'     => round($budget - $grandTotal, 2),
    'budget_used_percent'  => $budgetUsedPercent,
    'is_over_budget'       => $grandTotal > $budget,
]);
?>
