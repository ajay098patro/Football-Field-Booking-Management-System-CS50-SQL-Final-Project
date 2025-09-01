-- Owners
INSERT INTO `owner` (`first`, `last`, `contact`, `email`, `password`) VALUES
('John', 'Smith', '7100000001', 'john.smith@example.com', 'ownerpass1'),
('Emily', 'Clark', '7100000002', 'emily.clark@example.com', 'ownerpass2');

-- Fields
INSERT INTO `fields` (`field_name`, `occupancy`, `owner_id`) VALUES
('Main Stadium', 30, 1),
('Training Ground', 15, 1),
('Community Park', 20, 2);

-- Users
INSERT INTO `users` (`first`, `last`, `contact`, `email`, `passwords`) VALUES
('Ajay', 'Patro', '9100000001', 'ajay@example.com', 'pass1'),
('Ravi', 'Sharma', '9100000002', 'ravi@example.com', 'pass2'),
('Meera', 'Khan', '9100000003', 'meera@example.com', 'pass3'),
('Anita', 'Gupta', '9100000004', 'anita@example.com', 'pass4'),
('Rohan', 'Verma', '9100000005', 'rohan@example.com', 'pass5'),
('Neha', 'Singh', '9100000006', 'neha@example.com', 'pass6'),
('Vikram', 'Das', '9100000007', 'vikram@example.com', 'pass7'),
('Pooja', 'Rao', '9100000008', 'pooja@example.com', 'pass8'),
('Arjun', 'Malik', '9100000009', 'arjun@example.com', 'pass9'),
('Sneha', 'Nair', '9100000010', 'sneha@example.com', 'pass10'),
('Kabir', 'Bose', '9100000011', 'kabir@example.com', 'pass11');

-- Teams
INSERT INTO `team` (`team_name`, `description`) VALUES
('Virtual Warriors', 'Top-tier virtual league team'),
('Street Hawks', 'Community football team'),
('Dream Strikers', 'Amateur but ambitious team');

-- Team Members
INSERT INTO `team_member` (`team_id`, `user_id`) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5),
(2, 6), (2, 7), (2, 8),
(3, 9), (3, 10), (3, 11);

-- Individual Bookings (No Overlap)
INSERT INTO `booking` (`booked_by_team`, `field_id`, `user_id`, `booked_by`, `start`, `status`)
VALUES
(FALSE, 1, 1, 1, '2025-08-07 08:00:00', 'confirmed'),
(FALSE, 2, 2, 2, '2025-08-07 13:00:00', 'confirmed');

-- Team Bookings (No Overlap, auto-adds members)
INSERT INTO `booking` (`booked_by_team`, `field_id`, `team_id`, `booked_by`, `start`, `status`)
VALUES
(TRUE, 1, 1, 1, '2025-08-07 10:30:00', 'confirmed'),
(TRUE, 3, 2, 6, '2025-08-07 15:30:00', 'confirmed');
