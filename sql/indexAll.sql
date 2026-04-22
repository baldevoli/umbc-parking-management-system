
-- 1. Lookup vehicles quickly by license plate
CREATE INDEX IF NOT EXISTS idx_vehicles_license_plate
ON vehicles (license_plate);

-- 2. Composite index for active permit lookups by vehicle and status/date
-- Helps permit validation and violation checking
CREATE INDEX IF NOT EXISTS idx_permits_vehicle_status_dates
ON permits (vehicle_id, status, start_date, end_date);

-- 3. Helps queries and joins from spots to lot and zone reporting
CREATE INDEX IF NOT EXISTS idx_spots_lot_zone
ON spots (lot_id, zone_type);

-- 4. Helps sensor event lookups by sensor and event time
-- Useful for latest-arrival / latest-departure logic
CREATE INDEX IF NOT EXISTS idx_sensor_events_sensor_time
ON sensor_events (sensor_id, event_time DESC);

-- 5. Helps ticket searches by vehicle and status
CREATE INDEX IF NOT EXISTS idx_tickets_vehicle_status
ON tickets (vehicle_id, status);

-- 6. Helps reservation reporting and overlap checks by spot/time
CREATE INDEX IF NOT EXISTS idx_reservations_spot_time
ON reservations (spot_id, start_time, end_time);

-- 7. Helps sensors join quickly to spots
CREATE INDEX IF NOT EXISTS idx_sensors_spot_id
ON sensors (spot_id);