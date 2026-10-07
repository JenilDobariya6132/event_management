<?php
// backend/api/custom_packages/delete_custom_package.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = verifyToken();

if ($_SERVER['REQUEST_METHOD'] !== 'DELETE' && $_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, "Method not allowed.", null, 405);
}

$packageId = 0;
if ($_SERVER['REQUEST_METHOD'] === 'DELETE') {
    $packageId = isset($_GET['id']) ? (int)$_GET['id'] : 0;
} else {
    $input     = json_decode(file_get_contents("php://input"), true) ?? [];
    $packageId = isset($input['package_id']) ? (int)$input['package_id'] : 0;
}

if ($packageId <= 0) {
    sendResponse(false, "Package ID is required.", null, 400);
}

$ownerStmt = $db->prepare("SELECT user_id, status FROM custom_packages WHERE id = ? LIMIT 1");
$ownerStmt->execute([$packageId]);
$pkg = $ownerStmt->fetch();

if (!$pkg) {
    sendResponse(false, "Package not found.", null, 404);
}

if ($currentUser['role'] === 'customer' && (int)$pkg['user_id'] !== (int)$currentUser['user_id']) {
    sendResponse(false, "Unauthorized.", null, 403);
}

// Don't allow deleting Confirmed / Completed packages
if (in_array($pkg['status'], ['Confirmed', 'Completed'])) {
    sendResponse(false, "Cannot delete a confirmed or completed package. Please cancel it first.", null, 400);
}

$stmt = $db->prepare("DELETE FROM custom_packages WHERE id = ?");
$stmt->execute([$packageId]);

sendResponse(true, "Package deleted successfully.");
?>
