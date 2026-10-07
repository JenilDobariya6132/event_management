<?php
// backend/api/vendor/vendor_bookings.php
// Vendor: view list of bookings, view single booking details, and update status

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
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

$stmtV = $db->prepare("SELECT id FROM vendors WHERE user_id = ? LIMIT 1");
$stmtV->execute([$userId]);
$vendorRow = $stmtV->fetch(PDO::FETCH_ASSOC);
if (!$vendorRow) {
    sendResponse(false, "Vendor record not found.", null, 404);
}
$vendorId = (int)$vendorRow['id'];

$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';

// ── GET: single booking details or list ──────────────────────────────
if ($method === 'GET') {
    $bookingId = (int)($_GET['booking_id'] ?? 0);

    if ($action === 'details' || $bookingId > 0) {
        // Forward to vendor_booking_details script or execute query
        require __DIR__ . "/vendor_booking_details.php";
        exit;
    }

    // List bookings for logged-in vendor
    $status = $_GET['status'] ?? '';
    $where = "b.vendor_id = ?";
    $params = [$vendorId];
    if (!empty($status) && $status !== 'All') {
        $where .= " AND LOWER(b.status) = LOWER(?)";
        $params[] = $status;
    }

    $stmt = $db->prepare(
        "SELECT b.*,
                u.full_name AS customer_name, u.phone AS customer_phone, u.email AS customer_email,
                v.business_name,
                c.name AS category_name,
                vpl.package_name,
                cp.package_name AS custom_package_name, cp.package_uid
         FROM bookings b
         JOIN users u ON u.id = b.customer_id
         JOIN vendors v ON v.id = b.vendor_id
         LEFT JOIN categories c ON c.id = v.category_id
         LEFT JOIN vendor_package_listings vpl ON vpl.id = b.package_listing_id
         LEFT JOIN custom_packages cp ON cp.id = b.custom_package_id
         WHERE $where
         ORDER BY b.created_at DESC"
    );
    $stmt->execute($params);
    $bookings = $stmt->fetchAll(PDO::FETCH_ASSOC);

    sendResponse(true, "Bookings fetched successfully.", $bookings);
}

// ── POST: update status ──────────────────────────────────────────────
if ($method === 'POST') {
    require __DIR__ . "/update_booking_status.php";
    exit;
}

sendResponse(false, "Invalid request method.", null, 400);
?>
