<?php
// backend/api/vendor/vendor_quotations.php
// Full quotation lifecycle: create, update, send, withdraw, details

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

// ── GET: list all quotations ─────────────────────────────────────────
if ($method === 'GET' && empty($action)) {
    $status = $_GET['status'] ?? '';
    $sql = "SELECT q.*, u.full_name AS customer_name, u.phone AS customer_phone
            FROM quotations q
            JOIN users u ON u.id = q.customer_id
            WHERE q.vendor_id = ?";
    $params = [$vendorId];
    if (!empty($status)) { $sql .= " AND q.status = ?"; $params[] = $status; }
    $sql .= " ORDER BY q.created_at DESC";
    $stmt = $db->prepare($sql);
    $stmt->execute($params);
    $quotations = $stmt->fetchAll();
    foreach ($quotations as &$q) {
        $iStmt = $db->prepare("SELECT * FROM quotation_items WHERE quotation_id = ? ORDER BY sort_order");
        $iStmt->execute([$q['id']]);
        $q['items'] = $iStmt->fetchAll();
    }
    sendResponse(true, "Quotations fetched.", $quotations);
}

// ── GET: single quotation ────────────────────────────────────────────
if ($method === 'GET' && $action === 'details') {
    $qId = (int)($_GET['quotation_id'] ?? 0);
    $stmt = $db->prepare(
        "SELECT q.*, u.full_name AS customer_name, u.phone AS customer_phone, u.email AS customer_email
         FROM quotations q JOIN users u ON u.id = q.customer_id
         WHERE q.id = ? AND q.vendor_id = ?"
    );
    $stmt->execute([$qId, $vendorId]);
    $q = $stmt->fetch();
    if (!$q) sendResponse(false, "Quotation not found.", null, 404);
    $iStmt = $db->prepare("SELECT * FROM quotation_items WHERE quotation_id = ? ORDER BY sort_order");
    $iStmt->execute([$qId]);
    $q['items'] = $iStmt->fetchAll();
    sendResponse(true, "Quotation details fetched.", $q);
}

// ── POST: create quotation ───────────────────────────────────────────
if ($method === 'POST' && $action === 'create') {
    $customerId = (int)($input['customer_id'] ?? 0);
    $items      = $input['items'] ?? [];
    if ($customerId <= 0 || empty($items)) {
        sendResponse(false, "Customer ID and at least one item required.", null, 400);
    }

    $subtotal   = 0;
    foreach ($items as $item) { $subtotal += (float)($item['unit_price'] ?? 0) * (int)($item['quantity'] ?? 1); }
    $addCharges = (float)($input['additional_charges'] ?? 0);
    $discount   = (float)($input['discount_amount'] ?? 0);
    $tax        = (float)($input['tax_amount'] ?? 0);
    $grandTotal = $subtotal + $addCharges - $discount + $tax;
    $validDays  = (int)($input['validity_days'] ?? 7);
    $validUntil = date('Y-m-d', strtotime("+$validDays days"));
    $qNumber    = 'QT-' . date('Y') . '-' . strtoupper(substr(uniqid(), -6));

    $db->beginTransaction();
    try {
        $stmt = $db->prepare(
            "INSERT INTO quotations (quotation_number, vendor_id, customer_id, booking_id, custom_package_id,
             package_service_id, quotation_type, subtotal, additional_charges, discount_amount, tax_amount,
             grand_total, payment_terms, validity_days, valid_until, notes, terms_conditions, status)
             VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,'Draft')"
        );
        $stmt->execute([
            $qNumber, $vendorId, $customerId,
            $input['booking_id'] ?? null,
            $input['custom_package_id'] ?? null,
            $input['package_service_id'] ?? null,
            $input['quotation_type'] ?? 'inquiry',
            $subtotal, $addCharges, $discount, $tax, $grandTotal,
            $input['payment_terms'] ?? null,
            $validDays, $validUntil,
            $input['notes'] ?? null,
            $input['terms_conditions'] ?? null,
        ]);
        $qId = (int)$db->lastInsertId();

        $iStmt = $db->prepare(
            "INSERT INTO quotation_items (quotation_id, item_name, description, quantity, unit_price, subtotal, sort_order)
             VALUES (?,?,?,?,?,?,?)"
        );
        foreach ($items as $i => $item) {
            $qty  = (int)($item['quantity'] ?? 1);
            $up   = (float)($item['unit_price'] ?? 0);
            $sub  = $qty * $up;
            $iStmt->execute([$qId, $item['item_name'], $item['description'] ?? null, $qty, $up, $sub, $i]);
        }

        // Update custom package service quotation_id if provided
        if (!empty($input['package_service_id'])) {
            $db->prepare("UPDATE custom_package_services SET quotation_id = ? WHERE id = ?")
               ->execute([$qId, (int)$input['package_service_id']]);
        }

        $db->commit();
        sendResponse(true, "Quotation created.", ['quotation_id' => $qId, 'quotation_number' => $qNumber]);
    } catch (Exception $e) {
        $db->rollBack();
        sendResponse(false, "Failed to create quotation: " . $e->getMessage(), null, 500);
    }
}

// ── POST: send quotation to customer ────────────────────────────────
if ($method === 'POST' && $action === 'send') {
    $qId = (int)($input['quotation_id'] ?? 0);
    $own = $db->prepare("SELECT id, customer_id, grand_total, quotation_number FROM quotations WHERE id = ? AND vendor_id = ?");
    $own->execute([$qId, $vendorId]);
    $q = $own->fetch();
    if (!$q) sendResponse(false, "Quotation not found.", null, 404);

    $db->prepare("UPDATE quotations SET status='Sent', sent_at=NOW() WHERE id=?")->execute([$qId]);

    // Notify customer
    $db->prepare(
        "INSERT INTO notifications (user_id, title, message, type) VALUES (?, 'New Quotation Received', ?, 'quotation')"
    )->execute([
        $q['customer_id'],
        "You have received a quotation #{$q['quotation_number']} worth ₹" . number_format($q['grand_total'], 0) . ". Review and respond."
    ]);

    // If linked to custom package service, update its status
    $db->prepare("UPDATE custom_package_services SET status='Quoted' WHERE quotation_id=?")->execute([$qId]);
    sendResponse(true, "Quotation sent to customer.");
}

// ── POST: update/edit quotation (only Draft status) ──────────────────
if ($method === 'POST' && $action === 'update') {
    $qId = (int)($input['quotation_id'] ?? 0);
    $own = $db->prepare("SELECT id, status FROM quotations WHERE id = ? AND vendor_id = ?");
    $own->execute([$qId, $vendorId]);
    $q = $own->fetch();
    if (!$q) sendResponse(false, "Quotation not found.", null, 404);
    if (!in_array($q['status'], ['Draft','Sent'])) {
        sendResponse(false, "Cannot edit a {$q['status']} quotation.", null, 400);
    }
    // Update fields
    $fields = ['notes','payment_terms','terms_conditions','validity_days'];
    $set = []; $vals = [];
    foreach ($fields as $f) { if (isset($input[$f])) { $set[] = "`$f`=?"; $vals[] = $input[$f]; } }
    if (!empty($set)) { $vals[] = $qId; $db->prepare("UPDATE quotations SET ".implode(',',$set)." WHERE id=?")->execute($vals); }

    // Replace items
    if (!empty($input['items'])) {
        $db->prepare("DELETE FROM quotation_items WHERE quotation_id=?")->execute([$qId]);
        $subtotal = 0;
        $iStmt = $db->prepare("INSERT INTO quotation_items (quotation_id, item_name, description, quantity, unit_price, subtotal, sort_order) VALUES (?,?,?,?,?,?,?)");
        foreach ($input['items'] as $i => $item) {
            $qty = (int)($item['quantity'] ?? 1); $up = (float)($item['unit_price'] ?? 0); $sub = $qty * $up;
            $subtotal += $sub;
            $iStmt->execute([$qId, $item['item_name'], $item['description'] ?? null, $qty, $up, $sub, $i]);
        }
        $addCharges = (float)($input['additional_charges'] ?? 0);
        $discount   = (float)($input['discount_amount'] ?? 0);
        $tax        = (float)($input['tax_amount'] ?? 0);
        $grandTotal = $subtotal + $addCharges - $discount + $tax;
        $db->prepare("UPDATE quotations SET subtotal=?,additional_charges=?,discount_amount=?,tax_amount=?,grand_total=? WHERE id=?")
           ->execute([$subtotal, $addCharges, $discount, $tax, $grandTotal, $qId]);
    }
    sendResponse(true, "Quotation updated.");
}

// ── POST: withdraw quotation ─────────────────────────────────────────
if ($method === 'POST' && $action === 'withdraw') {
    $qId = (int)($input['quotation_id'] ?? 0);
    $db->prepare("UPDATE quotations SET status='Withdrawn' WHERE id=? AND vendor_id=? AND status IN ('Draft','Sent')")
       ->execute([$qId, $vendorId]);
    sendResponse(true, "Quotation withdrawn.");
}

sendResponse(false, "Invalid action.", null, 400);
?>
