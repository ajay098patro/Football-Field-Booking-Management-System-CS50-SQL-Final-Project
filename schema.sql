-- Initialize database
CREATE DATABASE `football`;
USE `football`;

-- Users
CREATE TABLE `users` (
    `id` INT UNSIGNED AUTO_INCREMENT,
    `first` VARCHAR(20) NOT NULL,
    `last` VARCHAR(25),
    `contact` VARCHAR(15) CHECK (`contact` REGEXP '^[0-9]{10,15}$'),
    `email` VARCHAR(224) UNIQUE NOT NULL CHECK (`email` REGEXP '^[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}$'),
    `passwords` VARCHAR(30) NOT NULL,
    PRIMARY KEY (`id`)
);

-- Owners
CREATE TABLE `owner` (
    `id` MEDIUMINT UNSIGNED AUTO_INCREMENT,
    `first` VARCHAR(25) NOT NULL, 
    `last` VARCHAR(30),
    `contact` VARCHAR(15) NOT NULL UNIQUE CHECK (`contact` REGEXP '^[0-9]{10,15}$'),
    `email` VARCHAR(224) UNIQUE NOT NULL CHECK (`email` REGEXP '^[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}$'),
    `password` VARCHAR(30) NOT NULL,
    PRIMARY KEY (`id`)
);

-- Teams
CREATE TABLE `team` (
    `id` MEDIUMINT UNSIGNED AUTO_INCREMENT,
    `team_name` VARCHAR(50) NOT NULL UNIQUE,
    `member_count` TINYINT UNSIGNED DEFAULT 0,
    `description` TEXT,
    PRIMARY KEY (`id`)
);

-- Team Members
CREATE TABLE `team_member` (
    `team_id` MEDIUMINT UNSIGNED NOT NULL,
    `user_id` INT UNSIGNED NOT NULL,
    `joined_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`team_id`, `user_id`),
    FOREIGN KEY (`team_id`) REFERENCES `team`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
);

-- Fields
CREATE TABLE `fields` (
    `id` INT UNSIGNED AUTO_INCREMENT,
    `field_name` VARCHAR(40) NOT NULL,
    `occupancy` MEDIUMINT UNSIGNED,
    `owner_id` MEDIUMINT UNSIGNED,
    PRIMARY KEY (`id`),
    FOREIGN KEY (`owner_id`) REFERENCES `owner`(`id`)
);

-- Bookings
CREATE TABLE `booking` (
    `id` INT UNSIGNED AUTO_INCREMENT,
    `booked_by_team` BOOLEAN,
    `team_id` MEDIUMINT UNSIGNED NULL,
    `field_id` INT UNSIGNED NOT NULL,
    `user_id` INT UNSIGNED NULL,
    `status` ENUM('pending','confirmed','cancelled') DEFAULT 'pending',
    `start` DATETIME NOT NULL,
    `end` DATETIME,
    `booked_by` INT UNSIGNED NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    FOREIGN KEY (`field_id`) REFERENCES `fields`(`id`) ON DELETE RESTRICT,
    FOREIGN KEY (`team_id`) REFERENCES `team`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL,
    FOREIGN KEY (`booked_by`) REFERENCES `users`(`id`) ON DELETE SET NULL,
    UNIQUE (`field_id`, `start`, `booked_by_team`)
);

-- Booking Members
CREATE TABLE `booking_member` (
    `booking_id` INT UNSIGNED NOT NULL,
    `user_id` INT UNSIGNED NOT NULL,
    `joined_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`booking_id`, `user_id`),
    FOREIGN KEY (`booking_id`) REFERENCES `booking`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
);

-- Owner Alerts
CREATE TABLE `owner_alerts` (
    `id` INT UNSIGNED AUTO_INCREMENT,
    `owner_id` MEDIUMINT UNSIGNED NOT NULL,
    `booking_id` INT UNSIGNED NOT NULL,
    `message` TEXT NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `is_read` BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (`id`),
    FOREIGN KEY (`owner_id`) REFERENCES `owner`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`booking_id`) REFERENCES `booking`(`id`) ON DELETE CASCADE
);

-- Payments
CREATE TABLE `payments` (
    `id` INT UNSIGNED AUTO_INCREMENT,
    `booking_id` INT UNSIGNED NOT NULL,
    `amount` DECIMAL(10,2) NOT NULL,
    `status` ENUM('pending','paid','failed') DEFAULT 'pending',
    `paid_at` DATETIME,
    PRIMARY KEY (`id`),
    FOREIGN KEY (`booking_id`) REFERENCES `booking`(`id`) ON DELETE CASCADE
);

-- Triggers
DELIMITER $$

-- Validate booking type & set duration
CREATE TRIGGER `booking_validation`
BEFORE INSERT ON `booking`
FOR EACH ROW
BEGIN
    IF NEW.booked_by_team = TRUE THEN
        IF NEW.team_id IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Team booking must include a team_id.';
        END IF;
        SET NEW.user_id = NULL;
        SET NEW.end = DATE_ADD(NEW.start, INTERVAL 1 HOUR);
    ELSE
        IF NEW.user_id IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Individual booking must include a user_id.';
        END IF;
        SET NEW.team_id = NULL;
        SET NEW.end = DATE_ADD(NEW.start, INTERVAL 2 HOUR);
    END IF;
END$$

-- Prevent overlapping bookings
CREATE TRIGGER `prevent_overlapping_bookings`
BEFORE INSERT ON `booking`
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM `booking`
        WHERE `field_id` = NEW.field_id
          AND `status` = 'confirmed'
          AND (NEW.start < `end` AND NEW.end > `start`)
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking overlaps with an existing confirmed booking.';
    END IF;
END$$

-- Auto-add team members to team booking
CREATE TRIGGER `auto_add_team_members`
AFTER INSERT ON `booking`
FOR EACH ROW
BEGIN
    IF NEW.booked_by_team = TRUE THEN
        INSERT INTO `booking_member` (`booking_id`, `user_id`)
        SELECT NEW.id, tm.user_id 
        FROM `team_member` tm 
        WHERE tm.team_id = NEW.team_id;
    END IF;
END$$

-- Update team member count
CREATE TRIGGER `update_team_count_after_add`
AFTER INSERT ON `team_member`
FOR EACH ROW
BEGIN
    UPDATE `team` 
    SET member_count = (SELECT COUNT(*) FROM `team_member` WHERE team_id = NEW.team_id)
    WHERE id = NEW.team_id;
END$$

CREATE TRIGGER `update_team_count_after_remove`
AFTER DELETE ON `team_member`
FOR EACH ROW
BEGIN
    UPDATE `team` 
    SET member_count = (SELECT COUNT(*) FROM `team_member` WHERE team_id = OLD.team_id)
    WHERE id = OLD.team_id;
END$$

-- Alert owner on booking
CREATE TRIGGER `alert_owner_on_booking`
AFTER INSERT ON `booking`
FOR EACH ROW
BEGIN
    DECLARE field_owner MEDIUMINT;
    SELECT owner_id INTO field_owner FROM `fields` WHERE id = NEW.field_id;
    INSERT INTO `owner_alerts` (`owner_id`, `booking_id`, `message`)
    VALUES (field_owner, NEW.id, CONCAT('New booking created for field ID ', NEW.field_id, ' (Booking ID: ', NEW.id, ').'));
END$$

DELIMITER ;

-- Indexes
CREATE INDEX idx_booking_field_start ON `booking` (`field_id`, `start`);
CREATE INDEX idx_booking_status ON `booking` (`status`);
CREATE INDEX idx_alert_owner ON `owner_alerts` (`owner_id`, `is_read`);
