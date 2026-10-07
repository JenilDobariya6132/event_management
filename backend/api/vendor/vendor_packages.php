<?php
// backend/api/vendor/vendor_packages.php
// CRUD for vendor package listings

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

// ── GET: list packages ───────────────────────────────────────────────
if ($method === 'GET' && empty($action)) {
    $stmt = $db->prepare(
        "SELECT * FROM vendor_package_listings WHERE vendor_id = ? ORDER BY created_at DESC"
    );
    $stmt->execute([$vendorId]);
    $packages = $stmt->fetchAll();
    foreach ($packages as &$p) {
        $p['included_services']  = $p['included_services_json'] ? json_decode($p['included_services_json'], true) : [];
        $p['additional_services'] = $p['additional_services_json'] ? json_decode($p['additional_services_json'], true) : [];
        $p['terms']              = $p['terms_json'] ? json_decode($p['terms_json'], true) : [];
        $p['images']             = $p['images_json'] ? json_decode($p['images_json'], true) : [];
    }
    sendResponse(true, "Packages fetched.", $packages);
}

// ── POST: add package ────────────────────────────────────────────────
if ($method === 'POST' && $action === 'add') {
    $name  = trim($input['package_name'] ?? '');
    $price = (float)($input['package_price'] ?? 0);
    if (empty($name) || $price <= 0) {
        sendResponse(false, "Package name and price are required.", null, 400);
    }
    $stmt = $db->prepare(
        "INSERT INTO vendor_package_listings
         (vendor_id, package_name, description, included_services_json, package_price,
          duration, capacity, additional_services_json, discount_percentage,
          terms_json, images_json, is_available, is_active)
         VALUES (?,?,?,?,?,?,?,?,?,?,?,1,1)"
    );
    $stmt->execute([
        $vendorId, $name,
        $input['description'] ?? null,
        isset($input['included_services']) ? json_encode($input['included_services']) : null,
        $price,
        $input['duration'] ?? null,
        $input['capacity'] ? (int)$input['capacity'] : null,
        isset($input['additional_services']) ? json_encode($input['additional_services']) : null,
        (float)($input['discount_percentage'] ?? 0),
        isset($input['terms']) ? json_encode($input['terms']) : null,
        isset($input['images']) ? json_encode($input['images']) : null,
    ]);
    sendResponse(true, "Package created.", ['package_id' => (int)$db->lastInsertId()]);
}

// ── POST: update package ─────────────────────────────────────────────
if ($method === 'POST' && $action === 'update') {
    $pkgId = (int)($input['package_id'] ?? 0);
    $own = $db->prepare("SELECT id FROM vendor_package_listings WHERE id = ? AND vendor_id = ?");
    $own->execute([$pkgId, $vendorId]);
    if (!$own->fetch()) sendResponse(false, "Package not found or unauthorized.", null, 403);

    $simple = ['package_name','description','package_price','duration','capacity','discount_percentage','is_available','is_active'];
    $jsonF  = ['included_services_json'=>'included_services','additional_services_json'=>'additional_services','terms_json'=>'terms','images_json'=>'images'];
    $set = []; $vals = [];
    foreach ($simple as $f) { if (isset($input[$f])) { $set[] = "`$f`=?"; $vals[] = $input[$f]; } }
    foreach ($jsonF as $col => $key) { if (isset($input[$key])) { $set[] = "`$col`=?"; $vals[] = json_encode($input[$key]); } }
    if (!empty($set)) { $vals[] = $pkgId; $db->prepare("UPDATE vendor_package_listings SET " . implode(',', $set) . " WHERE id=?")->execute($vals); }
    sendResponse(true, "Package updated.");
}

// ── POST: delete ─────────────────────────────────────────────────────
if ($method === 'POST' && $action === 'delete') {
    $pkgId = (int)($input['package_id'] ?? 0);
    $db->prepare("DELETE FROM vendor_package_listings WHERE id = ? AND vendor_id = ?")->execute([$pkgId, $vendorId]);
    sendResponse(true, "Package deleted.");
}

sendResponse(false, "Invalid action.", null, 400);
?>
