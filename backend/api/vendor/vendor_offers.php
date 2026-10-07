<?php
// backend/api/vendor/vendor_offers.php
// Vendor promotional offers & coupon codes

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = requireRole('vendor');
$userId = (int)$currentUser['user_id'];

$stmtV = $db->prepare("SELECT id FROM vendors WHERE user_id = ? LIMIT 1");
$stmtV->execute([$userId]);
$vendorRow = $stmtV->fetch();
if (!$vendorRow) sendResponse(false, "Vendor not found.", null, 404);
$vendorId = (int)$vendorRow['id'];

$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';
$input  = json_decode(file_get_contents("php://input"), true) ?? [];

if ($method === 'GET') {
    $stmt = $db->prepare("SELECT * FROM vendor_offers WHERE vendor_id = ? ORDER BY created_at DESC");
    $stmt->execute([$vendorId]);
    sendResponse(true, "Offers fetched.", $stmt->fetchAll());
}
elseif ($method === 'POST' && $action === 'add') {
    $title     = trim($input['title'] ?? '');
    $validFrom = $input['valid_from'] ?? date('Y-m-d');
    $validUntil= $input['valid_until'] ?? '';
    if (empty($title) || empty($validUntil)) {
        sendResponse(false, "Title and valid_until are required.", null, 400);
    }
    // Auto-generate coupon code
    $couponCode = strtoupper($input['coupon_code'] ?? substr(preg_replace('/[^A-Z0-9]/', '', strtoupper($title)), 0, 6) . rand(10, 99));
    // Ensure unique
    $checkStmt = $db->prepare("SELECT id FROM vendor_offers WHERE coupon_code = ?");
    $checkStmt->execute([$couponCode]);
    if ($checkStmt->fetch()) $couponCode .= rand(1, 9);

    $stmt = $db->prepare(
        "INSERT INTO vendor_offers (vendor_id, title, description, offer_type, coupon_code,
         discount_percentage, discount_flat, max_discount, min_booking_amount, valid_from, valid_until, max_uses, is_active)
         VALUES (?,?,?,?,?,?,?,?,?,?,?,?,1)"
    );
    $stmt->execute([
        $vendorId, $title, $input['description'] ?? null,
        $input['offer_type'] ?? 'percentage', $couponCode,
        (float)($input['discount_percentage'] ?? 0),
        (float)($input['discount_flat'] ?? 0),
        $input['max_discount'] ? (float)$input['max_discount'] : null,
        (float)($input['min_booking_amount'] ?? 0),
        $validFrom, $validUntil,
        $input['max_uses'] ? (int)$input['max_uses'] : null,
    ]);
    sendResponse(true, "Offer created.", ['offer_id' => (int)$db->lastInsertId(), 'coupon_code' => $couponCode]);
}
elseif ($method === 'POST' && $action === 'toggle') {
    $offerId = (int)($input['offer_id'] ?? 0);
    $db->prepare("UPDATE vendor_offers SET is_active = !is_active WHERE id = ? AND vendor_id = ?")->execute([$offerId, $vendorId]);
    sendResponse(true, "Offer status toggled.");
}
elseif ($method === 'POST' && $action === 'delete') {
    $offerId = (int)($input['offer_id'] ?? 0);
    $db->prepare("DELETE FROM vendor_offers WHERE id = ? AND vendor_id = ?")->execute([$offerId, $vendorId]);
    sendResponse(true, "Offer deleted.");
}
else {
    sendResponse(false, "Invalid action.", null, 400);
}
?>
