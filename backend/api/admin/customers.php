<?php
// backend/api/admin/customers.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

requireRole('admin');

$db = (new Database())->getConnection();

$stmt = $db->query(
    "SELECT u.id, u.full_name, u.email, u.phone, u.status, u.created_at,
            w.bride_name, w.groom_name, w.wedding_date, w.location
     FROM users u
     LEFT JOIN weddings w ON u.id = w.customer_id
     WHERE u.role = 'customer'
     ORDER BY u.id DESC"
);

sendResponse(true, "Customers loaded.", $stmt->fetchAll());
?>
