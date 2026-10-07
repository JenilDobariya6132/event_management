<?php
// backend/api/custom_packages/vendor_package_quote.php
// Vendor responds to a quote request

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

if ($currentUser['role'] !== 'vendor' && $currentUser['role'] !== 'admin') {
    sendResponse(false, "Only vendors can respond to quote requests.", null, 403);
}

$input       = getJsonInput();
$quoteId     = isset($input['quote_id']) ? (int)$input['quote_id'] : 0;
$quotedPrice = isset($input['quoted_price']) ? (float)$input['quoted_price'] : null;
$discount    = isset($input['discount_offered']) ? (float)$input['discount_offered'] : 0.0;
$quoteNotes  = isset($input['quote_notes']) ? trim($input['quote_notes']) : null;
$optionalSvc = isset($input['optional_services']) ? json_encode($input['optional_services']) : null;
$action      = isset($input['action']) ? trim($input['action']) : 'respond'; // respond | reject

if ($quoteId <= 0) {
    sendResponse(false, "Quote ID is required.", null, 400);
}

// Fetch quote
$quoteStmt = $db->prepare("
    SELECT cpq.*, cp.user_id AS customer_user_id, cp.package_name, cp.package_uid
    FROM custom_package_quotes cpq
    JOIN custom_packages cp ON cpq.package_id = cp.id
    WHERE cpq.id = ? LIMIT 1
");
$quoteStmt->execute([$quoteId]);
$quote = $quoteStmt->fetch();

if (!$quote) {
    sendResponse(false, "Quote not found.", null, 404);
}

// Verify vendor ownership of this quote
if ($currentUser['role'] === 'vendor') {
    $vendorStmt = $db->prepare("SELECT id FROM vendors WHERE user_id = ? LIMIT 1");
    $vendorStmt->execute([$currentUser['user_id']]);
    $vendorRow = $vendorStmt->fetch();
    if (!$vendorRow || (int)$vendorRow['id'] !== (int)$quote['vendor_id']) {
        sendResponse(false, "Unauthorized to respond to this quote.", null, 403);
    }
}

if ($quote['status'] === 'Accepted' || $quote['status'] === 'Rejected') {
    sendResponse(false, "Quote is already {$quote['status']}.", null, 400);
}

$newStatus = ($action === 'reject') ? 'Rejected' : 'Sent';
$finalPrice = ($quotedPrice !== null) ? $quotedPrice : (float)$quote['original_price'];

$db->prepare("
    UPDATE custom_package_quotes
    SET quoted_price = ?, discount_offered = ?, quote_notes = ?, optional_services_json = ?, status = ?, updated_at = NOW()
    WHERE id = ?
")->execute([$finalPrice, $discount, $quoteNotes, $optionalSvc, $newStatus, $quoteId]);

// Notify customer
$msg = $newStatus === 'Rejected'
    ? "Vendor '{$quote['vendor_name']}' has declined to quote for package '{$quote['package_name']}'."
    : "Vendor '{$quote['vendor_name']}' has sent a quotation of ₹" . number_format($finalPrice, 2) . " for your package '{$quote['package_name']}'.";

$db->prepare("
    INSERT INTO notifications (user_id, title, message, type)
    VALUES (?, ?, ?, 'custom_package_quote')
")->execute([$quote['customer_user_id'], "Quotation " . ($newStatus === 'Rejected' ? 'Declined' : 'Received'), $msg]);

sendResponse(true, "Quote response submitted.", [
    'quote_id'    => $quoteId,
    'status'      => $newStatus,
    'quoted_price' => $finalPrice,
]);
?>
