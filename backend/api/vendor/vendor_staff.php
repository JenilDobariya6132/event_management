<?php
// backend/api/vendor/vendor_staff.php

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
$action = $_GET['action'] ?? '';
$input  = json_decode(file_get_contents("php://input"), true) ?? [];

if ($method === 'GET') {
    $stmt = $db->prepare("SELECT * FROM vendor_staff WHERE vendor_id = ? ORDER BY created_at DESC");
    $stmt->execute([$vendorId]);
    $staff = $stmt->fetchAll();
    foreach ($staff as &$s) {
        $s['permissions'] = $s['permissions_json'] ? json_decode($s['permissions_json'], true) : [];
    }
    sendResponse(true, "Staff list fetched.", $staff);
}
elseif ($method === 'POST' && $action === 'add') {
    $name = trim($input['staff_name'] ?? '');
    $role = trim($input['role'] ?? '');
    if (empty($name) || empty($role)) sendResponse(false, "Name and role are required.", null, 400);
    $db->prepare(
        "INSERT INTO vendor_staff (vendor_id, staff_name, role, phone, email, permissions_json, is_active)
         VALUES (?,?,?,?,?,?,1)"
    )->execute([
        $vendorId, $name, $role,
        $input['phone'] ?? null,
        $input['email'] ?? null,
        isset($input['permissions']) ? json_encode($input['permissions']) : null,
    ]);
    sendResponse(true, "Staff member added.", ['staff_id' => (int)$db->lastInsertId()]);
}
elseif ($method === 'POST' && $action === 'update') {
    $staffId = (int)($input['staff_id'] ?? 0);
    $own = $db->prepare("SELECT id FROM vendor_staff WHERE id = ? AND vendor_id = ?");
    $own->execute([$staffId, $vendorId]);
    if (!$own->fetch()) sendResponse(false, "Staff not found.", null, 404);

    $set = []; $vals = [];
    foreach (['staff_name','role','phone','email','is_active'] as $f) {
        if (isset($input[$f])) { $set[] = "`$f`=?"; $vals[] = $input[$f]; }
    }
    if (isset($input['permissions'])) { $set[] = "permissions_json=?"; $vals[] = json_encode($input['permissions']); }
    if (!empty($set)) { $vals[] = $staffId; $db->prepare("UPDATE vendor_staff SET ".implode(',',$set)." WHERE id=?")->execute($vals); }
    sendResponse(true, "Staff updated.");
}
elseif ($method === 'POST' && $action === 'delete') {
    $staffId = (int)($input['staff_id'] ?? 0);
    $db->prepare("DELETE FROM vendor_staff WHERE id = ? AND vendor_id = ?")->execute([$staffId, $vendorId]);
    sendResponse(true, "Staff member removed.");
}
else {
    sendResponse(false, "Invalid action.", null, 400);
}
?>
