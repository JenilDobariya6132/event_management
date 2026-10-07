<?php
// backend/api/vendor/vendor_availability.php
// Manage vendor availability calendar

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
$input  = json_decode(file_get_contents("php://input"), true) ?? [];

if ($method === 'GET') {
    $month = $_GET['month'] ?? date('Y-m');
    $stmt  = $db->prepare(
        "SELECT va.*, b.booking_number, b.status AS booking_status,
                u.full_name AS customer_name
         FROM vendor_availability va
         LEFT JOIN bookings b ON b.vendor_id = va.vendor_id AND b.wedding_date = va.date AND b.status NOT IN ('Cancelled','Rejected')
         LEFT JOIN users u ON u.id = b.customer_id
         WHERE va.vendor_id = ? AND DATE_FORMAT(va.date,'%Y-%m') = ?
         ORDER BY va.date ASC"
    );
    $stmt->execute([$vendorId, $month]);
    $availability = $stmt->fetchAll();

    // Also get booked dates from bookings table (even if not in availability)
    $bookedStmt = $db->prepare(
        "SELECT b.wedding_date, b.booking_number, b.status, u.full_name AS customer_name
         FROM bookings b
         JOIN users u ON u.id = b.customer_id
         WHERE b.vendor_id = ? AND b.status NOT IN ('Cancelled','Rejected')
           AND DATE_FORMAT(b.wedding_date,'%Y-%m') = ?
         ORDER BY b.wedding_date ASC"
    );
    $bookedStmt->execute([$vendorId, $month]);
    $bookedDates = $bookedStmt->fetchAll();

    sendResponse(true, "Availability fetched.", [
        'availability'  => $availability,
        'booked_dates'  => $bookedDates,
    ]);
}
elseif ($method === 'POST') {
    $action = $input['action'] ?? 'set';

    if ($action === 'set') {
        // Single date toggle
        $date        = $input['date'] ?? '';
        $isAvailable = isset($input['is_available']) ? (int)$input['is_available'] : 1;
        $notes       = $input['notes'] ?? null;
        if (empty($date)) sendResponse(false, "Date is required.", null, 400);

        $db->prepare(
            "INSERT INTO vendor_availability (vendor_id, date, is_available, notes)
             VALUES (?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE is_available = VALUES(is_available), notes = VALUES(notes)"
        )->execute([$vendorId, $date, $isAvailable, $notes]);
        sendResponse(true, "Availability set for $date.");
    }
    elseif ($action === 'bulk') {
        // Block multiple dates
        $dates       = $input['dates'] ?? [];
        $isAvailable = isset($input['is_available']) ? (int)$input['is_available'] : 0;
        $notes       = $input['notes'] ?? 'Blocked';
        if (empty($dates)) sendResponse(false, "At least one date required.", null, 400);

        $stmt = $db->prepare(
            "INSERT INTO vendor_availability (vendor_id, date, is_available, notes)
             VALUES (?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE is_available = VALUES(is_available), notes = VALUES(notes)"
        );
        foreach ($dates as $date) {
            if (!empty($date)) $stmt->execute([$vendorId, $date, $isAvailable, $notes]);
        }
        sendResponse(true, count($dates) . " dates updated.");
    }
    else {
        sendResponse(false, "Invalid action.", null, 400);
    }
}
else {
    sendResponse(false, "Method not allowed.", null, 405);
}
?>
