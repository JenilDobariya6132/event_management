<?php
// backend/api/admin/dashboard.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

requireRole('admin');

$db = (new Database())->getConnection();

$totalCustomers = (int)$db->query("SELECT COUNT(*) FROM users WHERE role = 'customer'")->fetchColumn();
$totalVendors   = (int)$db->query("SELECT COUNT(*) FROM vendors")->fetchColumn();
$pendingVendors = (int)$db->query("SELECT COUNT(*) FROM vendors WHERE status = 'pending'")->fetchColumn();
$totalBookings  = (int)$db->query("SELECT COUNT(*) FROM bookings")->fetchColumn();
$totalRevenue   = (float)($db->query("SELECT SUM(amount) FROM payments WHERE payment_status = 'completed'")->fetchColumn() ?: 0);

$recent = $db->query(
    "SELECT b.id, b.booking_number, b.wedding_date, b.total_price, b.status,
            u.full_name AS customer_name, v.business_name
     FROM bookings b
     JOIN users u ON b.customer_id = u.id
     JOIN vendors v ON b.vendor_id = v.id
     ORDER BY b.id DESC
     LIMIT 5"
)->fetchAll();

sendResponse(true, "Dashboard loaded.", [
    'stats' => [
        'total_customers' => $totalCustomers,
        'total_vendors'   => $totalVendors,
        'pending_vendors' => $pendingVendors,
        'total_bookings'  => $totalBookings,
        'total_revenue'   => $totalRevenue,
    ],
    'recent_bookings' => $recent,
]);
?>
