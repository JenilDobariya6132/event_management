<?php
// backend/admin/auth_guard.php
// Session guard for every admin page. Include this at the very top of a page,
// before any output is produced.

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Returns the signed-in admin, or null when nobody is signed in.
function currentAdmin() {
    return isset($_SESSION['admin']) ? $_SESSION['admin'] : null;
}

// Expose the signed-in admin to the including page.
$admin = currentAdmin();

if ($admin === null) {
    header("Location: login.php");
    exit();
}
?>
