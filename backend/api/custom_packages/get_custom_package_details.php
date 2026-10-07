<?php
// backend/api/custom_packages/get_custom_package_details.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = verifyToken();

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendResponse(false, "Method not allowed.", null, 405);
}

$packageId = isset($_GET['id']) ? (int)$_GET['id'] : 0;
if ($packageId <= 0) {
    sendResponse(false, "Package ID is required.", null, 400);
}

// Fetch package
$stmt = $db->prepare("SELECT cp.*, u.full_name AS customer_name, u.email AS customer_email, u.phone AS customer_phone
                      FROM custom_packages cp
                      JOIN users u ON cp.user_id = u.id
                      WHERE cp.id = ? LIMIT 1");
$stmt->execute([$packageId]);
$package = $stmt->fetch();

if (!$package) {
    sendResponse(false, "Package not found.", null, 404);
}

// Authorization: customer can only see their own
if ($currentUser['role'] === 'customer' && (int)$package['user_id'] !== (int)$currentUser['user_id']) {
    sendResponse(false, "Unauthorized.", null, 403);
}

// Fetch active services
$svcStmt = $db->prepare("
    SELECT cps.*, v.rating AS vendor_rating, v.profile_image AS vendor_image, v.city AS vendor_city
    FROM custom_package_services cps
    LEFT JOIN vendors v ON cps.vendor_id = v.id
    WHERE cps.package_id = ? AND cps.status = 'Active'
    ORDER BY cps.category_name ASC
");
$svcStmt->execute([$packageId]);
$services = $svcStmt->fetchAll();

// Decode options_json
foreach ($services as &$svc) {
    if (!empty($svc['options_json'])) {
        $svc['options'] = json_decode($svc['options_json'], true);
    } else {
        $svc['options'] = [];
    }
}

// Fetch quotes
$quoteStmt = $db->prepare("
    SELECT cpq.*, v.business_name, v.rating AS vendor_rating
    FROM custom_package_quotes cpq
    LEFT JOIN vendors v ON cpq.vendor_id = v.id
    WHERE cpq.package_id = ?
    ORDER BY cpq.created_at DESC
");
$quoteStmt->execute([$packageId]);
$quotes = $quoteStmt->fetchAll();

// Fetch status history
$histStmt = $db->prepare("
    SELECT cpsh.*, u.full_name AS changed_by_name
    FROM custom_package_status_history cpsh
    JOIN users u ON cpsh.changed_by_user_id = u.id
    WHERE cpsh.package_id = ?
    ORDER BY cpsh.changed_at DESC
");
$histStmt->execute([$packageId]);
$history = $histStmt->fetchAll();

// Fetch payments
$payStmt = $db->prepare("SELECT * FROM custom_package_payments WHERE package_id = ? ORDER BY payment_date DESC");
$payStmt->execute([$packageId]);
$payments = $payStmt->fetchAll();

$package['services']  = $services;
$package['quotes']    = $quotes;
$package['history']   = $history;
$package['payments']  = $payments;

// Budget stats
$budget    = (float)($package['budget'] ?? 1);
$grandTotal = (float)($package['grand_total'] ?? 0);
$package['budget_used_percent'] = $budget > 0 ? round(($grandTotal / $budget) * 100, 1) : 0;
$package['is_over_budget']      = $grandTotal > $budget;
$package['remaining_budget']    = $budget - $grandTotal;

sendResponse(true, "Package details fetched.", $package);
?>
