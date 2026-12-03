<?php
// backend/api/admin/admin_login.php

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

// Only accounts with role = 'admin' may enter the admin panel.
$stmt = $db->prepare(
    "SELECT u.id, u.full_name, u.email, u.password_hash, u.phone, u.role,
            u.profile_image, u.status, a.role_title
     FROM users u
     LEFT JOIN admins a ON a.user_id = u.id
     WHERE u.email = ? AND u.role = 'admin'
     LIMIT 1"
);
$stmt->execute([$email]);
$user = $stmt->fetch();

if (!$user) {
    sendResponse(false, "No admin account found with this email.", null, 404);
}

if ($user['status'] === 'suspended') {
    sendResponse(false, "Your account has been suspended. Please contact support.", null, 403);
}

if (!password_verify($password, $user['password_hash'])) {
    sendResponse(false, "Incorrect password. Please try again.", null, 401);
}

$token = generateToken([
    'id'        => (int)$user['id'],
    'email'     => $user['email'],
    'role'      => 'admin',
    'full_name' => $user['full_name'],
]);

sendResponse(true, "Login successful!", [
    'token' => $token,
    'user'  => [
        'id'            => (int)$user['id'],
        'full_name'     => $user['full_name'],
        'email'         => $user['email'],
        'phone'         => $user['phone'],
        'role'          => 'admin',
        'profile_image' => $user['profile_image'],
        'role_title'    => $user['role_title'] ?: 'Administrator',
    ],
]);
?>
