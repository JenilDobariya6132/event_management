<?php
// backend/api/custom_packages/confirm_custom_package.php
// Converts accepted services into linked bookings and marks package as Confirmed

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = verifyToken();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, "Method not allowed.", null, 405);
}

if ($currentUser['role'] !== 'customer') {
    sendResponse(false, "Only customers can confirm packages.", null, 403);
}

$input     = json_decode(file_get_contents("php://input"), true) ?? [];
$packageId = isset($input['package_id']) ? (int)$input['package_id'] : 0;

if ($packageId <= 0) {
    sendResponse(false, "Package ID is required.", null, 400);
}

$pkgStmt = $db->prepare("SELECT * FROM custom_packages WHERE id = ? AND user_id = ? LIMIT 1");
$pkgStmt->execute([$packageId, $currentUser['user_id']]);
$pkg = $pkgStmt->fetch();

if (!$pkg) {
    sendResponse(false, "Package not found or unauthorized.", null, 404);
}

if ($pkg['status'] === 'Confirmed' || $pkg['status'] === 'Completed') {
    sendResponse(false, "Package is already {$pkg['status']}.", null, 400);
}

// Validate vendor availability for all vendors+date
$vendorStmt = $db->prepare("
    SELECT DISTINCT vendor_id FROM custom_package_services
    WHERE package_id = ? AND status = 'Active' AND vendor_id IS NOT NULL
");
$vendorStmt->execute([$packageId]);
$vendors = $vendorStmt->fetchAll(PDO::FETCH_COLUMN);

$unavailableVendors = [];
foreach ($vendors as $vid) {
    $avStmt = $db->prepare("
        SELECT is_available FROM vendor_availability WHERE vendor_id = ? AND date = ? LIMIT 1
    ");
    $avStmt->execute([$vid, $pkg['wedding_date']]);
    $av = $avStmt->fetch();
    if ($av && (int)$av['is_available'] === 0) {
        // Get vendor name
        $vNameStmt = $db->prepare("SELECT business_name FROM vendors WHERE id = ? LIMIT 1");
        $vNameStmt->execute([$vid]);
        $vRow = $vNameStmt->fetch();
        $unavailableVendors[] = $vRow['business_name'] ?? "Vendor #$vid";
    }
}

if (!empty($unavailableVendors)) {
    sendResponse(false, "The following vendor(s) are not available on {$pkg['wedding_date']}: " . implode(', ', $unavailableVendors) . ". Please replace them before confirming.", [
        'unavailable_vendors' => $unavailableVendors
    ], 409);
}

$db->beginTransaction();
try {
    // Create individual bookings per vendor
    $activeServicesStmt = $db->prepare("
        SELECT vendor_id, vendor_name, SUM(total_price) AS vendor_total, GROUP_CONCAT(service_name SEPARATOR ', ') AS services_list
        FROM custom_package_services
        WHERE package_id = ? AND status = 'Active' AND vendor_id IS NOT NULL
        GROUP BY vendor_id, vendor_name
    ");
    $activeServicesStmt->execute([$packageId]);
    $vendorGroups = $activeServicesStmt->fetchAll();

    $createdBookings = [];
    foreach ($vendorGroups as $vg) {
        // Generate booking number
        $bookingNum = 'WED-CP-' . date('Y') . '-' . rand(1000, 9999);

        $bStmt = $db->prepare("
            INSERT INTO bookings
            (booking_number, customer_id, vendor_id, wedding_date, venue_location,
             guest_count, special_requirements, total_price, status, payment_status)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'Confirmed', 'pending')
        ");
        $bStmt->execute([
            $bookingNum,
            $currentUser['user_id'],
            $vg['vendor_id'],
            $pkg['wedding_date'],
            $pkg['wedding_location'],
            $pkg['guest_count'],
            "Custom Package: {$pkg['package_name']} | Services: {$vg['services_list']}",
            $vg['vendor_total']
        ]);
        $bookingId = (int)$db->lastInsertId();
        $createdBookings[] = ['booking_id' => $bookingId, 'booking_number' => $bookingNum, 'vendor' => $vg['vendor_name']];
    }

    // Update package status to Confirmed
    $prevStatus = $pkg['status'];
    $db->prepare("UPDATE custom_packages SET status = 'Confirmed' WHERE id = ?")->execute([$packageId]);

    // Log history
    $db->prepare("
        INSERT INTO custom_package_status_history (package_id, from_status, to_status, changed_by_user_id, changed_by_role, notes)
        VALUES (?, ?, 'Confirmed', ?, 'customer', ?)
    ")->execute([$packageId, $prevStatus, $currentUser['user_id'], count($createdBookings) . ' booking(s) created']);

    // Notify customer
    $db->prepare("
        INSERT INTO notifications (user_id, title, message, type)
        VALUES (?, 'Package Confirmed! 🎉', ?, 'custom_package_confirmed')
    ")->execute([
        $currentUser['user_id'],
        "Your wedding package '{$pkg['package_name']}' has been confirmed! " . count($createdBookings) . " booking(s) have been created."
    ]);

    $db->commit();

    sendResponse(true, "Package confirmed successfully! " . count($createdBookings) . " booking(s) created.", [
        'package_id'       => $packageId,
        'package_status'   => 'Confirmed',
        'bookings_created' => $createdBookings,
    ]);

} catch (Exception $e) {
    $db->rollBack();
    sendResponse(false, "Failed to confirm package: " . $e->getMessage(), null, 500);
}
?>
