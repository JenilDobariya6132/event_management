<?php
// backend/api/vendor/vendor_custom_requests.php
// Vendor views custom package requests relevant to their category

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = requireRole('vendor');
$userId = (int)$currentUser['user_id'];

$stmtV = $db->prepare("SELECT id, category_id FROM vendors WHERE user_id = ? LIMIT 1");
$stmtV->execute([$userId]);
$vendorRow = $stmtV->fetch();
if (!$vendorRow) sendResponse(false, "Vendor not found.", null, 404);
$vendorId   = (int)$vendorRow['id'];
$categoryId = (int)$vendorRow['category_id'];

$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';
$input  = json_decode(file_get_contents("php://input"), true) ?? [];

// ── GET: list custom package requests for this vendor's category ────
if ($method === 'GET' && empty($action)) {
    $statusFilter = $_GET['status'] ?? '';

    $where = "cps.vendor_id = ? OR (cps.category_id = ? AND cps.vendor_id IS NULL)";
    $params = [$vendorId, $categoryId];
    if (!empty($statusFilter)) { $where .= " AND cps.status = ?"; $params[] = $statusFilter; }

    $stmt = $db->prepare(
        "SELECT cps.*, cp.package_uid, cp.package_name, cp.wedding_date, cp.wedding_location,
                cp.guest_count, cp.budget, cp.wedding_style, cp.special_requirements,
                cp.status AS package_status,
                u.full_name AS customer_name, u.phone AS customer_phone, u.email AS customer_email,
                cat.name AS category_name
         FROM custom_package_services cps
         JOIN custom_packages cp ON cp.id = cps.package_id
         JOIN users u ON u.id = cp.user_id
         LEFT JOIN categories cat ON cat.id = cps.category_id
         WHERE $where
         ORDER BY cp.created_at DESC"
    );
    $stmt->execute($params);
    $requests = $stmt->fetchAll();
    sendResponse(true, "Custom package requests fetched.", $requests);
}

// ── GET: single request details ──────────────────────────────────────
if ($method === 'GET' && $action === 'details') {
    $serviceId = (int)($_GET['service_id'] ?? 0);
    $stmt = $db->prepare(
        "SELECT cps.*, cp.*, u.full_name AS customer_name, u.phone AS customer_phone, u.email AS customer_email,
                cat.name AS category_name
         FROM custom_package_services cps
         JOIN custom_packages cp ON cp.id = cps.package_id
         JOIN users u ON u.id = cp.user_id
         LEFT JOIN categories cat ON cat.id = cps.category_id
         WHERE cps.id = ? AND (cps.vendor_id = ? OR cps.category_id = ?)"
    );
    $stmt->execute([$serviceId, $vendorId, $categoryId]);
    $req = $stmt->fetch();
    if (!$req) sendResponse(false, "Request not found.", null, 404);

    // Also get any existing quotation
    $qStmt = $db->prepare(
        "SELECT q.*, qi.item_name, qi.quantity, qi.unit_price, qi.subtotal
         FROM quotations q
         LEFT JOIN quotation_items qi ON qi.quotation_id = q.id
         WHERE q.vendor_id = ? AND q.package_service_id = ?
         ORDER BY q.created_at DESC LIMIT 1"
    );
    $qStmt->execute([$vendorId, $serviceId]);
    $req['existing_quotation'] = $qStmt->fetchAll();

    sendResponse(true, "Request details fetched.", $req);
}

// ── POST: claim a request (assign this vendor to the service slot) ───
if ($method === 'POST' && $action === 'claim') {
    $serviceId = (int)($input['service_id'] ?? 0);
    $db->prepare(
        "UPDATE custom_package_services SET vendor_id = ?, status = 'Quote Requested'
         WHERE id = ? AND category_id = ? AND (vendor_id IS NULL OR vendor_id = ?)"
    )->execute([$vendorId, $serviceId, $categoryId, $vendorId]);
    sendResponse(true, "Request claimed. Please create a quotation.");
}

sendResponse(false, "Invalid action.", null, 400);
?>
