<?php
// backend/api/custom_packages/remove_package_service.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = verifyToken();

$serviceId = 0;
if ($_SERVER['REQUEST_METHOD'] === 'DELETE') {
    $serviceId = isset($_GET['service_id']) ? (int)$_GET['service_id'] : 0;
} elseif ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $input     = json_decode(file_get_contents("php://input"), true) ?? [];
    $serviceId = isset($input['service_id']) ? (int)$input['service_id'] : 0;
} else {
    sendResponse(false, "Method not allowed.", null, 405);
}

if ($serviceId <= 0) {
    sendResponse(false, "Service ID is required.", null, 400);
}

// Fetch service and check ownership via package
$svcStmt = $db->prepare("
    SELECT cps.*, cp.user_id, cp.status AS pkg_status
    FROM custom_package_services cps
    JOIN custom_packages cp ON cps.package_id = cp.id
    WHERE cps.id = ? LIMIT 1
");
$svcStmt->execute([$serviceId]);
$svc = $svcStmt->fetch();

if (!$svc) {
    sendResponse(false, "Service not found.", null, 404);
}

if ($currentUser['role'] === 'customer' && (int)$svc['user_id'] !== (int)$currentUser['user_id']) {
    sendResponse(false, "Unauthorized.", null, 403);
}

if (in_array($svc['pkg_status'], ['Confirmed', 'Completed'])) {
    sendResponse(false, "Cannot remove services from a confirmed/completed package.", null, 400);
}

$packageId = (int)$svc['package_id'];
$vendorId  = $svc['vendor_id'] ? (int)$svc['vendor_id'] : null;

// Soft-delete: mark as Removed
$removeStmt = $db->prepare("UPDATE custom_package_services SET status = 'Removed' WHERE id = ?");
$removeStmt->execute([$serviceId]);

// Update vendor total
if ($vendorId) {
    $vTotStmt = $db->prepare("
        SELECT SUM(total_price) AS vtotal FROM custom_package_services
        WHERE package_id = ? AND vendor_id = ? AND status = 'Active'
    ");
    $vTotStmt->execute([$packageId, $vendorId]);
    $vRow   = $vTotStmt->fetch();
    $vtotal = (float)($vRow['vtotal'] ?? 0);

    if ($vtotal == 0) {
        $db->prepare("DELETE FROM custom_package_vendors WHERE package_id = ? AND vendor_id = ?")->execute([$packageId, $vendorId]);
    } else {
        $db->prepare("UPDATE custom_package_vendors SET vendor_total = ? WHERE package_id = ? AND vendor_id = ?")->execute([$vtotal, $packageId, $vendorId]);
    }
}

// Recalculate package totals
$totStmt = $db->prepare("SELECT SUM(total_price) AS subtotal FROM custom_package_services WHERE package_id = ? AND status = 'Active'");
$totStmt->execute([$packageId]);
$row      = $totStmt->fetch();
$subtotal = (float)($row['subtotal'] ?? 0);
$tax      = round($subtotal * 0.18, 2);
$grandTotal = $subtotal + $tax;

$db->prepare("UPDATE custom_packages SET subtotal = ?, tax = ?, grand_total = ? WHERE id = ?")
   ->execute([$subtotal, $tax, $grandTotal, $packageId]);

// Fetch updated totals
$pkgStmt = $db->prepare("SELECT subtotal, discount, tax, additional_charges, grand_total FROM custom_packages WHERE id = ? LIMIT 1");
$pkgStmt->execute([$packageId]);
$pkgTotals = $pkgStmt->fetch();

sendResponse(true, "Service removed from package.", ['package_totals' => $pkgTotals]);
?>
