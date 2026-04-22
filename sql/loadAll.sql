-- Optional cleanup if someone runs loadAll.sql directly
TRUNCATE TABLE
    payments,
    ticket_history,
    tickets,
    sensor_events,
    sensors,
    reservations,
    spots,
    lots,
    permit_history,
    permits,
    permit_types,
    vehicles,
    users,
    roles_permissions,
    permissions,
    roles
RESTART IDENTITY CASCADE;

-- =========================
-- 1. ROLES (10)
-- =========================
INSERT INTO roles (role_name) VALUES
('Student'),
('Faculty'),
('Visitor'),
('Admin'),
('Staff'),
('Security'),
('Contractor'),
('Guest'),
('Researcher'),
('Alumni');

-- =========================
-- 2. PERMISSIONS (10)
-- =========================
INSERT INTO permissions (permission_name) VALUES
('park_student_zone'),
('park_faculty_zone'),
('reserve_spot'),
('pay_reservation'),
('view_reservation'),
('manage_lots'),
('manage_spots'),
('issue_ticket'),
('run_auto_ticketing'),
('view_all_records');

-- =========================
-- 3. ROLES_PERMISSIONS (10)
-- =========================
INSERT INTO roles_permissions (role_id, permission_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(3, 4),
(3, 5),
(4, 6),
(4, 7),
(4, 8),
(4, 9),
(4, 10);

-- =========================
-- 4. USERS (10)
-- =========================
INSERT INTO users (name, email, role_id) VALUES
('Alice Johnson',   'alice@umbc.edu',   1),
('Bob Carter',      'bob@umbc.edu',     3),
('Charlie Brown',   'charlie@umbc.edu', 1),
('David Smith',     'david@umbc.edu',   2),
('Eva Thomas',      'eva@umbc.edu',     1),
('Frank Miller',    'frank@umbc.edu',   2),
('Grace Lee',       'grace@umbc.edu',   3),
('Henry Adams',     'henry@umbc.edu',   1),
('Ivy Patel',       'ivy@umbc.edu',     4),
('Jack Wilson',     'jack@umbc.edu',    3);

-- =========================
-- 5. VEHICLES (10)
-- =========================
INSERT INTO vehicles (license_plate, user_id, make, model, color) VALUES
('ABC1234', 1, 'Toyota',    'Camry',    'Blue'),
('XYZ5678', 2, 'Honda',     'Civic',    'White'),
('LMN1111', 3, 'Ford',      'Fusion',   'Black'),
('QRS2222', 4, 'Tesla',     'Model 3',  'Red'),
('TUV3333', 5, 'Nissan',    'Altima',   'Gray'),
('JKL4444', 6, 'Hyundai',   'Elantra',  'Silver'),
('MNO5555', 7, 'Chevrolet', 'Malibu',   'Blue'),
('PQR6666', 8, 'Kia',       'Forte',    'Green'),
('STU7777', 9, 'BMW',       'X3',       'Black'),
('VWX8888', 10,'Mazda',     'CX-5',     'White');

-- =========================
-- 6. PERMIT_TYPES (10)
-- =========================
INSERT INTO permit_types (type_name, allowed_zone, duration_days, allowed_times) VALUES
('Student Semester',      'student', 180, 'Mon-Fri 06:00-23:59'),
('Faculty Annual',        'faculty', 365, 'Anytime'),
('Visitor Daily',         'visitor', 1,   'Anytime'),
('ADA Annual',            'ada',     365, 'Anytime'),
('Admin Annual',          'admin',   365, 'Anytime'),
('Student Evening',       'student', 120, 'Mon-Fri 16:00-23:59'),
('Faculty Semester',      'faculty', 180, 'Anytime'),
('Visitor Weekly',        'visitor', 7,   'Anytime'),
('Research Staff Annual', 'faculty', 365, 'Anytime'),
('Contractor Temporary',  'admin',   30,  'Mon-Fri 07:00-19:00');

-- =========================
-- 7. PERMITS (10)
-- mix of active / expired / pending / revoked
-- =========================
INSERT INTO permits (user_id, vehicle_id, permit_type_id, start_date, end_date, status) VALUES
(1, 1, 1,  '2026-01-15', '2026-07-13', 'active'),
(3, 3, 1,  '2025-01-15', '2025-07-13', 'expired'),
(4, 4, 2,  '2026-01-01', '2026-12-31', 'active'),
(5, 5, 6,  '2026-02-01', '2026-05-31', 'active'),
(6, 6, 7,  '2025-01-01', '2025-06-30', 'expired'),
(8, 8, 1,  '2026-01-10', '2026-07-08', 'active'),
(9, 9, 5,  '2026-01-01', '2026-12-31', 'active'),
(2, 2, 3,  '2026-04-04', '2026-04-05', 'active'),
(7, 7, 8,  '2026-04-01', '2026-04-08', 'pending'),
(10,10, 3, '2026-04-03', '2026-04-04', 'revoked');

-- =========================
-- 8. PERMIT_HISTORY (10)
-- =========================
INSERT INTO permit_history (permit_id, status, start_date, end_date, updated_at) VALUES
(1, 'active',  '2026-01-15', '2026-07-13', '2026-01-15 08:00:00'),
(2, 'expired', '2025-01-15', '2025-07-13', '2025-07-14 08:00:00'),
(3, 'active',  '2026-01-01', '2026-12-31', '2026-01-01 09:00:00'),
(4, 'active',  '2026-02-01', '2026-05-31', '2026-02-01 10:00:00'),
(5, 'expired', '2025-01-01', '2025-06-30', '2025-07-01 09:30:00'),
(6, 'active',  '2026-01-10', '2026-07-08', '2026-01-10 11:00:00'),
(7, 'active',  '2026-01-01', '2026-12-31', '2026-01-01 07:45:00'),
(8, 'active',  '2026-04-04', '2026-04-05', '2026-04-04 06:30:00'),
(9, 'pending', '2026-04-01', '2026-04-08', '2026-04-01 12:00:00'),
(10,'revoked', '2026-04-03', '2026-04-04', '2026-04-03 14:15:00');

-- =========================
-- 9. LOTS (10)
-- =========================
INSERT INTO lots (lot_name, location, total_spots) VALUES
('Lot A',         'North Campus', 50),
('Lot B',         'South Campus', 40),
('Lot C',         'East Campus',  60),
('Lot D',         'West Campus',  35),
('Visitor Lot 1', 'Center Campus',20),
('Faculty Lot A', 'Admin Block',  25),
('Lot E',         'Library Side', 30),
('Lot F',         'Arena Side',   45),
('Lot G',         'Commons Side', 55),
('Lot H',         'Research Park',28);

-- =========================
-- 10. SPOTS (10)
-- =========================
INSERT INTO spots (lot_id, spot_number, zone_type, occupancy_status, max_vehicles, allowed_times) VALUES
(1,  1, 'student', 'free',      1, 'Mon-Fri 06:00-23:59'),
(1,  2, 'student', 'occupied',  1, 'Mon-Fri 06:00-23:59'),
(2,  1, 'faculty', 'free',      1, 'Anytime'),
(2,  2, 'faculty', 'occupied',  1, 'Anytime'),
(5,  1, 'visitor', 'reserved',  1, 'Anytime'),
(5,  2, 'visitor', 'free',      1, 'Anytime'),
(6,  1, 'faculty', 'occupied',  1, 'Anytime'),
(7,  1, 'student', 'free',      1, 'Mon-Fri 06:00-23:59'),
(8,  1, 'ada',     'free',      1, 'Anytime'),
(9,  1, 'admin',   'free',      1, 'Anytime');

-- =========================
-- 11. RESERVATIONS (10)
-- =========================
INSERT INTO reservations (user_id, vehicle_id, spot_id, start_time, end_time, status) VALUES
(2,  2, 5,  '2026-04-04 09:00:00', '2026-04-04 11:00:00', 'confirmed'),
(7,  7, 6,  '2026-04-04 10:00:00', '2026-04-04 12:00:00', 'pending'),
(10,10, 5,  '2026-04-04 12:00:00', '2026-04-04 13:00:00', 'confirmed'),
(2,  2, 6,  '2026-04-05 09:00:00', '2026-04-05 10:30:00', 'completed'),
(7,  7, 5,  '2026-04-05 11:00:00', '2026-04-05 12:00:00', 'cancelled'),
(10,10, 6,  '2026-04-06 08:00:00', '2026-04-06 09:00:00', 'confirmed'),
(2,  2, 5,  '2026-04-06 10:00:00', '2026-04-06 11:00:00', 'confirmed'),
(7,  7, 6,  '2026-04-06 12:00:00', '2026-04-06 13:00:00', 'completed'),
(10,10, 5,  '2026-04-07 14:00:00', '2026-04-07 15:00:00', 'pending'),
(2,  2, 6,  '2026-04-07 16:00:00', '2026-04-07 17:00:00', 'confirmed');

-- =========================
-- 12. SENSORS (10)
-- one sensor per spot
-- =========================
INSERT INTO sensors (spot_id, sensor_code) VALUES
(1,  'SNS-A001'),
(2,  'SNS-A002'),
(3,  'SNS-B001'),
(4,  'SNS-B002'),
(5,  'SNS-V001'),
(6,  'SNS-V002'),
(7,  'SNS-F001'),
(8,  'SNS-E001'),
(9,  'SNS-ADA1'),
(10, 'SNS-ADM1');

-- =========================
-- 13. SENSOR_EVENTS (10)
-- =========================
INSERT INTO sensor_events (sensor_id, vehicle_id, event_type, event_time) VALUES
(1, 1,  'arrival',   '2026-04-04 08:05:00'),
(2, 3,  'arrival',   '2026-04-04 08:10:00'),
(3, 4,  'arrival',   '2026-04-04 08:15:00'),
(4, 6,  'arrival',   '2026-04-04 08:20:00'),
(5, 2,  'arrival',   '2026-04-04 08:55:00'),
(6, 7,  'arrival',   '2026-04-04 09:50:00'),
(7, 3,  'arrival',   '2026-04-04 10:05:00'),
(8, 8,  'departure', '2026-04-04 10:15:00'),
(9, 9,  'arrival',   '2026-04-04 10:30:00'),
(10,10, 'departure', '2026-04-04 10:45:00');

-- =========================
-- 14. TICKETS (10)
-- mix of paid / unpaid / appealed / cancelled
-- =========================
INSERT INTO tickets (vehicle_id, spot_id, violation_type, fine_amount, status, issued_at) VALUES
(3, 7,  'Unauthorized Parking in Faculty Zone', 50.00, 'issued',    '2026-04-04 10:06:00'),
(5, 1,  'Expired Permit',                       30.00, 'paid',      '2026-04-03 11:00:00'),
(2, 5,  'Overstayed Visitor Reservation',      25.00, 'issued',    '2026-04-04 11:10:00'),
(8, 8,  'No Visible Permit',                   35.00, 'appealed',  '2026-04-02 09:20:00'),
(6, 4,  'Improper Parking',                    20.00, 'paid',      '2026-04-01 14:00:00'),
(1, 2,  'Blocking Access Lane',                40.00, 'issued',    '2026-04-03 15:30:00'),
(7, 6,  'Reservation Window Violation',        45.00, 'cancelled', '2026-04-04 12:30:00'),
(9, 9,  'ADA Zone Violation',                  75.00, 'issued',    '2026-04-04 10:35:00'),
(10,10, 'Admin Zone Violation',                60.00, 'issued',    '2026-04-04 10:50:00'),
(4, 3,  'Faculty Spot Misuse',                 55.00, 'paid',      '2026-04-02 08:45:00');

-- =========================
-- 15. TICKET_HISTORY (10)
-- =========================
INSERT INTO ticket_history (ticket_id, status, updated_at) VALUES
(1, 'issued',    '2026-04-04 10:06:00'),
(2, 'paid',      '2026-04-03 12:00:00'),
(3, 'issued',    '2026-04-04 11:10:00'),
(4, 'appealed',  '2026-04-02 10:00:00'),
(5, 'paid',      '2026-04-01 15:00:00'),
(6, 'issued',    '2026-04-03 15:30:00'),
(7, 'cancelled', '2026-04-04 13:00:00'),
(8, 'issued',    '2026-04-04 10:35:00'),
(9, 'issued',    '2026-04-04 10:50:00'),
(10,'paid',      '2026-04-02 09:30:00');

-- =========================
-- 16. PAYMENTS (10)
-- 5 for tickets, 5 for reservations
-- =========================
INSERT INTO payments (ticket_id, reservation_id, amount, payment_date, payment_status) VALUES
(2,  NULL, 30.00, '2026-04-03 12:00:00', 'completed'),
(5,  NULL, 20.00, '2026-04-01 15:00:00', 'completed'),
(10, NULL, 55.00, '2026-04-02 09:30:00', 'completed'),
(1,  NULL, 50.00, '2026-04-04 18:00:00', 'pending'),
(8,  NULL, 75.00, '2026-04-04 19:00:00', 'failed'),
(NULL, 1,  12.00, '2026-04-03 20:00:00', 'completed'),
(NULL, 2,  10.00, '2026-04-04 08:30:00', 'completed'),
(NULL, 3,  8.00,  '2026-04-04 11:30:00', 'completed'),
(NULL, 6,  9.00,  '2026-04-05 19:00:00', 'pending'),
(NULL, 10, 11.00, '2026-04-07 15:00:00', 'completed');