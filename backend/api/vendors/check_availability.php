<?php
// backend/api/vendors/check_availability.php
// Check if a venue or vendor is available or booked on a specific date

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";

$db = (new Database())->getConnection();

$vendorId = isset($_GET['vendor_id']) ? (int)$_GET['vendor_id'] : 0;
$date = isset($_GET['date']) ? trim($_GET['date']) : '';

if ($vendorId <= 0 || empty($date)) {
    sendResponse(false, "vendor_id and date (YYYY-MM-DD) parameters are required.", null, 400);
}

try {
    // 1. Check if there is an active booking on this date for this vendor/venue
    $stmtBooking = $db->prepare(
        "SELECT id, booking_number, status, payment_status 
         FROM bookings 
         WHERE vendor_id = ? AND wedding_date = ? AND status NOT IN ('Cancelled', 'Rejected') 
         LIMIT 1"
    );
    $stmtBooking->execute([$vendorId, $date]);
    $existingBooking = $stmtBooking->fetch();

    if ($existingBooking) {
        sendResponse(true, "Venue/Vendor is already booked on this date.", [
            "vendor_id" => $vendorId,
            "date" => $date,
            "is_available" => false,
            "status" => "booked",
            "reason" => "Already booked on $date (Booking #" . $existingBooking['booking_number'] . ")",
            "booking_id" => $existingBooking['id']
        ]);
        exit;
    }

    // 2. Check vendor_availability table for manual blocks by vendor
    $stmtAvail = $db->prepare(
        "SELECT is_available, notes FROM vendor_availability WHERE vendor_id = ? AND date = ? LIMIT 1"
    );
    $stmtAvail->execute([$vendorId, $date]);
    $availRecord = $stmtAvail->fetch();

    if ($availRecord && (int)$availRecord['is_available'] === 0) {
        sendResponse(true, "Venue/Vendor is marked unavailable on this date.", [
            "vendor_id" => $vendorId,
            "date" => $date,
            "is_available" => false,
            "status" => "blocked",
            "reason" => $availRecord['notes'] ?: "Blocked by venue manager for maintenance/private event."
        ]);
        exit;
    }

    // 3. Otherwise, venue/vendor is available
    sendResponse(true, "Venue/Vendor is available on this date!", [
        "vendor_id" => $vendorId,
        "date" => $date,
        "is_available" => true,
        "status" => "available",
        "reason" => "Ready to book for your wedding event on $date."
    ]);

} catch (Exception $e) {
    sendResponse(false, "Error checking availability: " . $e->getMessage(), null, 500);
}
?>
