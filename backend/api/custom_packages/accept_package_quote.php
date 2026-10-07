<?php
// backend/api/custom_packages/accept_package_quote.php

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
    sendResponse(false, "Only customers can accept quotes.", null, 403);
}

$input   = json_decode(file_get_contents("php://input"), true) ?? [];
$quoteId = isset($input['quote_id']) ? (int)$input['quote_id'] : 0;

if ($quoteId <= 0) {
    sendResponse(false, "Quote ID is required.", null, 400);
}

$quoteStmt = $db->prepare("
    SELECT cpq.*, cp.user_id AS customer_uid, cp.package_name, cp.package_uid, cp.id AS cp_id
    FROM custom_package_quotes cpq
    JOIN custom_packages cp ON cpq.package_id = cp.id
    WHERE cpq.id = ? LIMIT 1
");
$quoteStmt->execute([$quoteId]);
$quote = $quoteStmt->fetch();

if (!$quote || (int)$quote['customer_uid'] !== (int)$currentUser['user_id']) {
    sendResponse(false, "Quote not found or unauthorized.", null, 404);
}

if ($quote['status'] !== 'Sent') {
    sendResponse(false, "Only quotes with status 'Sent' can be accepted. Current: {$quote['status']}.", null, 400);
}

$db->beginTransaction();
try {
    // Accept this quote
    $db->prepare("UPDATE custom_package_quotes SET status = 'Accepted', customer_response_at = NOW() WHERE id = ?")
       ->execute([$quoteId]);

    // Notify vendor
    if ($quote['vendor_id']) {
        $vendorUserStmt = $db->prepare("SELECT user_id FROM vendors WHERE id = ? LIMIT 1");
        $vendorUserStmt->execute([$quote['vendor_id']]);
        $vUser = $vendorUserStmt->fetch();
        if ($vUser) {
            $db->prepare("
                INSERT INTO notifications (user_id, title, message, type)
                VALUES (?, 'Quote Accepted', ?, 'custom_package_quote')
            ")->execute([
                $vUser['user_id'],
                "Customer has accepted your quote of ₹" . number_format((float)$quote['quoted_price'], 2) . " for package '{$quote['package_name']}'."
            ]);
        }
    }

    // Notify customer
    $db->prepare("
        INSERT INTO notifications (user_id, title, message, type)
        VALUES (?, 'Quote Accepted', ?, 'custom_package_quote')
    ")->execute([
        $currentUser['user_id'],
        "You have accepted the quote from '{$quote['vendor_name']}' for ₹" . number_format((float)$quote['quoted_price'], 2) . "."
    ]);

    $db->commit();
    sendResponse(true, "Quote accepted successfully.", ['quote_id' => $quoteId, 'status' => 'Accepted']);

} catch (Exception $e) {
    $db->rollBack();
    sendResponse(false, "Failed to accept quote: " . $e->getMessage(), null, 500);
}
?>
