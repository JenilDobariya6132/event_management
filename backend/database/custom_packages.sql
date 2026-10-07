-- ============================================================
-- Customize Wedding Package — Additional Tables
-- Database: wedding_management
-- Run this AFTER wedding_management.sql
-- ============================================================

USE `wedding_management`;

-- ============================================================
-- Table 1: custom_packages
-- Master record for each customer-built package
-- ============================================================
CREATE TABLE IF NOT EXISTS `custom_packages` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `package_uid` VARCHAR(30) NOT NULL UNIQUE COMMENT 'e.g. CP-2026-00001',
  `user_id` INT NOT NULL,
  `package_name` VARCHAR(200) NOT NULL,
  `wedding_id` INT DEFAULT NULL COMMENT 'Link to weddings table if exists',
  `bride_name` VARCHAR(100) NOT NULL DEFAULT '',
  `groom_name` VARCHAR(100) NOT NULL DEFAULT '',
  `wedding_date` DATE NOT NULL,
  `wedding_location` VARCHAR(200) NOT NULL DEFAULT '',
  `guest_count` INT NOT NULL DEFAULT 100,
  `wedding_type` VARCHAR(100) DEFAULT 'Full Wedding' COMMENT 'Full Wedding, Reception, Sangeet, Haldi, etc.',
  `wedding_style` VARCHAR(100) DEFAULT 'Royal Traditional',
  `budget` DECIMAL(14,2) NOT NULL DEFAULT 500000.00,
  `subtotal` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `discount` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `tax` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `additional_charges` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `grand_total` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `status` ENUM(
    'Draft',
    'Submitted',
    'Quote Requested',
    'Partially Booked',
    'Confirmed',
    'Completed',
    'Cancelled'
  ) NOT NULL DEFAULT 'Draft',
  `special_requirements` TEXT DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`wedding_id`) REFERENCES `weddings`(`id`) ON DELETE SET NULL,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_status` (`status`),
  INDEX `idx_wedding_date` (`wedding_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Table 2: custom_package_services
-- Each selected service / line-item inside a package
-- ============================================================
CREATE TABLE IF NOT EXISTS `custom_package_services` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `package_id` INT NOT NULL,
  `category_id` INT DEFAULT NULL,
  `category_name` VARCHAR(100) NOT NULL DEFAULT '',
  `vendor_id` INT DEFAULT NULL,
  `vendor_name` VARCHAR(150) NOT NULL DEFAULT '',
  `service_id` INT DEFAULT NULL,
  `vendor_package_id` INT DEFAULT NULL COMMENT 'vendor_packages.id if selected from a package',
  `service_name` VARCHAR(200) NOT NULL,
  `package_option_name` VARCHAR(200) DEFAULT NULL COMMENT 'e.g. Candid Photography, Drone Shoot',
  `quantity` INT NOT NULL DEFAULT 1,
  `unit_price` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `additional_price` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Add-ons, extra hours, etc.',
  `total_price` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `price_per_plate` DECIMAL(10,2) DEFAULT NULL COMMENT 'Catering: price per plate',
  `options_json` TEXT DEFAULT NULL COMMENT 'JSON: selected sub-options e.g. {"drone":true,"prewedding":true}',
  `notes` TEXT DEFAULT NULL,
  `status` ENUM('Active','Removed','Replaced') NOT NULL DEFAULT 'Active',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`package_id`) REFERENCES `custom_packages`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`vendor_id`) REFERENCES `vendors`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`category_id`) REFERENCES `categories`(`id`) ON DELETE SET NULL,
  INDEX `idx_package_id` (`package_id`),
  INDEX `idx_vendor_id` (`vendor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Table 3: custom_package_vendors
-- Vendor-level metadata / confirmation tracking per package
-- ============================================================
CREATE TABLE IF NOT EXISTS `custom_package_vendors` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `package_id` INT NOT NULL,
  `vendor_id` INT NOT NULL,
  `vendor_name` VARCHAR(150) NOT NULL DEFAULT '',
  `category_name` VARCHAR(100) DEFAULT NULL,
  `vendor_total` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `availability_confirmed` TINYINT(1) DEFAULT 0,
  `vendor_status` ENUM('Pending','Accepted','Rejected','Unavailable') NOT NULL DEFAULT 'Pending',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `unique_pkg_vendor` (`package_id`, `vendor_id`),
  FOREIGN KEY (`package_id`) REFERENCES `custom_packages`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`vendor_id`) REFERENCES `vendors`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Table 4: custom_package_quotes
-- Vendor or admin quotation responses
-- ============================================================
CREATE TABLE IF NOT EXISTS `custom_package_quotes` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `package_id` INT NOT NULL,
  `vendor_id` INT DEFAULT NULL COMMENT 'NULL = admin quote',
  `vendor_name` VARCHAR(150) DEFAULT NULL,
  `original_price` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `quoted_price` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `discount_offered` DECIMAL(10,2) DEFAULT 0.00,
  `quote_notes` TEXT DEFAULT NULL,
  `optional_services_json` TEXT DEFAULT NULL COMMENT 'Vendor may suggest extras as JSON',
  `status` ENUM('Pending','Sent','Viewed','Accepted','Rejected','Expired') NOT NULL DEFAULT 'Pending',
  `expires_at` DATE DEFAULT NULL,
  `customer_response_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`package_id`) REFERENCES `custom_packages`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`vendor_id`) REFERENCES `vendors`(`id`) ON DELETE SET NULL,
  INDEX `idx_package_quotes` (`package_id`),
  INDEX `idx_quote_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Table 5: custom_package_payments
-- Payments linked to a custom package (full or partial)
-- ============================================================
CREATE TABLE IF NOT EXISTS `custom_package_payments` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `package_id` INT NOT NULL,
  `booking_id` INT DEFAULT NULL COMMENT 'If linked to a converted booking',
  `transaction_id` VARCHAR(100) NOT NULL UNIQUE,
  `payment_gateway` VARCHAR(50) DEFAULT 'Razorpay',
  `amount` DECIMAL(12,2) NOT NULL,
  `payment_method` VARCHAR(50) DEFAULT 'Card / UPI',
  `payment_status` ENUM('completed','failed','refunded') DEFAULT 'completed',
  `payment_date` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`package_id`) REFERENCES `custom_packages`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`booking_id`) REFERENCES `bookings`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Table 6: custom_package_status_history
-- Full audit trail of all status changes
-- ============================================================
CREATE TABLE IF NOT EXISTS `custom_package_status_history` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `package_id` INT NOT NULL,
  `from_status` VARCHAR(50) DEFAULT NULL,
  `to_status` VARCHAR(50) NOT NULL,
  `changed_by_user_id` INT NOT NULL,
  `changed_by_role` VARCHAR(20) NOT NULL DEFAULT 'customer',
  `notes` TEXT DEFAULT NULL,
  `changed_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`package_id`) REFERENCES `custom_packages`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`changed_by_user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  INDEX `idx_pkg_history` (`package_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Auto-increment seed for package_uid generation helper
-- ============================================================
CREATE TABLE IF NOT EXISTS `custom_package_uid_seq` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
