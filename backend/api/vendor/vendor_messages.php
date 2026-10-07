<?php
// backend/api/vendor/vendor_messages.php
// Chat between vendor and customer

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = requireRole(['vendor', 'customer']);
$userId = (int)$currentUser['user_id'];

// Resolve vendor id (for vendor role)
$vendorId = null;
if ($currentUser['role'] === 'vendor') {
    $stmtV = $db->prepare("SELECT id FROM vendors WHERE user_id = ? LIMIT 1");
    $stmtV->execute([$userId]);
    $vRow = $stmtV->fetch();
    if ($vRow) $vendorId = (int)$vRow['id'];
}

$method = $_SERVER['REQUEST_METHOD'];
$input  = json_decode(file_get_contents("php://input"), true) ?? [];

// ── GET: conversation list ───────────────────────────────────────────
if ($method === 'GET' && empty($_GET['customer_id'])) {
    if ($vendorId) {
        $stmt = $db->prepare(
            "SELECT DISTINCT
                CASE WHEN m.sender_id = ? THEN m.receiver_id ELSE m.sender_id END AS partner_id,
                u.full_name AS partner_name, u.profile_image AS partner_image,
                (SELECT message FROM vendor_messages WHERE (sender_id=partner_id OR receiver_id=partner_id) AND vendor_id=? ORDER BY created_at DESC LIMIT 1) AS last_message,
                (SELECT created_at FROM vendor_messages WHERE (sender_id=partner_id OR receiver_id=partner_id) AND vendor_id=? ORDER BY created_at DESC LIMIT 1) AS last_time,
                (SELECT COUNT(*) FROM vendor_messages WHERE receiver_id=? AND sender_id=partner_id AND is_read=0 AND vendor_id=?) AS unread_count
             FROM vendor_messages m
             JOIN users u ON u.id = (CASE WHEN m.sender_id=? THEN m.receiver_id ELSE m.sender_id END)
             WHERE m.vendor_id = ?
             GROUP BY partner_id
             ORDER BY last_time DESC"
        );
        $stmt->execute([$userId, $vendorId, $vendorId, $userId, $vendorId, $userId, $vendorId]);
    } else {
        // Customer: get all vendor conversations
        $stmt = $db->prepare(
            "SELECT DISTINCT m.vendor_id,
                v.business_name, v.logo_url AS vendor_image,
                (SELECT message FROM vendor_messages WHERE vendor_id=m.vendor_id AND (sender_id=? OR receiver_id=?) ORDER BY created_at DESC LIMIT 1) AS last_message,
                (SELECT created_at FROM vendor_messages WHERE vendor_id=m.vendor_id AND (sender_id=? OR receiver_id=?) ORDER BY created_at DESC LIMIT 1) AS last_time,
                (SELECT COUNT(*) FROM vendor_messages WHERE vendor_id=m.vendor_id AND receiver_id=? AND is_read=0) AS unread_count
             FROM vendor_messages m
             JOIN vendors v ON v.id = m.vendor_id
             WHERE m.sender_id = ? OR m.receiver_id = ?
             GROUP BY m.vendor_id
             ORDER BY last_time DESC"
        );
        $stmt->execute([$userId, $userId, $userId, $userId, $userId, $userId, $userId]);
    }
    sendResponse(true, "Conversations fetched.", $stmt->fetchAll());
}

// ── GET: messages with a specific user ──────────────────────────────
if ($method === 'GET' && !empty($_GET['customer_id'])) {
    $partnerId  = (int)$_GET['customer_id'];
    $vId        = (int)($_GET['vendor_id'] ?? $vendorId ?? 0);

    $stmt = $db->prepare(
        "SELECT m.*, u.full_name AS sender_name
         FROM vendor_messages m
         JOIN users u ON u.id = m.sender_id
         WHERE m.vendor_id = ? AND (
           (m.sender_id = ? AND m.receiver_id = ?) OR
           (m.sender_id = ? AND m.receiver_id = ?)
         )
         ORDER BY m.created_at ASC"
    );
    $stmt->execute([$vId, $userId, $partnerId, $partnerId, $userId]);
    $messages = $stmt->fetchAll();

    // Mark as read
    $db->prepare("UPDATE vendor_messages SET is_read=1 WHERE vendor_id=? AND sender_id=? AND receiver_id=? AND is_read=0")
       ->execute([$vId, $partnerId, $userId]);

    sendResponse(true, "Messages fetched.", $messages);
}

// ── POST: send message ───────────────────────────────────────────────
if ($method === 'POST') {
    $receiverId  = (int)($input['receiver_id'] ?? 0);
    $vId         = (int)($input['vendor_id'] ?? $vendorId ?? 0);
    $message     = trim($input['message'] ?? '');
    if ($receiverId <= 0 || $vId <= 0 || empty($message)) {
        sendResponse(false, "receiver_id, vendor_id, and message are required.", null, 400);
    }
    $stmt = $db->prepare(
        "INSERT INTO vendor_messages (sender_id, receiver_id, vendor_id, booking_id, quotation_id, message, attachment_url)
         VALUES (?,?,?,?,?,?,?)"
    );
    $stmt->execute([
        $userId, $receiverId, $vId,
        $input['booking_id'] ?? null,
        $input['quotation_id'] ?? null,
        $message,
        $input['attachment_url'] ?? null,
    ]);

    // Notify receiver
    $db->prepare("INSERT INTO notifications (user_id, title, message, type) VALUES (?, 'New Message', ?, 'message')")
       ->execute([$receiverId, substr($message, 0, 100)]);

    sendResponse(true, "Message sent.", ['message_id' => (int)$db->lastInsertId()]);
}
sendResponse(false, "Invalid request.", null, 400);
?>
