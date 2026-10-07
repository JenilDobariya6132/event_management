<?php
// backend/api/custom_packages/get_custom_packages.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = verifyToken();

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendResponse(false, "Method not allowed.", null, 405);
}

$userId  = (int)$currentUser['user_id'];
$role    = $currentUser['role'];
$status  = isset($_GET['status']) ? trim($_GET['status']) : '';
$limit   = isset($_GET['limit']) ? (int)$_GET['limit'] : 50;
$offset  = isset($_GET['offset']) ? (int)$_GET['offset'] : 0;

if ($role === 'customer') {
    $query = "
        SELECT cp.*,
               (SELECT COUNT(*) FROM custom_package_services cps WHERE cps.package_id = cp.id AND cps.status = 'Active') AS service_count,
               (SELECT COUNT(*) FROM custom_package_quotes cpq WHERE cpq.package_id = cp.id) AS quote_count
        FROM custom_packages cp
        WHERE cp.user_id = ?
    ";
    $params = [$userId];
} elseif ($role === 'vendor') {
    // Vendors see packages where their vendor is included
    $stmtV = $db->prepare("SELECT id FROM vendors WHERE user_id = ? LIMIT 1");
    $stmtV->execute([$userId]);
    $v = $stmtV->fetch();
    $vendorId = $v ? (int)$v['id'] : 0;

    $query = "
        SELECT DISTINCT cp.*,
               (SELECT COUNT(*) FROM custom_package_services cps WHERE cps.package_id = cp.id AND cps.status = 'Active') AS service_count,
               (SELECT COUNT(*) FROM custom_package_quotes cpq WHERE cpq.package_id = cp.id) AS quote_count
        FROM custom_packages cp
        INNER JOIN custom_package_services cps ON cps.package_id = cp.id
        WHERE cps.vendor_id = ? AND cps.status = 'Active'
    ";
    $params = [$vendorId];
} else {
    // Admin sees all
    $query = "
        SELECT cp.*, u.full_name AS customer_name, u.email AS customer_email,
               (SELECT COUNT(*) FROM custom_package_services cps WHERE cps.package_id = cp.id AND cps.status = 'Active') AS service_count,
               (SELECT COUNT(*) FROM custom_package_quotes cpq WHERE cpq.package_id = cp.id) AS quote_count
        FROM custom_packages cp
        JOIN users u ON cp.user_id = u.id
        WHERE 1=1
    ";
    $params = [];
}

if (!empty($status)) {
    $query .= " AND cp.status = ?";
    $params[] = $status;
}

$query .= " ORDER BY cp.updated_at DESC LIMIT ? OFFSET ?";
$params[] = $limit;
$params[] = $offset;

$stmt = $db->prepare($query);
$stmt->execute($params);
$packages = $stmt->fetchAll();

// Attach budget percentage
foreach ($packages as &$pkg) {
    $budget    = (float)($pkg['budget'] ?? 1);
    $grandTotal = (float)($pkg['grand_total'] ?? 0);
    $pkg['budget_used_percent'] = $budget > 0 ? round(($grandTotal / $budget) * 100, 1) : 0;
    $pkg['is_over_budget']      = $grandTotal > $budget;
}

sendResponse(true, "Custom packages fetched.", $packages);
?>
