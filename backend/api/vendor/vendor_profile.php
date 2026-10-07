<?php
// backend/api/vendor/vendor_profile.php
// GET: fetch vendor full profile | POST: update vendor profile

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = requireRole('vendor');
$userId = (int)$currentUser['user_id'];

// Resolve vendor record
$stmtV = $db->prepare("SELECT id FROM vendors WHERE user_id = ? LIMIT 1");
$stmtV->execute([$userId]);
$vendorRow = $stmtV->fetch();
if (!$vendorRow) {
    sendResponse(false, "Vendor business record not found.", null, 404);
}
$vendorId = (int)$vendorRow['id'];

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    // ── Full profile ───────────────────────────────────────────────────
    $stmt = $db->prepare(
        "SELECT v.*, u.full_name, u.email, u.phone, u.profile_image,
                c.name AS category_name
         FROM vendors v
         JOIN users u ON u.id = v.user_id
         LEFT JOIN categories c ON c.id = v.category_id
         WHERE v.id = ?"
    );
    $stmt->execute([$vendorId]);
    $vendor = $stmt->fetch();

    // Portfolio images
    $imgStmt = $db->prepare("SELECT id, image_url, caption, created_at FROM vendor_images WHERE vendor_id = ? ORDER BY created_at DESC");
    $imgStmt->execute([$vendorId]);
    $vendor['portfolio'] = $imgStmt->fetchAll();

    // Documents
    $docStmt = $db->prepare("SELECT id, document_type, document_path, verified, uploaded_at FROM vendor_documents WHERE vendor_id = ?");
    $docStmt->execute([$vendorId]);
    $vendor['documents'] = $docStmt->fetchAll();

    // Dashboard stats
    $statsStmt = $db->prepare(
        "SELECT
           COUNT(*) AS total_bookings,
           SUM(CASE WHEN status='Pending' THEN 1 ELSE 0 END) AS pending_bookings,
           SUM(CASE WHEN status='Confirmed' THEN 1 ELSE 0 END) AS confirmed_bookings,
           SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END) AS completed_bookings,
           SUM(CASE WHEN status='Cancelled' OR status='Rejected' THEN 1 ELSE 0 END) AS cancelled_bookings,
           SUM(CASE WHEN (status='Confirmed' OR status='Completed') AND payment_status='paid' THEN total_price ELSE 0 END) AS total_earnings,
           SUM(CASE WHEN payment_status='pending' AND status NOT IN ('Rejected','Cancelled') THEN total_price ELSE 0 END) AS pending_payments
         FROM bookings WHERE vendor_id = ?"
    );
    $statsStmt->execute([$vendorId]);
    $vendor['stats'] = $statsStmt->fetch();

    sendResponse(true, "Vendor profile fetched.", $vendor);
}
elseif ($method === 'POST') {
    // ── Update profile ─────────────────────────────────────────────────
    $input = json_decode(file_get_contents("php://input"), true) ?? [];

    $allowed = [
        'business_name', 'owner_name', 'address', 'city', 'description',
        'starting_price', 'experience_years', 'logo_url', 'working_hours',
        'website', 'facebook', 'instagram', 'youtube'
    ];

    $setClauses = [];
    $values     = [];
    foreach ($allowed as $field) {
        if (isset($input[$field])) {
            $setClauses[] = "`$field` = ?";
            $values[] = $input[$field];
        }
    }

    // Update user phone/name
    if (!empty($input['full_name']) || !empty($input['phone'])) {
        $uFields = [];
        $uValues = [];
        if (!empty($input['full_name'])) { $uFields[] = "full_name = ?"; $uValues[] = $input['full_name']; }
        if (!empty($input['phone']))     { $uFields[] = "phone = ?";     $uValues[] = $input['phone']; }
        $uValues[] = $userId;
        $db->prepare("UPDATE users SET " . implode(', ', $uFields) . " WHERE id = ?")->execute($uValues);
    }

    if (!empty($setClauses)) {
        $values[] = $vendorId;
        $db->prepare("UPDATE vendors SET " . implode(', ', $setClauses) . " WHERE id = ?")->execute($values);
    }

    // Portfolio image add
    if (!empty($input['add_portfolio_image'])) {
        $db->prepare("INSERT INTO vendor_images (vendor_id, image_url, caption) VALUES (?, ?, ?)")
           ->execute([$vendorId, $input['add_portfolio_image'], $input['caption'] ?? 'Portfolio Image']);
    }

    // Portfolio image delete
    if (!empty($input['delete_image_id'])) {
        $db->prepare("DELETE FROM vendor_images WHERE id = ? AND vendor_id = ?")->execute([(int)$input['delete_image_id'], $vendorId]);
    }

    sendResponse(true, "Business profile updated successfully.");
}
else {
    sendResponse(false, "Method not allowed.", null, 405);
}
?>
