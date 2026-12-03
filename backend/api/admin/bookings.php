<?php
// backend/api/admin/bookings.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

requireRole('admin');

$db = (new Database())->getConnection();

$stmt = $db->query(
    "SELECT b.id, b.booking_number, b.wedding_date, b.total_price, b.status, b.payment_status, b.created_at,
            u.full_name AS customer_name, u.phone AS customer_phone,
            v.business_name, c.name AS category_name
     FROM bookings b
     JOIN users u ON b.customer_id = u.id
     JOIN vendors v ON b.vendor_id = v.id
     JOIN categories c ON v.category_id = c.id
     ORDER BY b.id DESC"
);

sendResponse(true, "Bookings loaded.", $stmt->fetchAll());
?>
