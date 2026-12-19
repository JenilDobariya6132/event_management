<?php
// backend/api/auth/delete_account.php
// Permanently deletes the currently authenticated user and all associated data.
// Required by the Google Play account deletion policy.

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/validation.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = verifyToken();

$userId = $currentUser['user_id'];

try {
    $db->beginTransaction();

    // Delete the user row. All related records (vendors, weddings, bookings,
    // favorites, notifications, reviews, etc.) are removed automatically
    // through ON DELETE CASCADE foreign keys.
    $stmt = $db->prepare("DELETE FROM users WHERE id = ?");
    $stmt->execute([$userId]);

    if ($stmt->rowCount() === 0) {
        $db->rollBack();
        sendResponse(false, "Account not found or already deleted.", null, 404);
    }

    $db->commit();
    sendResponse(true, "Your account and all associated data have been permanently deleted.");
} catch (Exception $e) {
    if ($db->inTransaction()) {
        $db->rollBack();
    }
    sendResponse(false, "Failed to delete account. Please try again later.", null, 500);
}
?>
