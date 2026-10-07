<?php
// backend/api/vendor/vendor_login.php

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/auth.php";

$db = (new Database())->getConnection();

$input = json_decode(file_get_contents("php://input"), true);
$email    = strtolower(trim($input['email'] ?? ''));
$password = $input['password'] ?? '';

if (empty($email) || empty($password)) {
    sendResponse(false, "Email and password are required.", null, 400);
}

// Fetch user
$stmt = $db->prepare(
    "SELECT u.id, u.full_name, u.email, u.password_hash, u.phone, u.role, u.profile_image, u.status,
            v.id AS vendor_id, v.business_name, v.status AS vendor_status, v.is_published,
            v.category_id, v.city, v.rating, v.logo_url
     FROM users u
     LEFT JOIN vendors v ON v.user_id = u.id
     WHERE u.email = ? AND u.role = 'vendor'
     LIMIT 1"
);
$stmt->execute([$email]);
$user = $stmt->fetch();

if (!$user) {
    sendResponse(false, "No vendor account found with this email.", null, 404);
}

if ($user['status'] === 'suspended') {
    sendResponse(false, "Your account has been suspended. Please contact support.", null, 403);
}

if (!password_verify($password, $user['password_hash'])) {
    sendResponse(false, "Incorrect password. Please try again.", null, 401);
}

$tokenData = [
    'id'        => (int)$user['id'],
    'email'     => $user['email'],
    'role'      => 'vendor',
    'full_name' => $user['full_name'],
];
$token = generateToken($tokenData);

sendResponse(true, "Login successful!", [
    'token' => $token,
    'user'  => [
        'id'            => (int)$user['id'],
        'full_name'     => $user['full_name'],
        'email'         => $user['email'],
        'phone'         => $user['phone'],
        'role'          => 'vendor',
        'profile_image' => $user['profile_image'],
        'vendor_id'     => $user['vendor_id'] ? (int)$user['vendor_id'] : null,
    ],
    'vendor' => [
        'id'            => $user['vendor_id'] ? (int)$user['vendor_id'] : null,
        'business_name' => $user['business_name'],
        'status'        => $user['vendor_status'],
        'is_published'  => (bool)$user['is_published'],
        'category_id'   => $user['category_id'] ? (int)$user['category_id'] : null,
        'city'          => $user['city'],
        'rating'        => $user['rating'] ? (float)$user['rating'] : 0.0,
        'logo_url'      => $user['logo_url'],
    ]
]);
?>
