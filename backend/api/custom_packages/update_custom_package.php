<?php
// backend/api/custom_packages/update_custom_package.php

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

$input     = getJsonInput();
$packageId = isset($input['package_id']) ? (int)$input['package_id'] : 0;

if ($packageId <= 0) {
    sendResponse(false, "Package ID is required.", null, 400);
}

// Ownership check
$ownerStmt = $db->prepare("SELECT * FROM custom_packages WHERE id = ? LIMIT 1");
$ownerStmt->execute([$packageId]);
$existing = $ownerStmt->fetch();

if (!$existing) {
    sendResponse(false, "Package not found.", null, 404);
}

if ($currentUser['role'] === 'customer' && (int)$existing['user_id'] !== (int)$currentUser['user_id']) {
    sendResponse(false, "Unauthorized to update this package.", null, 403);
}

// Only allow edits on Draft / Submitted
if (!in_array($existing['status'], ['Draft', 'Submitted'])) {
    sendResponse(false, "Package cannot be edited in its current status ({$existing['status']}).", null, 400);
}

// Build update fields dynamically
$allowed = [
    'package_name', 'bride_name', 'groom_name', 'wedding_date', 'wedding_location',
    'guest_count', 'wedding_type', 'wedding_style', 'budget', 'special_requirements', 'notes'
];

$setClauses = [];
$params     = [];

foreach ($allowed as $field) {
    if (isset($input[$field])) {
        $setClauses[] = "`$field` = ?";
        $params[]     = $input[$field];
    }
}

if (empty($setClauses)) {
    sendResponse(false, "No valid fields to update.", null, 400);
}

$params[] = $packageId;
$sql      = "UPDATE custom_packages SET " . implode(', ', $setClauses) . " WHERE id = ?";

$stmt = $db->prepare($sql);
$stmt->execute($params);

// Re-calculate totals if budget changed
$fetchStmt = $db->prepare("SELECT * FROM custom_packages WHERE id = ? LIMIT 1");
$fetchStmt->execute([$packageId]);
$updated = $fetchStmt->fetch();

sendResponse(true, "Package updated successfully.", $updated);
?>
