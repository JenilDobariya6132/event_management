<?php
// backend/api/vendor/vendor_earnings.php
// Vendor earnings, payments, revenue reports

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

$period = $_GET['period'] ?? 'all'; // all, month, year, week

// Build date filter
$dateFilter = '';
switch ($period) {
    case 'week':  $dateFilter = "AND b.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)"; break;
    case 'month': $dateFilter = "AND b.created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)"; break;
    case 'year':  $dateFilter = "AND b.created_at >= DATE_SUB(NOW(), INTERVAL 1 YEAR)"; break;
}

// Overall stats
$statsStmt = $db->prepare(
    "SELECT
       COUNT(*) AS total_bookings,
       SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END) AS completed_events,
       SUM(CASE WHEN status IN ('Confirmed','Completed') THEN total_price ELSE 0 END) AS total_revenue,
       SUM(CASE WHEN status IN ('Confirmed','Completed') AND payment_status='paid' THEN total_price ELSE 0 END) AS received_amount,
       SUM(CASE WHEN payment_status='pending' AND status NOT IN ('Cancelled','Rejected') THEN total_price ELSE 0 END) AS pending_amount,
       SUM(CASE WHEN status='Cancelled' THEN 1 ELSE 0 END) AS cancelled_bookings,
       AVG(total_price) AS avg_booking_value
     FROM bookings b WHERE vendor_id = ? $dateFilter"
);
$statsStmt->execute([$vendorId]);
$stats = $statsStmt->fetch();

// Monthly revenue (last 12 months)
$monthlyStmt = $db->prepare(
    "SELECT DATE_FORMAT(b.created_at, '%Y-%m') AS month,
            DATE_FORMAT(b.created_at, '%b %Y') AS month_label,
            COUNT(*) AS bookings,
            SUM(CASE WHEN status IN ('Confirmed','Completed') THEN total_price ELSE 0 END) AS revenue
     FROM bookings b
     WHERE vendor_id = ? AND b.created_at >= DATE_SUB(NOW(), INTERVAL 12 MONTH)
     GROUP BY DATE_FORMAT(b.created_at, '%Y-%m')
     ORDER BY month ASC"
);
$monthlyStmt->execute([$vendorId]);
$monthly = $monthlyStmt->fetchAll();

// Booking-wise earnings
$bookingStmt = $db->prepare(
    "SELECT b.id, b.booking_number, b.wedding_date, b.total_price, b.advance_paid,
            b.status, b.payment_status, u.full_name AS customer_name,
            b.created_at
     FROM bookings b
     JOIN users u ON u.id = b.customer_id
     WHERE b.vendor_id = ? $dateFilter
     ORDER BY b.created_at DESC
     LIMIT 50"
);
$bookingStmt->execute([$vendorId]);
$bookings = $bookingStmt->fetchAll();

// Transaction history
$txnStmt = $db->prepare(
    "SELECT p.*, b.booking_number, u.full_name AS customer_name
     FROM payments p
     JOIN bookings b ON b.id = p.booking_id
     JOIN users u ON u.id = b.customer_id
     WHERE b.vendor_id = ?
     ORDER BY p.payment_date DESC
     LIMIT 50"
);
$txnStmt->execute([$vendorId]);
$transactions = $txnStmt->fetchAll();

// Rating summary
$ratingStmt = $db->prepare(
    "SELECT AVG(rating) AS avg_rating, COUNT(*) AS total_reviews,
            SUM(CASE WHEN rating=5 THEN 1 ELSE 0 END) AS five_star,
            SUM(CASE WHEN rating=4 THEN 1 ELSE 0 END) AS four_star,
            SUM(CASE WHEN rating=3 THEN 1 ELSE 0 END) AS three_star,
            SUM(CASE WHEN rating=2 THEN 1 ELSE 0 END) AS two_star,
            SUM(CASE WHEN rating=1 THEN 1 ELSE 0 END) AS one_star
     FROM reviews WHERE vendor_id = ?"
);
$ratingStmt->execute([$vendorId]);
$ratings = $ratingStmt->fetch();

sendResponse(true, "Earnings data fetched.", [
    'stats'        => $stats,
    'monthly'      => $monthly,
    'bookings'     => $bookings,
    'transactions' => $transactions,
    'ratings'      => $ratings,
    'period'       => $period,
]);
?>
