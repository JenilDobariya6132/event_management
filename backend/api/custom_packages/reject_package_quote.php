<?php
// backend/api/custom_packages/reject_package_quote.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = verifyToken();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, "Method not allowed.", null, 405);
}

if ($currentUser['role'] !== 'customer') {
    sendResponse(false, "Only customers can reject quotes.", null, 403);
}

$input   = json_decode(file_get_contents("php://input"), true) ?? [];
$quoteId = isset($input['quote_id']) ? (int)$input['quote_id'] : 0;
$reason  = isset($input['reason']) ? trim($input['reason']) : null;

if ($quoteId <= 0) {
    sendResponse(false, "Quote ID is required.", null, 400);
}

$quoteStmt = $db->prepare("
    SELECT cpq.*, cp.user_id AS customer_uid, cp.package_name
    FROM custom_package_quotes cpq
    JOIN custom_packages cp ON cpq.package_id = cp.id
    WHERE cpq.id = ? LIMIT 1
");
$quoteStmt->execute([$quoteId]);
$quote = $quoteStmt->fetch();

if (!$quote || (int)$quote['customer_uid'] !== (int)$currentUser['user_id']) {
    sendResponse(false, "Quote not found or unauthorized.", null, 404);
}

if (!in_array($quote['status'], ['Sent', 'Pending'])) {
    sendResponse(false, "Cannot reject quote with status: {$quote['status']}.", null, 400);
}

$db->prepare("UPDATE custom_package_quotes SET status = 'Rejected', quote_notes = CONCAT(COALESCE(quote_notes,''), ?), customer_response_at = NOW() WHERE id = ?")
   ->execute(["\n[Customer rejection reason: $reason]", $quoteId]);

// Notify vendor
if ($quote['vendor_id']) {
    $vUserStmt = $db->prepare("SELECT user_id FROM vendors WHERE id = ? LIMIT 1");
    $vUserStmt->execute([$quote['vendor_id']]);
    $vUser = $vUserStmt->fetch();
    if ($vUser) {
        $db->prepare("INSERT INTO notifications (user_id, title, message, type) VALUES (?, 'Quote Rejected', ?, 'custom_package_quote')")
           ->execute([$vUser['user_id'], "Customer has rejected your quote for package '{$quote['package_name']}'. Reason: " . ($reason ?: 'Not specified')]);
    }
}

sendResponse(true, "Quote rejected.", ['quote_id' => $quoteId, 'status' => 'Rejected']);
?>
