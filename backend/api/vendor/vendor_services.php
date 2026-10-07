<?php
// backend/api/vendor/vendor_services.php
// CRUD for vendor service listings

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

// ── GET: list all services ───────────────────────────────────────────
if ($method === 'GET' && empty($action)) {
    $stmt = $db->prepare(
        "SELECT vsl.*, c.name AS category_name
         FROM vendor_service_listings vsl
         LEFT JOIN categories c ON c.id = vsl.category_id
         WHERE vsl.vendor_id = ?
         ORDER BY vsl.created_at DESC"
    );
    $stmt->execute([$vendorId]);
    $services = $stmt->fetchAll();
    foreach ($services as &$s) {
        $s['features']           = $s['features_json'] ? json_decode($s['features_json'], true) : [];
        $s['inclusions']         = $s['inclusions_json'] ? json_decode($s['inclusions_json'], true) : [];
        $s['exclusions']         = $s['exclusions_json'] ? json_decode($s['exclusions_json'], true) : [];
        $s['additional_charges'] = $s['additional_charges_json'] ? json_decode($s['additional_charges_json'], true) : [];
        $s['images']             = $s['images_json'] ? json_decode($s['images_json'], true) : [];
    }
    sendResponse(true, "Services fetched.", $services);
}

// ── POST: add service ────────────────────────────────────────────────
if ($method === 'POST' && $action === 'add') {
    $name       = trim($input['service_name'] ?? '');
    $categoryId = (int)($input['category_id'] ?? 0);
    $price      = (float)($input['starting_price'] ?? 0);
    if (empty($name) || $categoryId <= 0 || $price <= 0) {
        sendResponse(false, "Service name, category, and starting price are required.", null, 400);
    }
    $stmt = $db->prepare(
        "INSERT INTO vendor_service_listings
         (vendor_id, service_name, category_id, description, starting_price,
          duration, capacity, features_json, inclusions_json, exclusions_json,
          additional_charges_json, images_json, is_active)
         VALUES (?,?,?,?,?,?,?,?,?,?,?,?,1)"
    );
    $stmt->execute([
        $vendorId, $name, $categoryId,
        $input['description'] ?? null,
        $price,
        $input['duration'] ?? null,
        $input['capacity'] ? (int)$input['capacity'] : null,
        isset($input['features']) ? json_encode($input['features']) : null,
        isset($input['inclusions']) ? json_encode($input['inclusions']) : null,
        isset($input['exclusions']) ? json_encode($input['exclusions']) : null,
        isset($input['additional_charges']) ? json_encode($input['additional_charges']) : null,
        isset($input['images']) ? json_encode($input['images']) : null,
    ]);
    sendResponse(true, "Service added successfully.", ['service_id' => (int)$db->lastInsertId()]);
}

// ── POST: update service ─────────────────────────────────────────────
if ($method === 'POST' && $action === 'update') {
    $serviceId = (int)($input['service_id'] ?? 0);
    if ($serviceId <= 0) sendResponse(false, "Service ID required.", null, 400);

    // Ownership check
    $own = $db->prepare("SELECT id FROM vendor_service_listings WHERE id = ? AND vendor_id = ?");
    $own->execute([$serviceId, $vendorId]);
    if (!$own->fetch()) sendResponse(false, "Service not found or unauthorized.", null, 403);

    $fields = ['service_name','category_id','description','starting_price','duration','capacity','is_active'];
    $jsonFields = ['features_json'=>'features','inclusions_json'=>'inclusions','exclusions_json'=>'exclusions',
                   'additional_charges_json'=>'additional_charges','images_json'=>'images'];

    $set = []; $vals = [];
    foreach ($fields as $f) {
        if (isset($input[$f])) { $set[] = "`$f` = ?"; $vals[] = $input[$f]; }
    }
    foreach ($jsonFields as $col => $key) {
        if (isset($input[$key])) { $set[] = "`$col` = ?"; $vals[] = json_encode($input[$key]); }
    }

    if (!empty($set)) {
        $vals[] = $serviceId;
        $db->prepare("UPDATE vendor_service_listings SET " . implode(',', $set) . " WHERE id = ?")->execute($vals);
    }
    sendResponse(true, "Service updated successfully.");
}

// ── POST: delete service ─────────────────────────────────────────────
if ($method === 'POST' && $action === 'delete') {
    $serviceId = (int)($input['service_id'] ?? 0);
    $own = $db->prepare("SELECT id FROM vendor_service_listings WHERE id = ? AND vendor_id = ?");
    $own->execute([$serviceId, $vendorId]);
    if (!$own->fetch()) sendResponse(false, "Service not found or unauthorized.", null, 403);
    $db->prepare("DELETE FROM vendor_service_listings WHERE id = ?")->execute([$serviceId]);
    sendResponse(true, "Service deleted.");
}

// ── POST: toggle service active ──────────────────────────────────────
if ($method === 'POST' && $action === 'toggle') {
    $serviceId = (int)($input['service_id'] ?? 0);
    $db->prepare(
        "UPDATE vendor_service_listings SET is_active = !is_active WHERE id = ? AND vendor_id = ?"
    )->execute([$serviceId, $vendorId]);
    sendResponse(true, "Service status toggled.");
}

sendResponse(false, "Invalid action.", null, 400);
?>
