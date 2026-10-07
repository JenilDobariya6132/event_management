<?php
// backend/api/custom_packages/create_custom_package.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/validation.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = verifyToken();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, "Method not allowed.", null, 405);
}

if ($currentUser['role'] !== 'customer') {
    sendResponse(false, "Only customers can create custom packages.", null, 403);
}

$input = getJsonInput();

$packageName    = isset($input['package_name']) ? trim($input['package_name']) : '';
$brideName      = isset($input['bride_name']) ? trim($input['bride_name']) : '';
$groomName      = isset($input['groom_name']) ? trim($input['groom_name']) : '';
$weddingDate    = isset($input['wedding_date']) ? trim($input['wedding_date']) : '';
$weddingLoc     = isset($input['wedding_location']) ? trim($input['wedding_location']) : '';
$guestCount     = isset($input['guest_count']) ? (int)$input['guest_count'] : 100;
$weddingType    = isset($input['wedding_type']) ? trim($input['wedding_type']) : 'Full Wedding';
$weddingStyle   = isset($input['wedding_style']) ? trim($input['wedding_style']) : 'Royal Traditional';
$budget         = isset($input['budget']) ? (float)$input['budget'] : 500000.00;
$weddingId      = isset($input['wedding_id']) ? (int)$input['wedding_id'] : null;
$specialReq     = isset($input['special_requirements']) ? trim($input['special_requirements']) : null;

if (empty($packageName)) {
    $packageName = ($groomName ? $groomName . "'s " : '') . $weddingLoc . ' Wedding Package';
}

if (empty($weddingDate) || empty($weddingLoc)) {
    sendResponse(false, "Wedding date and location are required.", null, 400);
}

// Validate date
if (!strtotime($weddingDate)) {
    sendResponse(false, "Invalid wedding date format.", null, 400);
}

// Generate unique package_uid
$db->beginTransaction();
try {
    $uidStmt = $db->prepare("INSERT INTO custom_package_uid_seq (created_at) VALUES (NOW())");
    $uidStmt->execute();
    $seqId = $db->lastInsertId();
    $packageUid = 'CP-' . date('Y') . '-' . str_pad($seqId, 5, '0', STR_PAD_LEFT);

    $stmt = $db->prepare("
        INSERT INTO custom_packages 
        (package_uid, user_id, package_name, wedding_id, bride_name, groom_name,
         wedding_date, wedding_location, guest_count, wedding_type, wedding_style,
         budget, special_requirements, status)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Draft')
    ");
    $stmt->execute([
        $packageUid,
        $currentUser['user_id'],
        $packageName,
        $weddingId ?: null,
        $brideName,
        $groomName,
        $weddingDate,
        $weddingLoc,
        $guestCount,
        $weddingType,
        $weddingStyle,
        $budget,
        $specialReq
    ]);

    $packageId = (int)$db->lastInsertId();

    // Record status history
    $histStmt = $db->prepare("
        INSERT INTO custom_package_status_history (package_id, from_status, to_status, changed_by_user_id, changed_by_role, notes)
        VALUES (?, NULL, 'Draft', ?, 'customer', 'Package created')
    ");
    $histStmt->execute([$packageId, $currentUser['user_id']]);

    $db->commit();

    $fetchStmt = $db->prepare("SELECT * FROM custom_packages WHERE id = ? LIMIT 1");
    $fetchStmt->execute([$packageId]);
    $package = $fetchStmt->fetch();

    sendResponse(true, "Custom package created successfully.", $package, 201);

} catch (Exception $e) {
    $db->rollBack();
    sendResponse(false, "Failed to create package: " . $e->getMessage(), null, 500);
}
?>
