-- =============================================================================
-- Rental App Database Schema (MySQL / MariaDB)
-- Generated from server/index.js, server/setup-db.js, and server/routes/*.js
-- =============================================================================

CREATE DATABASE IF NOT EXISTS `rental_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `rental_db`;

-- -----------------------------------------------------------------------------
-- 1. users
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `mobile_number` VARCHAR(15) NOT NULL UNIQUE,
  `unique_id` VARCHAR(5) UNIQUE,
  `otp` VARCHAR(6),
  `password` VARCHAR(255),
  `full_name` VARCHAR(100),
  `email` VARCHAR(255),
  `address` TEXT,
  `city` VARCHAR(50) DEFAULT 'Pondicherry',
  `profile_photo` VARCHAR(255),
  `is_verified` BOOLEAN DEFAULT FALSE,
  `role` ENUM('master', 'vehicle-owners', 'user') DEFAULT 'user'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 2. verifications
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `verifications` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT,
  `aadhar_card_url` VARCHAR(255),
  `driving_license_url` VARCHAR(255),
  `status` ENUM('Pending', 'Verified', 'Rejected') DEFAULT 'Pending',
  `rejection_reason` TEXT,
  CONSTRAINT `fk_verifications_user`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 3. vehicles
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vehicles` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT,
  `type` VARCHAR(50),
  `name` VARCHAR(100),
  `model_year` INT,
  `registration_number` VARCHAR(50),
  `rc_book_url` VARCHAR(255),
  `seating_capacity` INT,
  `fuel_type` VARCHAR(50),
  `mileage` DECIMAL(10,2),
  `price_per_day` DECIMAL(10,2),
  `price_per_hour` DECIMAL(10,2),
  `price_per_km` DECIMAL(10,2),
  `max_km_per_day` INT,
  `pickup_location` VARCHAR(255),
  `landmark` VARCHAR(255),
  `transmission_type` VARCHAR(50),
  `status` ENUM('Waiting for Approval', 'Approved', 'Rejected') DEFAULT 'Waiting for Approval',
  `rejection_reason` TEXT,
  `approved_at` DATETIME,
  `latitude` DECIMAL(10,8),
  `longitude` DECIMAL(11,8),
  `is_best_car` BOOLEAN DEFAULT FALSE,
  `sort_order` INT DEFAULT 0,
  `is_active` BOOLEAN DEFAULT TRUE,
  `unavailable_dates` TEXT,
  CONSTRAINT `fk_vehicles_user`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 4. vehicle_media
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vehicle_media` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `vehicle_id` INT,
  `media_url` VARCHAR(255),
  `media_type` ENUM('image', 'video'),
  `sort_order` INT DEFAULT 0,
  CONSTRAINT `fk_vehicle_media_vehicle`
    FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 5. subscriptions
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `subscriptions` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT,
  `plan_name` VARCHAR(50),
  `duration_days` INT,
  `plan_price` DECIMAL(10,2),
  `status` ENUM('Active', 'Expired', 'Stacked') DEFAULT 'Active',
  `start_date` DATETIME,
  `end_date` DATETIME,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `fk_subscriptions_user`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 6. vehicle_master
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vehicle_master` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL,
  `image_url` VARCHAR(255),
  `type` VARCHAR(50),
  `sort_order` INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 7. vehicle_calls
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vehicle_calls` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT,
  `vehicle_id` INT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `fk_vehicle_calls_user`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`),
  CONSTRAINT `fk_vehicle_calls_vehicle`
    FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 8. vehicle_reviews
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `vehicle_reviews` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `vehicle_id` INT,
  `user_id` INT,
  `rating` INT,
  `comment` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `unique_user_vehicle` (`vehicle_id`, `user_id`),
  CONSTRAINT `fk_vehicle_reviews_vehicle`
    FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles`(`id`),
  CONSTRAINT `fk_vehicle_reviews_user`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 9. services
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `services` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `type` ENUM('Puncher', 'Mechanic', 'Acting Driver', 'Tour Packages') NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `mobile` VARCHAR(15) NOT NULL,
  `location` TEXT,
  `image_url` VARCHAR(255),
  `id_proof_url` VARCHAR(255),
  `latitude` DECIMAL(10,8),
  `longitude` DECIMAL(11,8),
  `call_clicks` INT DEFAULT 0,
  `map_clicks` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 10. service_enquiries
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `service_enquiries` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `service_id` INT,
  `user_id` INT,
  `action` ENUM('call', 'map') NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `fk_service_enquiries_service`
    FOREIGN KEY (`service_id`) REFERENCES `services`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_service_enquiries_user`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 11. user_favorites
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `user_favorites` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT,
  `vehicle_id` INT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `unique_user_vehicle` (`user_id`, `vehicle_id`),
  CONSTRAINT `fk_user_favorites_user`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_user_favorites_vehicle`
    FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- Optional Upgrade Statements (only if upgrading an older DB missing columns
-- referenced by routes/profile.js, routes/admin.js, and routes/vehicles.js):
-- -----------------------------------------------------------------------------
-- ALTER TABLE `users` ADD COLUMN `email` VARCHAR(255) AFTER `full_name`;
-- ALTER TABLE `vehicles` ADD COLUMN `is_active` BOOLEAN DEFAULT TRUE;
-- ALTER TABLE `vehicles` ADD COLUMN `unavailable_dates` TEXT;
