<?php
// backend/api/vendor/vendor_reports.php
// Comprehensive vendor business reports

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

// Daily bookings (last 30 days)
$dailyStmt = $db->prepare(
    "SELECT DATE(created_at) AS day, COUNT(*) AS bookings,
            SUM(CASE WHEN status IN ('Confirmed','Completed') THEN total_price ELSE 0 END) AS revenue
     FROM bookings WHERE vendor_id=? AND created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
     GROUP BY DATE(created_at) ORDER BY day ASC"
);
$dailyStmt->execute([$vendorId]);
$daily = $dailyStmt->fetchAll();

// Weekly bookings (last 12 weeks)
$weeklyStmt = $db->prepare(
    "SELECT YEARWEEK(created_at, 1) AS week_num,
            MIN(DATE(created_at)) AS week_start,
            COUNT(*) AS bookings,
            SUM(CASE WHEN status IN ('Confirmed','Completed') THEN total_price ELSE 0 END) AS revenue
     FROM bookings WHERE vendor_id=? AND created_at >= DATE_SUB(NOW(), INTERVAL 12 WEEK)
     GROUP BY YEARWEEK(created_at, 1) ORDER BY week_num ASC"
);
$weeklyStmt->execute([$vendorId]);
$weekly = $weeklyStmt->fetchAll();

// Monthly bookings (last 12 months)
$monthlyStmt = $db->prepare(
    "SELECT DATE_FORMAT(created_at,'%Y-%m') AS month,
            DATE_FORMAT(created_at,'%b %Y') AS label,
            COUNT(*) AS bookings,
            SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END) AS completed,
            SUM(CASE WHEN status IN ('Cancelled','Rejected') THEN 1 ELSE 0 END) AS cancelled,
            SUM(CASE WHEN status IN ('Confirmed','Completed') THEN total_price ELSE 0 END) AS revenue
     FROM bookings WHERE vendor_id=? AND created_at >= DATE_SUB(NOW(), INTERVAL 12 MONTH)
     GROUP BY DATE_FORMAT(created_at,'%Y-%m') ORDER BY month ASC"
);
$monthlyStmt->execute([$vendorId]);
$monthly = $monthlyStmt->fetchAll();

// Yearly bookings (last 5 years)
$yearlyStmt = $db->prepare(
    "SELECT YEAR(created_at) AS year, COUNT(*) AS bookings,
            SUM(CASE WHEN status IN ('Confirmed','Completed') THEN total_price ELSE 0 END) AS revenue
     FROM bookings WHERE vendor_id=?
     GROUP BY YEAR(created_at) ORDER BY year DESC LIMIT 5"
);
$yearlyStmt->execute([$vendorId]);
$yearly = $yearlyStmt->fetchAll();

// Quotation conversion rate
$convStmt = $db->prepare(
    "SELECT COUNT(*) AS total_sent,
            SUM(CASE WHEN status='Accepted' THEN 1 ELSE 0 END) AS accepted,
            SUM(CASE WHEN status='Rejected' THEN 1 ELSE 0 END) AS rejected
     FROM quotations WHERE vendor_id=? AND status != 'Draft'"
);
$convStmt->execute([$vendorId]);
$conversion = $convStmt->fetch();

// Customer stats
$custStmt = $db->prepare(
    "SELECT COUNT(DISTINCT customer_id) AS unique_customers,
            SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END) AS repeat_check
     FROM bookings WHERE vendor_id=?"
);
$custStmt->execute([$vendorId]);
$customerStats = $custStmt->fetch();

sendResponse(true, "Reports generated.", [
    'daily'        => $daily,
    'weekly'       => $weekly,
    'monthly'      => $monthly,
    'yearly'       => $yearly,
    'conversion'   => $conversion,
    'customer_stats' => $customerStats,
]);
?>
