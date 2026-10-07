<?php
// backend/api/vendor/update_booking_status.php
// API for changing booking status with authentication, authorization, validation, PDO prepared statements, and transaction handling.

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(["success" => false, "message" => "Method not allowed. Use POST."]);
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

// Retrieve Vendor Record
$stmtV = $db->prepare("SELECT id FROM vendors WHERE user_id = ? LIMIT 1");
$stmtV->execute([$userId]);
$vendorRow = $stmtV->fetch(PDO::FETCH_ASSOC);

if (!$vendorRow) {
    sendResponse(false, "Vendor record not found for authenticated user.", null, 404);
}
$vendorId = (int)$vendorRow['id'];

// Parse Request Body
$input = json_decode(file_get_contents("php://input"), true) ?? $_POST;

$bookingId = isset($input['booking_id']) ? (int)$input['booking_id'] : 0;
$newStatus = isset($input['status']) ? trim($input['status']) : '';
$vendorNotes = isset($input['vendor_notes']) ? trim($input['vendor_notes']) : (isset($input['notes']) ? trim($input['notes']) : null);
$cancellationReason = isset($input['cancellation_reason']) ? trim($input['cancellation_reason']) : null;

if ($bookingId <= 0) {
    sendResponse(false, "Valid Booking ID is required.", null, 400);
}

$allowedStatuses = ['Pending', 'Accepted', 'Rejected', 'Confirmed', 'Completed', 'Cancelled'];
if (!in_array($newStatus, $allowedStatuses)) {
    sendResponse(false, "Invalid status. Allowed values: " . implode(", ", $allowedStatuses), null, 400);
}

try {
    // Transaction handling
    $db->beginTransaction();

    // Verify Authorization & ownership
    $stmtCheck = $db->prepare("SELECT id, booking_number, customer_id, custom_package_id, status FROM bookings WHERE id = ? AND vendor_id = ? FOR UPDATE");
    $stmtCheck->execute([$bookingId, $vendorId]);
    $booking = $stmtCheck->fetch(PDO::FETCH_ASSOC);

    if (!$booking) {
        $db->rollBack();
        sendResponse(false, "Booking not found or unauthorized access.", null, 403);
    }

    $currentStatus = $booking['status'];
    $customerId = (int)$booking['customer_id'];
    $customPackageId = !empty($booking['custom_package_id']) ? (int)$booking['custom_package_id'] : null;

    $completedAt = ($newStatus === 'Completed') ? date('Y-m-d H:i:s') : null;

    // Update Bookings table
    $stmtUpdate = $db->prepare(
        "UPDATE bookings 
         SET status = ?, 
             vendor_notes = COALESCE(?, vendor_notes), 
             cancellation_reason = COALESCE(?, cancellation_reason), 
             completed_at = COALESCE(?, completed_at),
             updated_at = NOW()
         WHERE id = ? AND vendor_id = ?"
    );
    $stmtUpdate->execute([$newStatus, $vendorNotes, $cancellationReason, $completedAt, $bookingId, $vendorId]);

    // If booking is linked to a Custom Package, update vendor status in custom_package_vendors table
    if ($customPackageId) {
        $cpVendorStatus = match($newStatus) {
            'Accepted'  => 'Accepted',
            'Confirmed' => 'Accepted',
            'Rejected'  => 'Rejected',
            'Cancelled' => 'Rejected',
            default     => 'Pending'
        };
        $stmtCpV = $db->prepare(
            "UPDATE custom_package_vendors 
             SET vendor_status = ?, availability_confirmed = ? 
             WHERE package_id = ? AND vendor_id = ?"
        );
        $stmtCpV->execute([$cpVendorStatus, ($cpVendorStatus === 'Accepted' ? 1 : 0), $customPackageId, $vendorId]);
    }

    // Insert Customer Notification
    $notificationTitle = "Booking Status Updated";
    $notificationMessage = match($newStatus) {
        'Accepted'  => "Great news! Your booking request #{$booking['booking_number']} has been accepted by the vendor.",
        'Rejected'  => "Your booking request #{$booking['booking_number']} was declined by the vendor." . ($cancellationReason ? " Reason: $cancellationReason" : ""),
        'Confirmed' => "Your booking #{$booking['booking_number']} is officially confirmed! The vendor is preparing for your event.",
        'Completed' => "Your event for booking #{$booking['booking_number']} has been marked as Completed. We hope you had a wonderful celebration!",
        'Cancelled' => "Booking #{$booking['booking_number']} has been cancelled." . ($cancellationReason ? " Reason: $cancellationReason" : ""),
        default     => "Status for booking #{$booking['booking_number']} is now $newStatus."
    };

    $stmtNotif = $db->prepare("INSERT INTO notifications (user_id, title, message, type) VALUES (?, ?, ?, 'booking')");
    $stmtNotif->execute([$customerId, $notificationTitle, $notificationMessage]);

    // Commit Transaction
    $db->commit();

    sendResponse(true, "Booking status updated successfully to $newStatus", [
        'booking_id' => $bookingId,
        'booking_number' => $booking['booking_number'],
        'previous_status' => $currentStatus,
        'new_status' => $newStatus,
        'vendor_notes' => $vendorNotes,
        'cancellation_reason' => $cancellationReason,
        'updated_at' => date('Y-m-d H:i:s')
    ]);

} catch (Exception $e) {
    if ($db->inTransaction()) {
        $db->rollBack();
    }
    sendResponse(false, "Failed to update booking status: " . $e->getMessage(), null, 500);
}
?>
