<?php
// backend/api/admin/vendors.php
// GET  -> list vendors, optional ?status=pending|approved|rejected
// POST -> { vendor_id, action: "approve"|"reject" }

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

requireRole('admin');

$db = (new Database())->getConnection();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $input    = json_decode(file_get_contents("php://input"), true);
    $vendorId = (int)($input['vendor_id'] ?? 0);
    $action   = $input['action'] ?? '';

    if ($vendorId <= 0 || !in_array($action, ['approve', 'reject'], true)) {
        sendResponse(false, "A valid vendor_id and action (approve|reject) are required.", null, 400);
    }

    $check = $db->prepare("SELECT id FROM vendors WHERE id = ? LIMIT 1");
    $check->execute([$vendorId]);
    if (!$check->fetch()) {
        sendResponse(false, "Vendor not found.", null, 404);
    }

    $status = $action === 'approve' ? 'approved' : 'rejected';
    $stmt = $db->prepare("UPDATE vendors SET status = ? WHERE id = ?");
    $stmt->execute([$status, $vendorId]);

    sendResponse(true, "Vendor " . $status . " successfully.", [
        'vendor_id' => $vendorId,
        'status'    => $status,
    ]);
}

$statusFilter = isset($_GET['status']) ? $_GET['status'] : '';

$query = "SELECT v.id, v.business_name, v.city, v.starting_price, v.rating, v.status, v.created_at,
                 c.name AS category_name, u.full_name AS owner_name, u.email, u.phone
          FROM vendors v
          JOIN categories c ON v.category_id = c.id
          JOIN users u ON v.user_id = u.id";
$params = [];

if (in_array($statusFilter, ['pending', 'approved', 'rejected'], true)) {
    $query .= " WHERE v.status = ?";
    $params[] = $statusFilter;
}
$query .= " ORDER BY v.id DESC";

$stmt = $db->prepare($query);
$stmt->execute($params);

sendResponse(true, "Vendors loaded.", $stmt->fetchAll());
?>
