<?php
// backend/api/vendor/quotation_response.php
// Customer accepts or rejects a quotation → triggers booking creation

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = requireRole('customer');
$userId = (int)$currentUser['user_id'];

$input  = json_decode(file_get_contents("php://input"), true) ?? [];
$qId    = (int)($input['quotation_id'] ?? 0);
$action = $input['action'] ?? ''; // 'accept' or 'reject'

if ($qId <= 0 || !in_array($action, ['accept', 'reject'])) {
    sendResponse(false, "quotation_id and action (accept/reject) are required.", null, 400);
}

// Verify quotation belongs to this customer and is in Sent status
$qStmt = $db->prepare(
    "SELECT q.*, v.id AS vendor_id_val, v.business_name, u.full_name AS vendor_owner,
            v.user_id AS vendor_user_id
     FROM quotations q
     JOIN vendors v ON v.id = q.vendor_id
     JOIN users u ON u.id = v.user_id
     WHERE q.id = ? AND q.customer_id = ? AND q.status = 'Sent'"
);
$qStmt->execute([$qId, $userId]);
$quotation = $qStmt->fetch();
if (!$quotation) {
    sendResponse(false, "Quotation not found or not in Sent status.", null, 404);
}

$db->beginTransaction();
try {
    if ($action === 'accept') {
        // Update quotation status
        $db->prepare("UPDATE quotations SET status='Accepted', customer_response_at=NOW() WHERE id=?")
           ->execute([$qId]);

        // Create/confirm booking if it's a custom package service quotation
        $bookingId = $quotation['booking_id'];
        if (!$bookingId && $quotation['custom_package_id']) {
            // Get package details for booking creation
            $cpStmt = $db->prepare("SELECT * FROM custom_packages WHERE id=?");
            $cpStmt->execute([$quotation['custom_package_id']]);
            $cp = $cpStmt->fetch();

            if ($cp) {
                $bNum = 'BK-' . date('Y') . '-' . strtoupper(substr(uniqid(), -6));
                $db->prepare(
                    "INSERT INTO bookings (booking_number, customer_id, vendor_id, custom_package_id,
                     wedding_date, venue_location, guest_count, total_price, status, payment_status)
                     VALUES (?,?,?,?,?,?,?,?,'Accepted','pending')"
                )->execute([
                    $bNum, $userId, $quotation['vendor_id'],
                    $quotation['custom_package_id'],
                    $cp['wedding_date'], $cp['wedding_location'], $cp['guest_count'],
                    $quotation['grand_total'],
                ]);
                $bookingId = (int)$db->lastInsertId();
                // Link booking to quotation
                $db->prepare("UPDATE quotations SET booking_id=? WHERE id=?")->execute([$bookingId, $qId]);
            }
        }

        // Update custom_package_services status
        if ($quotation['package_service_id']) {
            $db->prepare("UPDATE custom_package_services SET status='Accepted' WHERE id=?")
               ->execute([$quotation['package_service_id']]);
        }

        // Notify vendor
        $db->prepare(
            "INSERT INTO notifications (user_id, title, message, type) VALUES (?, 'Quotation Accepted! 🎉', ?, 'quotation')"
        )->execute([
            $quotation['vendor_user_id'],
            "Your quotation #{$quotation['quotation_number']} has been accepted by the customer. A booking has been created."
        ]);

        sendResponse(true, "Quotation accepted! Booking has been created.", [
            'booking_id' => $bookingId,
            'quotation_number' => $quotation['quotation_number'],
        ]);
    }
    else {
        // Reject
        $reason = $input['reason'] ?? null;
        $db->prepare("UPDATE quotations SET status='Rejected', customer_response_at=NOW(), notes=CONCAT(IFNULL(notes,''), ' | Customer rejection reason: ', IFNULL(?,'Not specified')) WHERE id=?")
           ->execute([$reason, $qId]);

        if ($quotation['package_service_id']) {
            $db->prepare("UPDATE custom_package_services SET status='Rejected' WHERE id=?")
               ->execute([$quotation['package_service_id']]);
        }

        // Notify vendor
        $db->prepare(
            "INSERT INTO notifications (user_id, title, message, type) VALUES (?, 'Quotation Rejected', ?, 'quotation')"
        )->execute([
            $quotation['vendor_user_id'],
            "Your quotation #{$quotation['quotation_number']} was rejected by the customer." . ($reason ? " Reason: $reason" : '')
        ]);

        sendResponse(true, "Quotation rejected.", []);
    }
    $db->commit();
} catch (Exception $e) {
    $db->rollBack();
    sendResponse(false, "Action failed: " . $e->getMessage(), null, 500);
}
?>
