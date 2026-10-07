-- =========================================================
-- Vendor Side Module - Database Schema Additions
-- Run this AFTER the base wedding_management.sql
-- Database: wedding_management
-- =========================================================

USE `wedding_management`;

-- -------------------------------------------------------
-- 1. Extend vendors table with additional columns
-- -------------------------------------------------------
ALTER TABLE `vendors`
  ADD COLUMN IF NOT EXISTS `owner_name` VARCHAR(100) DEFAULT NULL AFTER `user_id`,
  ADD COLUMN IF NOT EXISTS `experience_years` INT DEFAULT 0 AFTER `description`,
  ADD COLUMN IF NOT EXISTS `logo_url` VARCHAR(255) DEFAULT NULL AFTER `experience_years`,
  ADD COLUMN IF NOT EXISTS `website` VARCHAR(255) DEFAULT NULL AFTER `logo_url`,
  ADD COLUMN IF NOT EXISTS `facebook` VARCHAR(255) DEFAULT NULL AFTER `website`,
  ADD COLUMN IF NOT EXISTS `instagram` VARCHAR(255) DEFAULT NULL AFTER `facebook`,
  ADD COLUMN IF NOT EXISTS `youtube` VARCHAR(255) DEFAULT NULL AFTER `instagram`,
  ADD COLUMN IF NOT EXISTS `working_hours` VARCHAR(100) DEFAULT '9:00 AM - 6:00 PM' AFTER `youtube`,
  ADD COLUMN IF NOT EXISTS `is_published` TINYINT(1) DEFAULT 0 AFTER `working_hours`,
  ADD COLUMN IF NOT EXISTS `suspended_reason` TEXT DEFAULT NULL AFTER `is_published`,
  ADD COLUMN IF NOT EXISTS `admin_notes` TEXT DEFAULT NULL AFTER `suspended_reason`;

-- Update status enum to include 'suspended'
ALTER TABLE `vendors` MODIFY COLUMN `status` ENUM('pending','approved','rejected','suspended') NOT NULL DEFAULT 'pending';

-- -------------------------------------------------------
-- 2. Vendor Services (extended - replaces basic vendor_services)
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vendor_service_listings` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `vendor_id` INT NOT NULL,
  `service_name` VARCHAR(150) NOT NULL,
  `category_id` INT NOT NULL,
  `description` TEXT DEFAULT NULL,
  `starting_price` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `duration` VARCHAR(100) DEFAULT NULL,      -- e.g. "1 Day", "4 Hours"
  `capacity` INT DEFAULT NULL,               -- Max guests
  `features_json` TEXT DEFAULT NULL,         -- JSON array of features
  `inclusions_json` TEXT DEFAULT NULL,       -- JSON array
  `exclusions_json` TEXT DEFAULT NULL,       -- JSON array
  `additional_charges_json` TEXT DEFAULT NULL, -- JSON: [{name,price}]
  `images_json` TEXT DEFAULT NULL,           -- JSON array of image URLs
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`vendor_id`) REFERENCES `vendors`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`category_id`) REFERENCES `categories`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -------------------------------------------------------
-- 3. Vendor Package Listings (extended)
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vendor_package_listings` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `vendor_id` INT NOT NULL,
  `package_name` VARCHAR(150) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `included_services_json` TEXT DEFAULT NULL, -- JSON: list of service IDs or names
  `package_price` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `duration` VARCHAR(100) DEFAULT NULL,
  `capacity` INT DEFAULT NULL,
  `additional_services_json` TEXT DEFAULT NULL,
  `discount_percentage` DECIMAL(5,2) DEFAULT 0.00,
  `terms_json` TEXT DEFAULT NULL,
  `images_json` TEXT DEFAULT NULL,
  `is_available` TINYINT(1) DEFAULT 1,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`vendor_id`) REFERENCES `vendors`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -------------------------------------------------------
-- 4. Vendor Staff
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vendor_staff` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `vendor_id` INT NOT NULL,
  `staff_name` VARCHAR(100) NOT NULL,
  `role` VARCHAR(100) NOT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `email` VARCHAR(100) DEFAULT NULL,
  `permissions_json` TEXT DEFAULT NULL,  -- JSON array of permission keys
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`vendor_id`) REFERENCES `vendors`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -------------------------------------------------------
-- 5. Vendor Offers (vendor-specific, extends system offers)
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vendor_offers` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `vendor_id` INT NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `offer_type` ENUM('seasonal','package','coupon','percentage','flat') DEFAULT 'percentage',
  `coupon_code` VARCHAR(50) DEFAULT NULL UNIQUE,
  `discount_percentage` DECIMAL(5,2) DEFAULT 0.00,
  `discount_flat` DECIMAL(10,2) DEFAULT 0.00,
  `max_discount` DECIMAL(10,2) DEFAULT NULL,
  `min_booking_amount` DECIMAL(10,2) DEFAULT 0.00,
  `valid_from` DATE NOT NULL,
  `valid_until` DATE NOT NULL,
  `max_uses` INT DEFAULT NULL,
  `used_count` INT DEFAULT 0,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`vendor_id`) REFERENCES `vendors`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -------------------------------------------------------
-- 6. Quotations Table (standalone vendor quotations)
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS `quotations` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `quotation_number` VARCHAR(50) NOT NULL UNIQUE,
  `vendor_id` INT NOT NULL,
  `customer_id` INT NOT NULL,
  `booking_id` INT DEFAULT NULL,
  `custom_package_id` INT DEFAULT NULL,
  `package_service_id` INT DEFAULT NULL,  -- links to custom_package_services
  `quotation_type` ENUM('booking','custom_package','inquiry') DEFAULT 'inquiry',
  `subtotal` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `additional_charges` DECIMAL(12,2) DEFAULT 0.00,
  `discount_amount` DECIMAL(12,2) DEFAULT 0.00,
  `tax_amount` DECIMAL(12,2) DEFAULT 0.00,
  `grand_total` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `payment_terms` TEXT DEFAULT NULL,
  `validity_days` INT DEFAULT 7,
  `valid_until` DATE DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `terms_conditions` TEXT DEFAULT NULL,
  `status` ENUM('Draft','Sent','Viewed','Accepted','Rejected','Expired','Withdrawn') DEFAULT 'Draft',
  `customer_response_at` TIMESTAMP DEFAULT NULL,
  `sent_at` TIMESTAMP DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`vendor_id`) REFERENCES `vendors`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`customer_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -------------------------------------------------------
-- 7. Quotation Items
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS `quotation_items` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `quotation_id` INT NOT NULL,
  `item_name` VARCHAR(150) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `quantity` INT DEFAULT 1,
  `unit_price` DECIMAL(10,2) NOT NULL,
  `subtotal` DECIMAL(10,2) NOT NULL,
  `sort_order` INT DEFAULT 0,
  FOREIGN KEY (`quotation_id`) REFERENCES `quotations`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -------------------------------------------------------
-- 8. Vendor Messages (chat between vendor & customer)
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vendor_messages` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `sender_id` INT NOT NULL,
  `receiver_id` INT NOT NULL,
  `vendor_id` INT NOT NULL,
  `booking_id` INT DEFAULT NULL,
  `quotation_id` INT DEFAULT NULL,
  `message` TEXT NOT NULL,
  `attachment_url` VARCHAR(255) DEFAULT NULL,
  `is_read` TINYINT(1) DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`sender_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`receiver_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`vendor_id`) REFERENCES `vendors`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -------------------------------------------------------
-- 9. Review Responses (vendor replies to reviews)
-- -------------------------------------------------------
ALTER TABLE `reviews`
  ADD COLUMN IF NOT EXISTS `vendor_reply` TEXT DEFAULT NULL AFTER `comment`,
  ADD COLUMN IF NOT EXISTS `vendor_replied_at` TIMESTAMP DEFAULT NULL AFTER `vendor_reply`;

-- -------------------------------------------------------
-- 10. Extend bookings table with vendor-side fields
-- -------------------------------------------------------
ALTER TABLE `bookings`
  ADD COLUMN IF NOT EXISTS `custom_package_id` INT DEFAULT NULL AFTER `destination_package_id`,
  ADD COLUMN IF NOT EXISTS `service_listing_id` INT DEFAULT NULL AFTER `custom_package_id`,
  ADD COLUMN IF NOT EXISTS `package_listing_id` INT DEFAULT NULL AFTER `service_listing_id`,
  ADD COLUMN IF NOT EXISTS `advance_paid` DECIMAL(10,2) DEFAULT 0.00 AFTER `total_price`,
  ADD COLUMN IF NOT EXISTS `cancellation_reason` TEXT DEFAULT NULL AFTER `advance_paid`,
  ADD COLUMN IF NOT EXISTS `vendor_notes` TEXT DEFAULT NULL AFTER `cancellation_reason`,
  ADD COLUMN IF NOT EXISTS `completed_at` TIMESTAMP DEFAULT NULL AFTER `vendor_notes`;

-- -------------------------------------------------------
-- 11. Extend custom_package_services to link vendors
-- -------------------------------------------------------
-- Check if custom_package_services exists first (from existing schema)
CREATE TABLE IF NOT EXISTS `custom_package_services` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `package_id` INT NOT NULL,
  `category_id` INT DEFAULT NULL,
  `category_name` VARCHAR(100) NOT NULL,
  `vendor_id` INT DEFAULT NULL,
  `service_name` VARCHAR(150) DEFAULT NULL,
  `custom_description` TEXT DEFAULT NULL,
  `estimated_price` DECIMAL(10,2) DEFAULT 0.00,
  `quoted_price` DECIMAL(10,2) DEFAULT 0.00,
  `status` ENUM('Pending','Quote Requested','Quoted','Accepted','Rejected','Confirmed') DEFAULT 'Pending',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Add vendor_quotation_id to custom_package_services if not exists
ALTER TABLE `custom_package_services`
  ADD COLUMN IF NOT EXISTS `quotation_id` INT DEFAULT NULL AFTER `status`,
  ADD COLUMN IF NOT EXISTS `vendor_notes` TEXT DEFAULT NULL AFTER `quotation_id`;

-- -------------------------------------------------------
-- 12. Custom Packages main table (if not exists from base)
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS `custom_packages` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `package_uid` VARCHAR(50) NOT NULL UNIQUE,
  `user_id` INT NOT NULL,
  `wedding_id` INT DEFAULT NULL,
  `package_name` VARCHAR(150) NOT NULL,
  `bride_name` VARCHAR(100) DEFAULT 'Bride',
  `groom_name` VARCHAR(100) DEFAULT 'Groom',
  `wedding_date` DATE NOT NULL,
  `wedding_location` VARCHAR(200) DEFAULT '',
  `guest_count` INT DEFAULT 100,
  `wedding_type` VARCHAR(100) DEFAULT 'Full Wedding',
  `wedding_style` VARCHAR(100) DEFAULT 'Royal Traditional',
  `budget` DECIMAL(12,2) DEFAULT 0.00,
  `subtotal` DECIMAL(12,2) DEFAULT 0.00,
  `discount` DECIMAL(12,2) DEFAULT 0.00,
  `tax` DECIMAL(12,2) DEFAULT 0.00,
  `additional_charges` DECIMAL(12,2) DEFAULT 0.00,
  `grand_total` DECIMAL(12,2) DEFAULT 0.00,
  `status` ENUM('Draft','Submitted','Quote Requested','Confirmed','Cancelled') DEFAULT 'Draft',
  `special_requirements` TEXT DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -------------------------------------------------------
-- INDEXES for performance
-- -------------------------------------------------------
CREATE INDEX IF NOT EXISTS `idx_quotations_vendor` ON `quotations`(`vendor_id`);
CREATE INDEX IF NOT EXISTS `idx_quotations_customer` ON `quotations`(`customer_id`);
CREATE INDEX IF NOT EXISTS `idx_quotations_status` ON `quotations`(`status`);
CREATE INDEX IF NOT EXISTS `idx_messages_vendor` ON `vendor_messages`(`vendor_id`);
CREATE INDEX IF NOT EXISTS `idx_messages_receiver` ON `vendor_messages`(`receiver_id`);
CREATE INDEX IF NOT EXISTS `idx_vendor_offers_vendor` ON `vendor_offers`(`vendor_id`);
CREATE INDEX IF NOT EXISTS `idx_vendor_service_listings_vendor` ON `vendor_service_listings`(`vendor_id`);
CREATE INDEX IF NOT EXISTS `idx_vendor_package_listings_vendor` ON `vendor_package_listings`(`vendor_id`);
CREATE INDEX IF NOT EXISTS `idx_vendor_staff_vendor` ON `vendor_staff`(`vendor_id`);
CREATE INDEX IF NOT EXISTS `idx_custom_pkg_services_vendor` ON `custom_package_services`(`vendor_id`);
CREATE INDEX IF NOT EXISTS `idx_custom_pkg_services_pkg` ON `custom_package_services`(`package_id`);
