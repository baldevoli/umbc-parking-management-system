-- Needed for exclusion constraint on reservations
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- 1. ROLES
CREATE TABLE roles (
    id          SERIAL PRIMARY KEY,
    role_name   VARCHAR(50) NOT NULL UNIQUE
);

-- 2. PERMISSIONS
CREATE TABLE permissions (
    id               SERIAL PRIMARY KEY,
    permission_name  VARCHAR(100) NOT NULL UNIQUE
);

-- 3. ROLES_PERMISSIONS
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

-- 4. USERS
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

-- 5. VEHICLES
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

-- 6. PERMIT_TYPES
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

-- 7. PERMITS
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

-- 8. PERMIT_HISTORY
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

-- 9. LOTS
CREATE TABLE lots (
    id           SERIAL PRIMARY KEY,
    lot_name      VARCHAR(50) NOT NULL UNIQUE,
    location      VARCHAR(100) NOT NULL,
    total_spots   INT NOT NULL,
    CONSTRAINT chk_lots_total_spots
        CHECK (total_spots > 0)
);

-- 10. SPOTS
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

-- 11. RESERVATIONS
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
DROP CONSTRAINT IF EXISTS ex_reservations_no_overlap;

ALTER TABLE reservations
ADD CONSTRAINT ex_reservations_no_overlap
EXCLUDE USING gist (
    spot_id WITH =,
    tsrange(start_time, end_time, '[)') WITH &&
);
-- 12. SENSORS
CREATE TABLE sensors (
    id           SERIAL PRIMARY KEY,
    spot_id      INT NOT NULL UNIQUE,
    sensor_code  VARCHAR(50) NOT NULL UNIQUE,
    CONSTRAINT fk_sensors_spot
        FOREIGN KEY (spot_id) REFERENCES spots(id)
        ON DELETE CASCADE
);

-- 13. SENSOR_EVENTS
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

-- 14. TICKETS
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

-- 15. TICKET_HISTORY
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

-- 16. PAYMENTS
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

CREATE OR REPLACE FUNCTION issue_permit(
    p_user_id INT,
    p_vehicle_id INT,
    p_permit_type_id INT,
    p_start_date DATE,
    p_end_date DATE
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_role_name      VARCHAR(50);
    v_allowed_zone   VARCHAR(20);
    v_vehicle_owner  INT;
    v_overlap_count  INT;
BEGIN
    -- Check user and role
    SELECT r.role_name
    INTO v_role_name
    FROM users u
    JOIN roles r ON u.role_id = r.id
    WHERE u.id = p_user_id;

    IF v_role_name IS NULL THEN
        RAISE EXCEPTION 'User % does not exist.', p_user_id;
    END IF;

    -- Check vehicle ownership
    SELECT user_id
    INTO v_vehicle_owner
    FROM vehicles
    WHERE id = p_vehicle_id;

    IF v_vehicle_owner IS NULL THEN
        RAISE EXCEPTION 'Vehicle % does not exist.', p_vehicle_id;
    END IF;

    IF v_vehicle_owner <> p_user_id THEN
        RAISE EXCEPTION 'Vehicle % does not belong to user %.', p_vehicle_id, p_user_id;
    END IF;

    -- Check permit type
    SELECT allowed_zone
    INTO v_allowed_zone
    FROM permit_types
    WHERE id = p_permit_type_id;

    IF v_allowed_zone IS NULL THEN
        RAISE EXCEPTION 'Permit type % does not exist.', p_permit_type_id;
    END IF;

    -- Check dates
    IF p_end_date < p_start_date THEN
        RAISE EXCEPTION 'End date must be on or after start date.';
    END IF;

    -- Eligibility rules
    IF LOWER(v_role_name) = 'student' AND v_allowed_zone <> 'student' THEN
        RAISE EXCEPTION 'Student can only receive a student permit.';
    ELSIF LOWER(v_role_name) = 'faculty' AND v_allowed_zone <> 'faculty' THEN
        RAISE EXCEPTION 'Faculty can only receive a faculty permit.';
    ELSIF LOWER(v_role_name) = 'visitor' AND v_allowed_zone <> 'visitor' THEN
        RAISE EXCEPTION 'Visitor can only receive a visitor permit.';
    ELSIF LOWER(v_role_name) = 'admin' AND v_allowed_zone <> 'admin' THEN
        RAISE EXCEPTION 'Admin can only receive an admin permit.';
    END IF;

    -- Prevent overlapping active/pending permits for same vehicle
    SELECT COUNT(*)
    INTO v_overlap_count
    FROM permits
    WHERE vehicle_id = p_vehicle_id
      AND permit_type_id = p_permit_type_id
      AND status IN ('active', 'pending')
      AND daterange(start_date, end_date, '[]') && daterange(p_start_date, p_end_date, '[]');

    IF v_overlap_count > 0 THEN
        RAISE EXCEPTION 'Overlapping permit already exists for vehicle %.', p_vehicle_id;
    END IF;

    -- Insert permit
    INSERT INTO permits (
        user_id,
        vehicle_id,
        permit_type_id,
        start_date,
        end_date,
        status
    )
    VALUES (
        p_user_id,
        p_vehicle_id,
        p_permit_type_id,
        p_start_date,
        p_end_date,
        'active'
    );

    RAISE NOTICE 'Permit issued successfully.';
END;
$$;


-- ---------------------------------------------------------
-- 2. Trigger function: update spot occupancy from sensor event
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_update_spot_occupancy()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_spot_id INT;
BEGIN
    SELECT spot_id
    INTO v_spot_id
    FROM sensors
    WHERE id = NEW.sensor_id;

    IF v_spot_id IS NULL THEN
        RAISE EXCEPTION 'No spot found for sensor %.', NEW.sensor_id;
    END IF;

    IF NEW.event_type = 'arrival' THEN
        UPDATE spots
        SET occupancy_status = 'occupied'
        WHERE id = v_spot_id;
    ELSIF NEW.event_type = 'departure' THEN
        UPDATE spots
        SET occupancy_status = 'free'
        WHERE id = v_spot_id;
    ELSE
        RAISE EXCEPTION 'Invalid event_type: %', NEW.event_type;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_sensor_events_update_spot ON sensor_events;

CREATE TRIGGER trg_sensor_events_update_spot
AFTER INSERT ON sensor_events
FOR EACH ROW
EXECUTE FUNCTION fn_update_spot_occupancy();


-- ---------------------------------------------------------
-- 3. Stored Procedure: auto-ticketing
-- Creates tickets for occupied spots where vehicle has no
-- matching active permit for that spot zone
-- ---------------------------------------------------------
CREATE OR REPLACE PROCEDURE auto_ticket_violations()
LANGUAGE plpgsql
AS $$
DECLARE
    rec RECORD;
    v_ticket_count INT;
BEGIN
    FOR rec IN
        WITH latest_arrivals AS (
            SELECT DISTINCT ON (s.spot_id)
                   s.spot_id,
                   se.vehicle_id,
                   se.event_time
            FROM sensor_events se
            JOIN sensors s
              ON se.sensor_id = s.id
            WHERE se.event_type = 'arrival'
            ORDER BY s.spot_id, se.event_time DESC
        )
        SELECT
            la.spot_id,
            la.vehicle_id,
            la.event_time,
            sp.zone_type
        FROM latest_arrivals la
        JOIN spots sp
          ON la.spot_id = sp.id
        WHERE sp.occupancy_status = 'occupied'
    LOOP
        -- Avoid duplicate ticket for same vehicle/spot on same day
        SELECT COUNT(*)
        INTO v_ticket_count
        FROM tickets t
        WHERE t.vehicle_id = rec.vehicle_id
          AND t.spot_id = rec.spot_id
          AND DATE(t.issued_at) = CURRENT_DATE
          AND t.status = 'issued';

        IF v_ticket_count > 0 THEN
            CONTINUE;
        END IF;

        -- If no matching active permit exists, issue ticket
        IF NOT EXISTS (
            SELECT 1
            FROM permits p
            JOIN permit_types pt
              ON p.permit_type_id = pt.id
            WHERE p.vehicle_id = rec.vehicle_id
              AND p.status = 'active'
              AND CURRENT_DATE BETWEEN p.start_date AND p.end_date
              AND pt.allowed_zone = rec.zone_type
        ) THEN
            INSERT INTO tickets (
                vehicle_id,
                spot_id,
                violation_type,
                fine_amount,
                status,
                issued_at
            )
            VALUES (
                rec.vehicle_id,
                rec.spot_id,
                'Unauthorized Parking in Restricted Zone',
                50.00,
                'issued',
                CURRENT_TIMESTAMP
            );
        END IF;
    END LOOP;
END;
$$;


-- ---------------------------------------------------------
-- 4. Views
-- ---------------------------------------------------------
DROP VIEW IF EXISTS current_active_permits;
CREATE VIEW current_active_permits AS
SELECT
    p.id AS permit_id,
    u.name AS user_name,
    r.role_name,
    v.license_plate,
    pt.type_name,
    pt.allowed_zone,
    p.start_date,
    p.end_date,
    p.status
FROM permits p
JOIN users u ON p.user_id = u.id
JOIN roles r ON u.role_id = r.id
JOIN vehicles v ON p.vehicle_id = v.id
JOIN permit_types pt ON p.permit_type_id = pt.id
WHERE p.status = 'active'
  AND CURRENT_DATE BETWEEN p.start_date AND p.end_date;

DROP VIEW IF EXISTS current_lot_availability;
CREATE VIEW current_lot_availability AS
SELECT
    l.id AS lot_id,
    l.lot_name,
    l.location,
    COUNT(s.id) AS total_spots,
    COUNT(*) FILTER (WHERE s.occupancy_status = 'free') AS free_spots,
    COUNT(*) FILTER (WHERE s.occupancy_status = 'occupied') AS occupied_spots,
    COUNT(*) FILTER (WHERE s.occupancy_status = 'reserved') AS reserved_spots,
    COUNT(*) FILTER (WHERE s.occupancy_status = 'out_of_service') AS out_of_service_spots
FROM lots l
JOIN spots s ON l.id = s.lot_id
GROUP BY l.id, l.lot_name, l.location;

DROP VIEW IF EXISTS open_ticket_summary;
CREATE VIEW open_ticket_summary AS
SELECT
    u.id AS user_id,
    u.name AS user_name,
    v.license_plate,
    COUNT(t.id) AS open_ticket_count,
    COALESCE(SUM(t.fine_amount), 0) AS total_due
FROM tickets t
JOIN vehicles v ON t.vehicle_id = v.id
JOIN users u ON v.user_id = u.id
WHERE t.status = 'issued'
GROUP BY u.id, u.name, v.license_plate;