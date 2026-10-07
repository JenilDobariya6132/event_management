<?php
// backend/api/custom_packages/request_package_quote.php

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

if ($currentUser['role'] !== 'customer') {
    sendResponse(false, "Only customers can request quotes.", null, 403);
}

$input     = getJsonInput();
$packageId = isset($input['package_id']) ? (int)$input['package_id'] : 0;
$notes     = isset($input['notes']) ? trim($input['notes']) : null;

if ($packageId <= 0) {
    sendResponse(false, "Package ID is required.", null, 400);
}

// Ownership check
$pkgStmt = $db->prepare("SELECT * FROM custom_packages WHERE id = ? AND user_id = ? LIMIT 1");
$pkgStmt->execute([$packageId, $currentUser['user_id']]);
$pkg = $pkgStmt->fetch();

if (!$pkg) {
    sendResponse(false, "Package not found or unauthorized.", null, 404);
}

if ($pkg['status'] === 'Confirmed' || $pkg['status'] === 'Completed') {
    sendResponse(false, "Package is already {$pkg['status']}.", null, 400);
}

// Get all unique vendors in this package
$vendorStmt = $db->prepare("
    SELECT DISTINCT vendor_id, vendor_name,
           SUM(total_price) AS vendor_total
    FROM custom_package_services
    WHERE package_id = ? AND status = 'Active' AND vendor_id IS NOT NULL
    GROUP BY vendor_id, vendor_name
");
$vendorStmt->execute([$packageId]);
$vendors = $vendorStmt->fetchAll();

if (empty($vendors)) {
    sendResponse(false, "No services/vendors in this package. Please add services first.", null, 400);
}

$db->beginTransaction();
try {
    $expiresAt = date('Y-m-d', strtotime('+7 days'));
    $quotesCreated = [];

    foreach ($vendors as $vendor) {
        // Check if quote already exists for this vendor+package
        $existingStmt = $db->prepare("
            SELECT id FROM custom_package_quotes
            WHERE package_id = ? AND vendor_id = ? AND status NOT IN ('Rejected','Expired')
            LIMIT 1
        ");
        $existingStmt->execute([$packageId, $vendor['vendor_id']]);
        if ($existingStmt->fetch()) {
            continue; // Skip already-quoted vendors
        }

        $quoteStmt = $db->prepare("
            INSERT INTO custom_package_quotes
            (package_id, vendor_id, vendor_name, original_price, quoted_price, quote_notes, status, expires_at)
            VALUES (?, ?, ?, ?, ?, ?, 'Pending', ?)
        ");
        $quoteStmt->execute([
            $packageId,
            $vendor['vendor_id'],
            $vendor['vendor_name'],
            $vendor['vendor_total'],
            $vendor['vendor_total'],
            $notes,
            $expiresAt
        ]);
        $quotesCreated[] = $db->lastInsertId();

        // Notify vendor (insert notification)
        $notifStmt = $db->prepare("
            SELECT user_id FROM vendors WHERE id = ? LIMIT 1
        ");
        $notifStmt->execute([$vendor['vendor_id']]);
        $vendorUser = $notifStmt->fetch();
        if ($vendorUser) {
            $db->prepare("
                INSERT INTO notifications (user_id, title, message, type)
                VALUES (?, 'New Custom Package Quote Request', ?, 'custom_package_quote')
            ")->execute([
                $vendorUser['user_id'],
                "You have received a quote request for Custom Package #{$pkg['package_uid']} — {$pkg['package_name']}. Please review and respond."
            ]);
        }
    }

    // Update package status
    $prevStatus = $pkg['status'];
    $db->prepare("UPDATE custom_packages SET status = 'Quote Requested' WHERE id = ?")->execute([$packageId]);

    // Log status history
    $db->prepare("
        INSERT INTO custom_package_status_history (package_id, from_status, to_status, changed_by_user_id, changed_by_role, notes)
        VALUES (?, ?, 'Quote Requested', ?, 'customer', 'Customer requested quotes from vendors')
    ")->execute([$packageId, $prevStatus, $currentUser['user_id']]);

    // Notify customer confirmation
    $db->prepare("
        INSERT INTO notifications (user_id, title, message, type)
        VALUES (?, 'Quote Request Sent', ?, 'custom_package_quote')
    ")->execute([
        $currentUser['user_id'],
        "Your quote request for package '{$pkg['package_name']}' has been sent to " . count($vendors) . " vendor(s). You'll be notified when they respond."
    ]);

    $db->commit();

    sendResponse(true, "Quote request sent to " . count($vendors) . " vendor(s).", [
        'package_id'     => $packageId,
        'quotes_created' => count($quotesCreated),
        'vendors_count'  => count($vendors),
        'expires_at'     => $expiresAt,
    ]);

} catch (Exception $e) {
    $db->rollBack();
    sendResponse(false, "Failed to send quote request: " . $e->getMessage(), null, 500);
}
?>
