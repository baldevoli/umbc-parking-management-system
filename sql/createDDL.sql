-- Needed for exclusion constraint on reservations
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- =========================
-- 1. ROLES
-- =========================
CREATE TABLE roles (
    id          SERIAL PRIMARY KEY,
    role_name   VARCHAR(50) NOT NULL UNIQUE
);

-- =========================
-- 2. PERMISSIONS
-- =========================
CREATE TABLE permissions (
    id               SERIAL PRIMARY KEY,
    permission_name  VARCHAR(100) NOT NULL UNIQUE
);

-- =========================
-- 3. ROLES_PERMISSIONS
-- =========================
CREATE TABLE roles_permissions (
    role_id        INT NOT NULL,
    permission_id  INT NOT NULL,
    PRIMARY KEY (role_id, permission_id),
    CONSTRAINT fk_roles_permissions_role
        FOREIGN KEY (role_id) REFERENCES roles(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_roles_permissions_permission
        FOREIGN KEY (permission_id) REFERENCES permissions(id)
        ON DELETE CASCADE
);

-- =========================
-- 4. USERS
-- =========================
CREATE TABLE users (
    id           SERIAL PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    role_id      INT NOT NULL,
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_role
        FOREIGN KEY (role_id) REFERENCES roles(id),
    CONSTRAINT chk_users_email
        CHECK (position('@' in email) > 1)
);

-- =========================
-- 5. VEHICLES
-- =========================
CREATE TABLE vehicles (
    id             SERIAL PRIMARY KEY,
    license_plate  VARCHAR(20) NOT NULL UNIQUE,
    user_id        INT NOT NULL,
    make           VARCHAR(50) NOT NULL,
    model          VARCHAR(50) NOT NULL,
    color          VARCHAR(30) NOT NULL,
    CONSTRAINT fk_vehicles_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE
);

-- =========================
-- 6. PERMIT_TYPES
-- =========================
CREATE TABLE permit_types (
    id             SERIAL PRIMARY KEY,
    type_name      VARCHAR(50) NOT NULL UNIQUE,
    allowed_zone   VARCHAR(20) NOT NULL,
    duration_days  INT NOT NULL,
    allowed_times  VARCHAR(100),
    CONSTRAINT chk_permit_types_zone
        CHECK (allowed_zone IN ('student', 'faculty', 'visitor', 'ada', 'admin')),
    CONSTRAINT chk_permit_types_duration
        CHECK (duration_days > 0)
);

-- =========================
-- 7. PERMITS
-- =========================
CREATE TABLE permits (
    id              SERIAL PRIMARY KEY,
    user_id         INT NOT NULL,
    vehicle_id      INT NOT NULL,
    permit_type_id  INT NOT NULL,
    start_date      DATE NOT NULL,
    end_date        DATE NOT NULL,
    status          VARCHAR(20) NOT NULL,
    CONSTRAINT fk_permits_user
        FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_permits_vehicle
        FOREIGN KEY (vehicle_id) REFERENCES vehicles(id),
    CONSTRAINT fk_permits_permit_type
        FOREIGN KEY (permit_type_id) REFERENCES permit_types(id),
    CONSTRAINT chk_permits_dates
        CHECK (end_date >= start_date),
    CONSTRAINT chk_permits_status
        CHECK (status IN ('active', 'expired', 'revoked', 'pending'))
);

-- =========================
-- 8. PERMIT_HISTORY
-- =========================
CREATE TABLE permit_history (
    id          SERIAL PRIMARY KEY,
    permit_id    INT NOT NULL,
    status       VARCHAR(20) NOT NULL,
    start_date   DATE NOT NULL,
    end_date     DATE NOT NULL,
    updated_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_permit_history_permit
        FOREIGN KEY (permit_id) REFERENCES permits(id)
        ON DELETE CASCADE,
    CONSTRAINT chk_permit_history_status
        CHECK (status IN ('active', 'expired', 'revoked', 'pending')),
    CONSTRAINT chk_permit_history_dates
        CHECK (end_date >= start_date)
);

-- =========================
-- 9. LOTS
-- =========================
CREATE TABLE lots (
    id           SERIAL PRIMARY KEY,
    lot_name      VARCHAR(50) NOT NULL UNIQUE,
    location      VARCHAR(100) NOT NULL,
    total_spots   INT NOT NULL,
    CONSTRAINT chk_lots_total_spots
        CHECK (total_spots > 0)
);

-- =========================
-- 10. SPOTS
-- =========================
CREATE TABLE spots (
    id                 SERIAL PRIMARY KEY,
    lot_id             INT NOT NULL,
    spot_number        INT NOT NULL,
    zone_type          VARCHAR(20) NOT NULL,
    occupancy_status   VARCHAR(20) NOT NULL DEFAULT 'free',
    max_vehicles       INT NOT NULL DEFAULT 1,
    allowed_times      VARCHAR(100),
    CONSTRAINT fk_spots_lot
        FOREIGN KEY (lot_id) REFERENCES lots(id)
        ON DELETE CASCADE,
    CONSTRAINT uq_spots_lot_spot
        UNIQUE (lot_id, spot_number),
    CONSTRAINT chk_spots_zone_type
        CHECK (zone_type IN ('student', 'faculty', 'visitor', 'ada', 'admin')),
    CONSTRAINT chk_spots_occupancy_status
        CHECK (occupancy_status IN ('free', 'occupied', 'reserved', 'out_of_service')),
    CONSTRAINT chk_spots_max_vehicles
        CHECK (max_vehicles > 0)
);

-- =========================
-- 11. RESERVATIONS
-- =========================
CREATE TABLE reservations (
    id             SERIAL PRIMARY KEY,
    user_id        INT NOT NULL,
    vehicle_id     INT NOT NULL,
    spot_id        INT NOT NULL,
    start_time     TIMESTAMP NOT NULL,
    end_time       TIMESTAMP NOT NULL,
    status         VARCHAR(20) NOT NULL,
    CONSTRAINT fk_reservations_user
        FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_reservations_vehicle
        FOREIGN KEY (vehicle_id) REFERENCES vehicles(id),
    CONSTRAINT fk_reservations_spot
        FOREIGN KEY (spot_id) REFERENCES spots(id),
    CONSTRAINT chk_reservations_time
        CHECK (end_time > start_time),
    CONSTRAINT chk_reservations_status
        CHECK (status IN ('pending', 'confirmed', 'cancelled', 'completed'))
);

-- Prevent overlapping reservations for the same spot
ALTER TABLE reservations
ADD CONSTRAINT ex_reservations_no_overlap
EXCLUDE USING gist (
    spot_id WITH =,
    tstzrange(start_time, end_time, '[)') WITH &&
);

-- =========================
-- 12. SENSORS
-- =========================
CREATE TABLE sensors (
    id           SERIAL PRIMARY KEY,
    spot_id      INT NOT NULL UNIQUE,
    sensor_code  VARCHAR(50) NOT NULL UNIQUE,
    CONSTRAINT fk_sensors_spot
        FOREIGN KEY (spot_id) REFERENCES spots(id)
        ON DELETE CASCADE
);

-- =========================
-- 13. SENSOR_EVENTS
-- =========================
CREATE TABLE sensor_events (
    id           SERIAL PRIMARY KEY,
    sensor_id    INT NOT NULL,
    vehicle_id   INT NOT NULL,
    event_type   VARCHAR(20) NOT NULL,
    event_time   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sensor_events_sensor
        FOREIGN KEY (sensor_id) REFERENCES sensors(id),
    CONSTRAINT fk_sensor_events_vehicle
        FOREIGN KEY (vehicle_id) REFERENCES vehicles(id),
    CONSTRAINT chk_sensor_events_type
        CHECK (event_type IN ('arrival', 'departure'))
);

-- =========================
-- 14. TICKETS
-- =========================
CREATE TABLE tickets (
    id              SERIAL PRIMARY KEY,
    vehicle_id      INT NOT NULL,
    spot_id         INT NOT NULL,
    violation_type  VARCHAR(100) NOT NULL,
    fine_amount     NUMERIC(8,2) NOT NULL,
    status          VARCHAR(20) NOT NULL,
    issued_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_tickets_vehicle
        FOREIGN KEY (vehicle_id) REFERENCES vehicles(id),
    CONSTRAINT fk_tickets_spot
        FOREIGN KEY (spot_id) REFERENCES spots(id),
    CONSTRAINT chk_tickets_fine_amount
        CHECK (fine_amount >= 0),
    CONSTRAINT chk_tickets_status
        CHECK (status IN ('issued', 'paid', 'appealed', 'cancelled'))
);

-- =========================
-- 15. TICKET_HISTORY
-- =========================
CREATE TABLE ticket_history (
    id          SERIAL PRIMARY KEY,
    ticket_id    INT NOT NULL,
    status       VARCHAR(20) NOT NULL,
    updated_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ticket_history_ticket
        FOREIGN KEY (ticket_id) REFERENCES tickets(id)
        ON DELETE CASCADE,
    CONSTRAINT chk_ticket_history_status
        CHECK (status IN ('issued', 'paid', 'appealed', 'cancelled'))
);

-- =========================
-- 16. PAYMENTS
-- =========================
CREATE TABLE payments (
    id               SERIAL PRIMARY KEY,
    ticket_id        INT,
    reservation_id   INT,
    amount           NUMERIC(8,2) NOT NULL,
    payment_date     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_status   VARCHAR(20) NOT NULL,
    CONSTRAINT fk_payments_ticket
        FOREIGN KEY (ticket_id) REFERENCES tickets(id),
    CONSTRAINT fk_payments_reservation
        FOREIGN KEY (reservation_id) REFERENCES reservations(id),
    CONSTRAINT chk_payments_amount
        CHECK (amount > 0),
    CONSTRAINT chk_payments_status
        CHECK (payment_status IN ('pending', 'completed', 'failed', 'refunded')),
    CONSTRAINT chk_payments_reference
        CHECK (
            (ticket_id IS NOT NULL AND reservation_id IS NULL)
            OR
            (ticket_id IS NULL AND reservation_id IS NOT NULL)
        )
);