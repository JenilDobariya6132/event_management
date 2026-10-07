<?php
// backend/api/custom_packages/add_package_service.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/validation.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = verifyToken();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, "Method not allowed.", null, 405);
}

$input = getJsonInput();

$packageId       = isset($input['package_id']) ? (int)$input['package_id'] : 0;
$categoryId      = isset($input['category_id']) ? (int)$input['category_id'] : null;
$categoryName    = isset($input['category_name']) ? trim($input['category_name']) : '';
$vendorId        = isset($input['vendor_id']) ? (int)$input['vendor_id'] : null;
$vendorName      = isset($input['vendor_name']) ? trim($input['vendor_name']) : '';
$serviceId       = isset($input['service_id']) ? (int)$input['service_id'] : null;
$vendorPackageId = isset($input['vendor_package_id']) ? (int)$input['vendor_package_id'] : null;
$serviceName     = isset($input['service_name']) ? trim($input['service_name']) : '';
$packageOptName  = isset($input['package_option_name']) ? trim($input['package_option_name']) : null;
$quantity        = isset($input['quantity']) ? max(1, (int)$input['quantity']) : 1;
$unitPrice       = isset($input['unit_price']) ? (float)$input['unit_price'] : 0.0;
$additionalPrice = isset($input['additional_price']) ? (float)$input['additional_price'] : 0.0;
$pricePerPlate   = isset($input['price_per_plate']) ? (float)$input['price_per_plate'] : null;
$optionsJson     = isset($input['options']) ? json_encode($input['options']) : null;
$notes           = isset($input['notes']) ? trim($input['notes']) : null;

if ($packageId <= 0 || empty($serviceName)) {
    sendResponse(false, "Package ID and service name are required.", null, 400);
}

// Ownership check
$ownerStmt = $db->prepare("SELECT user_id, status, guest_count FROM custom_packages WHERE id = ? LIMIT 1");
$ownerStmt->execute([$packageId]);
$pkg = $ownerStmt->fetch();

if (!$pkg) {
    sendResponse(false, "Package not found.", null, 404);
}

if ($currentUser['role'] === 'customer' && (int)$pkg['user_id'] !== (int)$currentUser['user_id']) {
    sendResponse(false, "Unauthorized.", null, 403);
}

// Calculate total price
// For catering: price_per_plate × guest_count
$totalPrice = 0.0;
if ($pricePerPlate !== null && $pricePerPlate > 0) {
    $guestCount  = (int)$pkg['guest_count'];
    $totalPrice  = ($pricePerPlate * $guestCount * $quantity) + $additionalPrice;
    $unitPrice   = $pricePerPlate * $guestCount;
} else {
    $totalPrice = ($unitPrice * $quantity) + $additionalPrice;
}

$db->beginTransaction();
try {
    // Upsert: if same vendor+category already active, replace
    if ($vendorId && $categoryId) {
        $checkStmt = $db->prepare("
            SELECT id FROM custom_package_services
            WHERE package_id = ? AND vendor_id = ? AND category_id = ? AND status = 'Active'
            LIMIT 1
        ");
        $checkStmt->execute([$packageId, $vendorId, $categoryId]);
        $existing = $checkStmt->fetch();

        if ($existing) {
            // Replace existing
            $updateStmt = $db->prepare("
                UPDATE custom_package_services SET
                service_name = ?, package_option_name = ?, quantity = ?,
                unit_price = ?, additional_price = ?, total_price = ?,
                price_per_plate = ?, options_json = ?, notes = ?, vendor_package_id = ?,
                updated_at = NOW()
                WHERE id = ?
            ");
            $updateStmt->execute([
                $serviceName, $packageOptName, $quantity,
                $unitPrice, $additionalPrice, $totalPrice,
                $pricePerPlate, $optionsJson, $notes, $vendorPackageId ?: null,
                $existing['id']
            ]);
            $serviceRecordId = $existing['id'];
        } else {
            $serviceRecordId = null;
        }
    }

    if (!isset($serviceRecordId) || !$serviceRecordId) {
        $insertStmt = $db->prepare("
            INSERT INTO custom_package_services
            (package_id, category_id, category_name, vendor_id, vendor_name,
             service_id, vendor_package_id, service_name, package_option_name,
             quantity, unit_price, additional_price, total_price, price_per_plate,
             options_json, notes, status)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Active')
        ");
        $insertStmt->execute([
            $packageId, $categoryId ?: null, $categoryName,
            $vendorId ?: null, $vendorName,
            $serviceId ?: null, $vendorPackageId ?: null,
            $serviceName, $packageOptName,
            $quantity, $unitPrice, $additionalPrice, $totalPrice, $pricePerPlate,
            $optionsJson, $notes
        ]);
        $serviceRecordId = (int)$db->lastInsertId();
    }

    // Upsert vendor summary
    if ($vendorId) {
        $vendorTotalStmt = $db->prepare("
            SELECT SUM(total_price) AS vtotal FROM custom_package_services
            WHERE package_id = ? AND vendor_id = ? AND status = 'Active'
        ");
        $vendorTotalStmt->execute([$packageId, $vendorId]);
        $vtRow   = $vendorTotalStmt->fetch();
        $vtotal  = (float)($vtRow['vtotal'] ?? 0);

        $upsertVendorStmt = $db->prepare("
            INSERT INTO custom_package_vendors (package_id, vendor_id, vendor_name, category_name, vendor_total)
            VALUES (?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE vendor_name = VALUES(vendor_name), category_name = VALUES(category_name), vendor_total = VALUES(vendor_total)
        ");
        $upsertVendorStmt->execute([$packageId, $vendorId, $vendorName, $categoryName, $vtotal]);
    }

    // Recalculate package totals
    _recalculatePackageTotals($db, $packageId);

    $db->commit();

    // Fetch updated service record
    $svcStmt = $db->prepare("SELECT * FROM custom_package_services WHERE id = ? LIMIT 1");
    $svcStmt->execute([$serviceRecordId]);
    $service = $svcStmt->fetch();

    // Fetch updated package totals
    $pkgStmt = $db->prepare("SELECT subtotal, discount, tax, additional_charges, grand_total FROM custom_packages WHERE id = ? LIMIT 1");
    $pkgStmt->execute([$packageId]);
    $pkgTotals = $pkgStmt->fetch();

    sendResponse(true, "Service added to package.", [
        'service' => $service,
        'package_totals' => $pkgTotals
    ], 201);

} catch (Exception $e) {
    $db->rollBack();
    sendResponse(false, "Failed to add service: " . $e->getMessage(), null, 500);
}

function _recalculatePackageTotals(PDO $db, int $packageId): void {
    $totStmt = $db->prepare("
        SELECT SUM(total_price) AS subtotal FROM custom_package_services
        WHERE package_id = ? AND status = 'Active'
    ");
    $totStmt->execute([$packageId]);
    $row      = $totStmt->fetch();
    $subtotal = (float)($row['subtotal'] ?? 0);
    $tax      = round($subtotal * 0.18, 2); // 18% GST
    $discount = 0.00;
    $additional = 0.00;
    $grandTotal = $subtotal + $tax + $additional - $discount;

    $upStmt = $db->prepare("
        UPDATE custom_packages SET subtotal = ?, tax = ?, discount = ?, additional_charges = ?, grand_total = ?
        WHERE id = ?
    ");
    $upStmt->execute([$subtotal, $tax, $discount, $additional, $grandTotal, $packageId]);
}
?>
