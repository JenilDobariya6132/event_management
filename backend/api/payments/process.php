<?php
// backend/api/payments/process.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/validation.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();
$currentUser = requireRole(['customer', 'admin']);

$input = getJsonInput();

$bookingId = isset($input['booking_id']) ? (int)$input['booking_id'] : 0;
$amount = isset($input['amount']) ? (float)$input['amount'] : 0.00;
$paymentGateway = isset($input['payment_gateway']) ? trim($input['payment_gateway']) : 'Razorpay';
$paymentMethod = isset($input['payment_method']) ? trim($input['payment_method']) : 'UPI / Card';

// Supported Payment Gateways: Razorpay, Stripe, Paytm, PhonePe, PayPal, Cashfree
$allowedGateways = ['Razorpay', 'Stripe', 'Paytm', 'PhonePe', 'PayPal', 'Cashfree'];
if (!in_array($paymentGateway, $allowedGateways)) {
    $paymentGateway = 'Razorpay';
}

if ($bookingId <= 0 || $amount <= 0) {
    sendResponse(false, "Valid booking ID and payment amount are required.", null, 400);
}

// Determine transaction status
$isCash = strpos(strtolower($paymentMethod), 'cash') !== false || strpos(strtolower($paymentMethod), 'venue') !== false;
$paymentStatus = $isCash ? 'completed' : 'completed'; // Marked completed for instant verification
$bookingPaymentStatus = $isCash ? 'paid' : 'paid';

// Generate unique mock gateway transaction ID
$prefix = strtoupper(substr($paymentGateway, 0, 3));
$transactionId = "PAY-" . $prefix . "-" . time() . rand(100, 999);

try {
    $db->beginTransaction();

    // 1. Insert Payment Record
    $stmt = $db->prepare("INSERT INTO payments (booking_id, transaction_id, payment_gateway, amount, payment_method, payment_status) VALUES (?, ?, ?, ?, ?, ?)");
    $stmt->execute([$bookingId, $transactionId, $paymentGateway, $amount, $paymentMethod, $paymentStatus]);

    // 2. Update Booking Status
    $stmtB = $db->prepare("UPDATE bookings SET payment_status = ?, status = 'Confirmed' WHERE id = ?");
    $stmtB->execute([$bookingPaymentStatus, $bookingId]);

    // 3. Notify Customer
    $stmtNotif = $db->prepare("INSERT INTO notifications (user_id, title, message, type) VALUES (?, 'Payment Successful', ?, 'payment')");
    $stmtNotif->execute([
        $currentUser['user_id'],
        "Payment of ₹" . number_format($amount, 2) . " via $paymentGateway ($paymentMethod) was successful. Txn ID: $transactionId"
    ]);

    $db->commit();

    sendResponse(true, "Payment processed successfully!", [
        "transaction_id" => $transactionId,
        "booking_id" => $bookingId,
        "amount" => $amount,
        "payment_status" => $paymentStatus,
        "payment_gateway" => $paymentGateway,
        "payment_method" => $paymentMethod
    ]);

} catch (Exception $e) {
    $db->rollBack();
    sendResponse(false, "Payment processing failed: " . $e->getMessage(), null, 500);
}
?>
