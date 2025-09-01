-- ===========================================
-- USERS
-- ===========================================

-- Get all users
-- PREPARED: SELECT * FROM users;
SELECT 
    `id`, 
    CONCAT(`first`, ' ', `last`) AS full_name, 
    `email`, 
    `contact` 
FROM `users`;

-- Get single user by id
-- PREPARED: SELECT * FROM users WHERE id = ?;
SELECT 
    `id`, 
    `first`, 
    `last`, 
    `email`, 
    `contact` 
FROM `users`
WHERE `id` = ?;

-- ===========================================
-- TEAMS
-- ===========================================

-- Get all teams with member count
-- PREPARED: SELECT ... FROM team;
SELECT 
    `t`.`id`, 
    `t`.`team_name`, 
    `t`.`description`, 
    `t`.`member_count`
FROM `team` t;

-- Get team members
-- PREPARED: SELECT ... FROM team_member JOIN users ... WHERE team_id = ?;
SELECT 
    `u`.`id`, 
    CONCAT(`u`.`first`, ' ', `u`.`last`) AS member_name 
FROM `team_member` tm
JOIN `users` u ON tm.user_id = u.id
WHERE tm.team_id = ?;

-- Add member to team
-- PREPARED: INSERT INTO team_member (team_id, user_id) VALUES (?, ?);
INSERT INTO `team_member` (`team_id`, `user_id`)
VALUES (?, ?);

-- ===========================================
-- FIELDS
-- ===========================================

-- Get all fields with owner names
-- PREPARED: SELECT ... FROM fields JOIN owner;
SELECT 
    `f`.`id`, 
    `f`.`field_name`, 
    `f`.`occupancy`, 
    CONCAT(`o`.`first`, ' ', `o`.`last`) AS owner_name 
FROM `fields` f
JOIN `owner` o ON f.owner_id = o.id;

-- ===========================================
-- BOOKINGS
-- ===========================================

-- Get all bookings for a field
-- PREPARED: SELECT ... FROM booking LEFT JOIN team/users WHERE field_id = ?;
SELECT 
    `b`.`id` AS booking_id,
    `b`.`start`,
    `b`.`end`,
    `b`.`status`,
    `b`.`booked_by_team`,
    CASE 
        WHEN b.booked_by_team = TRUE THEN t.team_name
        ELSE CONCAT(u.first, ' ', u.last)
    END AS booked_by_name
FROM `booking` b
LEFT JOIN `team` t ON b.team_id = t.id
LEFT JOIN `users` u ON b.user_id = u.id
WHERE b.field_id = ?
ORDER BY b.start DESC;

-- Check availability for a time range
-- PREPARED: SELECT COUNT(*) FROM booking WHERE ...;
SELECT COUNT(*) AS conflicts
FROM `booking`
WHERE `field_id` = ?
  AND `status` = 'confirmed'
  AND (
    (start <= ? AND end > ?) OR
    (start < ? AND end >= ?)
  );

-- Create individual booking
-- PREPARED: INSERT INTO booking (booked_by_team, field_id, user_id, booked_by, start, status) VALUES (FALSE, ?, ?, ?, ?, 'pending');
INSERT INTO `booking` 
(`booked_by_team`, `field_id`, `user_id`, `booked_by`, `start`, `status`)
VALUES (FALSE, ?, ?, ?, ?, 'pending');

-- Create team booking
-- PREPARED: INSERT INTO booking (booked_by_team, field_id, team_id, booked_by, start, status) VALUES (TRUE, ?, ?, ?, ?, 'pending');
INSERT INTO `booking` 
(`booked_by_team`, `field_id`, `team_id`, `booked_by`, `start`, `status`)
VALUES (TRUE, ?, ?, ?, ?, 'pending');

-- Get members in a booking
-- PREPARED: SELECT ... FROM booking_member JOIN users WHERE booking_id = ?;
SELECT 
    u.id, 
    CONCAT(u.first, ' ', u.last) AS member_name
FROM `booking_member` bm
JOIN `users` u ON bm.user_id = u.id
WHERE bm.booking_id = ?;

-- ===========================================
-- OWNER ALERTS
-- ===========================================

-- Get all alerts for an owner
-- PREPARED: SELECT ... FROM owner_alerts JOIN booking JOIN users WHERE owner_id = ?;
SELECT 
    a.id, 
    a.message, 
    a.is_read, 
    a.created_at,
    CONCAT(u.first, ' ', u.last) AS booked_by_user
FROM `owner_alerts` a
JOIN `booking` b ON a.booking_id = b.id
LEFT JOIN `users` u ON b.booked_by = u.id
WHERE a.owner_id = ?
ORDER BY a.created_at DESC;

-- Mark alert as read
-- PREPARED: UPDATE owner_alerts SET is_read = TRUE WHERE id = ?;
UPDATE `owner_alerts` 
SET `is_read` = TRUE 
WHERE `id` = ?;

-- ===========================================
-- PAYMENTS
-- ===========================================

-- Add payment
-- PREPARED: INSERT INTO payments (booking_id, amount, status, paid_at) VALUES (?, ?, 'paid', NOW());
INSERT INTO `payments` (`booking_id`, `amount`, `status`, `paid_at`)
VALUES (?, ?, 'paid', NOW());

-- Get payments for a booking
-- PREPARED: SELECT ... FROM payments WHERE booking_id = ?;
SELECT 
    id, amount, status, paid_at
FROM `payments`
WHERE booking_id = ?;
