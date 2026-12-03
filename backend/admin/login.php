<?php
// backend/admin/login.php
// Admin sign-in. Only users with role = 'admin' may enter the panel.

require_once __DIR__ . "/../config/database.php";
require_once __DIR__ . "/../config/config.php";

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Already signed in - go straight to the dashboard.
if (!empty($_SESSION['admin'])) {
    header("Location: index.php");
    exit();
}

$error = '';
$email = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = isset($_POST['email']) ? strtolower(trim($_POST['email'])) : '';
    $password = isset($_POST['password']) ? $_POST['password'] : '';

    if ($email === '' || $password === '') {
        $error = 'Please enter both your email and password.';
    } else {
        $db = (new Database())->getConnection();

        $stmt = $db->prepare(
            "SELECT u.id, u.full_name, u.email, u.password_hash, u.status, u.role, a.role_title
             FROM users u
             LEFT JOIN admins a ON a.user_id = u.id
             WHERE u.email = ? LIMIT 1"
        );
        $stmt->execute([$email]);
        $user = $stmt->fetch();

        if (!$user || $user['role'] !== 'admin' || !password_verify($password, $user['password_hash'])) {
            $error = 'Invalid email address or password.';
        } elseif ($user['status'] !== 'active') {
            $error = 'This admin account is not active.';
        } else {
            // New session id on privilege change, to prevent session fixation.
            session_regenerate_id(true);

            $_SESSION['admin'] = [
                'id' => (int)$user['id'],
                'full_name' => $user['full_name'],
                'email' => $user['email'],
                'role_title' => $user['role_title'] ?: 'Administrator',
            ];

            header("Location: index.php");
            exit();
        }
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login - Royal Wedding Events</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="login-page">
    <div class="login-card">
        <div class="login-brand">👑 Royal Wedding</div>
        <h1>Admin Panel</h1>
        <p class="login-sub">Sign in to manage vendors, customers and bookings.</p>

        <?php if ($error !== ''): ?>
            <div class="login-error"><?= htmlspecialchars($error) ?></div>
        <?php endif; ?>

        <form method="POST" action="login.php">
            <label for="email">Email Address</label>
            <input type="email" id="email" name="email" required autofocus
                   value="<?= htmlspecialchars($email) ?>">

            <label for="password">Password</label>
            <input type="password" id="password" name="password" required>

            <button type="submit" class="btn btn-primary">Sign In</button>
        </form>
    </div>
</body>
</html>
