<?php
// backend/api/vendor/vendor_register.php
// Vendor Registration with business details + documents

require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../config/config.php";
require_once __DIR__ . "/../../includes/response.php";
require_once __DIR__ . "/../../includes/validation.php";

header("Content-Type: application/json; charset=UTF-8");

$db = (new Database())->getConnection();
$input = getJsonInput();

// Validate required fields
$requiredFields = ['owner_name', 'business_name', 'email', 'phone', 'password', 'category_id', 'city'];
foreach ($requiredFields as $field) {
    if (empty($input[$field])) {
        sendResponse(false, "Field '$field' is required.", null, 400);
    }
}

$ownerName    = trim($input['owner_name']);
$businessName = trim($input['business_name']);
$email        = strtolower(trim($input['email']));
$phone        = trim($input['phone']);
$password     = $input['password'];
$categoryId   = (int)$input['category_id'];
$city         = trim($input['city']);
$address      = $input['address'] ?? '';
$experience   = isset($input['experience_years']) ? (int)$input['experience_years'] : 0;
$description  = $input['description'] ?? '';
$startingPrice = isset($input['starting_price']) ? (float)$input['starting_price'] : 0.00;
$logoUrl      = $input['logo_url'] ?? '';

// Validate email format
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    sendResponse(false, "Invalid email address format.", null, 400);
}

if (strlen($password) < 6) {
    sendResponse(false, "Password must be at least 6 characters.", null, 400);
}

// Check email uniqueness
$stmtCheck = $db->prepare("SELECT id FROM users WHERE email = ? LIMIT 1");
$stmtCheck->execute([$email]);
if ($stmtCheck->fetch()) {
    sendResponse(false, "This email is already registered. Please login instead.", null, 409);
}

// Hash password
$passwordHash = password_hash($password, PASSWORD_BCRYPT);

// Begin transaction
$db->beginTransaction();
try {
    // 1. Create user record
    $stmtUser = $db->prepare(
        "INSERT INTO users (full_name, email, password_hash, phone, role, status)
         VALUES (?, ?, ?, ?, 'vendor', 'active')"
    );
    $stmtUser->execute([$ownerName, $email, $passwordHash, $phone]);
    $userId = (int)$db->lastInsertId();

    // 2. Create vendor record (status = pending, unpublished)
    $stmtVendor = $db->prepare(
        "INSERT INTO vendors (user_id, owner_name, business_name, category_id, city, address,
         starting_price, description, experience_years, logo_url, status, is_published)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending', 0)"
    );
    $stmtVendor->execute([
        $userId, $ownerName, $businessName, $categoryId, $city,
        $address, $startingPrice, $description, $experience, $logoUrl
    ]);
    $vendorId = (int)$db->lastInsertId();

    // 3. Insert portfolio images if provided
    if (!empty($input['portfolio_images']) && is_array($input['portfolio_images'])) {
        $stmtImg = $db->prepare("INSERT INTO vendor_images (vendor_id, image_url, caption) VALUES (?, ?, ?)");
        foreach (array_slice($input['portfolio_images'], 0, 10) as $imgUrl) {
            if (!empty($imgUrl)) {
                $stmtImg->execute([$vendorId, $imgUrl, 'Portfolio Image']);
            }
        }
    }

    // 4. Insert documents if provided
    if (!empty($input['documents']) && is_array($input['documents'])) {
        $stmtDoc = $db->prepare(
            "INSERT INTO vendor_documents (vendor_id, document_type, document_path) VALUES (?, ?, ?)"
        );
        foreach ($input['documents'] as $doc) {
            if (!empty($doc['type']) && !empty($doc['path'])) {
                $stmtDoc->execute([$vendorId, $doc['type'], $doc['path']]);
            }
        }
    }

    // 5. Send welcome notification to admin
    $stmtNotif = $db->prepare(
        "INSERT INTO notifications (user_id, title, message, type)
         SELECT id, 'New Vendor Registration', ?, 'vendor'
         FROM users WHERE role='admin' LIMIT 1"
    );
    $stmtNotif->execute(["New vendor '$businessName' in $city has registered and is awaiting approval."]);

    $db->commit();

    // Generate JWT token for immediate use (status=pending means dashboard shows waiting screen)
    require_once __DIR__ . "/../../includes/auth.php";
    $userForToken = ['id' => $userId, 'email' => $email, 'role' => 'vendor', 'full_name' => $ownerName];
    $token = generateToken($userForToken);

    sendResponse(true, "Registration successful! Your profile is under review. We will notify you upon admin approval.", [
        'token'     => $token,
        'user'      => [
            'id'        => $userId,
            'full_name' => $ownerName,
            'email'     => $email,
            'phone'     => $phone,
            'role'      => 'vendor',
            'vendor_id' => $vendorId,
        ],
        'vendor'    => [
            'id'            => $vendorId,
            'business_name' => $businessName,
            'status'        => 'pending',
            'is_published'  => false,
        ]
    ]);
} catch (Exception $e) {
    $db->rollBack();
    sendResponse(false, "Registration failed: " . $e->getMessage(), null, 500);
}
?>
