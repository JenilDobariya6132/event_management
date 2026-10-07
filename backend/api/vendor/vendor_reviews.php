<?php
// backend/api/vendor/vendor_reviews.php
// Vendor views reviews and replies to them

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
    // Rating distribution + all reviews
    $ratingStmt = $db->prepare(
        "SELECT AVG(rating) AS avg_rating, COUNT(*) AS total_reviews,
                SUM(CASE WHEN rating=5 THEN 1 ELSE 0 END) AS five,
                SUM(CASE WHEN rating=4 THEN 1 ELSE 0 END) AS four,
                SUM(CASE WHEN rating=3 THEN 1 ELSE 0 END) AS three,
                SUM(CASE WHEN rating=2 THEN 1 ELSE 0 END) AS two,
                SUM(CASE WHEN rating=1 THEN 1 ELSE 0 END) AS one
         FROM reviews WHERE vendor_id = ?"
    );
    $ratingStmt->execute([$vendorId]);
    $distribution = $ratingStmt->fetch();

    $reviewStmt = $db->prepare(
        "SELECT r.*, u.full_name AS customer_name, u.profile_image AS customer_image,
                b.booking_number, b.wedding_date
         FROM reviews r
         JOIN users u ON u.id = r.customer_id
         JOIN bookings b ON b.id = r.booking_id
         WHERE r.vendor_id = ?
         ORDER BY r.created_at DESC"
    );
    $reviewStmt->execute([$vendorId]);
    $reviews = $reviewStmt->fetchAll();

    sendResponse(true, "Reviews fetched.", ['distribution' => $distribution, 'reviews' => $reviews]);
}
elseif ($method === 'POST') {
    // Reply to review
    $reviewId = (int)($input['review_id'] ?? 0);
    $reply    = trim($input['reply'] ?? '');
    if ($reviewId <= 0 || empty($reply)) {
        sendResponse(false, "Review ID and reply text are required.", null, 400);
    }
    // Verify ownership
    $own = $db->prepare("SELECT id FROM reviews WHERE id = ? AND vendor_id = ?");
    $own->execute([$reviewId, $vendorId]);
    if (!$own->fetch()) sendResponse(false, "Review not found.", null, 404);

    $db->prepare("UPDATE reviews SET vendor_reply = ?, vendor_replied_at = NOW() WHERE id = ?")->execute([$reply, $reviewId]);
    sendResponse(true, "Reply posted successfully.");
}
else {
    sendResponse(false, "Method not allowed.", null, 405);
}
?>
