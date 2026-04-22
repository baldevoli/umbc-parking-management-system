
-- Q1. List all currently active permits
SELECT
    u.name AS user_name,
    r.role_name,
    v.license_plate,
    pt.type_name,
    pt.allowed_zone,
    p.start_date,
    p.end_date
FROM permits p
JOIN users u ON p.user_id = u.id
JOIN roles r ON u.role_id = r.id
JOIN vehicles v ON p.vehicle_id = v.id
JOIN permit_types pt ON p.permit_type_id = pt.id
WHERE p.status = 'active'
  AND CURRENT_DATE BETWEEN p.start_date AND p.end_date
ORDER BY u.name;

-- Q2. Count permits by permit type
SELECT
    pt.type_name,
    COUNT(p.id) AS permit_count
FROM permit_types pt
LEFT JOIN permits p ON pt.id = p.permit_type_id
GROUP BY pt.type_name
ORDER BY permit_count DESC;

-- Q3. Lot availability report
SELECT
    l.lot_name,
    COUNT(s.id) AS total_spots,
    COUNT(*) FILTER (WHERE s.occupancy_status = 'free') AS free_spots,
    COUNT(*) FILTER (WHERE s.occupancy_status = 'occupied') AS occupied_spots,
    COUNT(*) FILTER (WHERE s.occupancy_status = 'reserved') AS reserved_spots
FROM lots l
JOIN spots s ON l.id = s.lot_id
GROUP BY l.lot_name
ORDER BY l.lot_name;

-- Q4. Users with no active permits
SELECT
    u.id,
    u.name,
    u.email
FROM users u
WHERE u.id NOT IN (
    SELECT p.user_id
    FROM permits p
    WHERE p.status = 'active'
      AND CURRENT_DATE BETWEEN p.start_date AND p.end_date
)
ORDER BY u.name;

-- Q5. Vehicles parked in a zone without matching permit
SELECT
    v.license_plate,
    s.id AS spot_id,
    s.zone_type,
    pt.allowed_zone
FROM sensor_events se
JOIN sensors sn ON se.sensor_id = sn.id
JOIN spots s ON sn.spot_id = s.id
JOIN vehicles v ON se.vehicle_id = v.id
LEFT JOIN permits p
       ON p.vehicle_id = v.id
      AND p.status = 'active'
      AND CURRENT_DATE BETWEEN p.start_date AND p.end_date
LEFT JOIN permit_types pt
       ON p.permit_type_id = pt.id
WHERE se.event_type = 'arrival'
  AND (pt.allowed_zone IS NULL OR pt.allowed_zone <> s.zone_type)
ORDER BY v.license_plate;

-- Q6. Total issued ticket amount per user
SELECT
    u.name AS user_name,
    COUNT(t.id) AS issued_ticket_count,
    COALESCE(SUM(t.fine_amount), 0) AS total_due
FROM users u
JOIN vehicles v ON u.id = v.user_id
JOIN tickets t ON v.id = t.vehicle_id
WHERE t.status = 'issued'
GROUP BY u.name
ORDER BY total_due DESC;

-- Q7. Reservation report with lot and spot details
SELECT
    u.name AS visitor_name,
    v.license_plate,
    l.lot_name,
    s.spot_number,
    r.start_time,
    r.end_time,
    r.status
FROM reservations r
JOIN users u ON r.user_id = u.id
JOIN vehicles v ON r.vehicle_id = v.id
JOIN spots s ON r.spot_id = s.id
JOIN lots l ON s.lot_id = l.id
ORDER BY r.start_time DESC;

-- Q8. Expensive query: sensor events by lot and zone
SELECT
    l.lot_name,
    s.zone_type,
    COUNT(se.id) AS total_sensor_events
FROM sensor_events se
JOIN sensors sn ON se.sensor_id = sn.id
JOIN spots s ON sn.spot_id = s.id
JOIN lots l ON s.lot_id = l.id
GROUP BY l.lot_name, s.zone_type
ORDER BY total_sensor_events DESC;

-- Q9. Expensive query: vehicles with most violations
SELECT
    u.name AS owner_name,
    v.license_plate,
    COUNT(t.id) AS ticket_count,
    SUM(t.fine_amount) AS total_fines
FROM tickets t
JOIN vehicles v ON t.vehicle_id = v.id
JOIN users u ON v.user_id = u.id
GROUP BY u.name, v.license_plate
HAVING COUNT(t.id) > 0
ORDER BY ticket_count DESC, total_fines DESC;

-- Q10. Expensive query: most active spots by reservations + sensor events
WITH reservation_counts AS (
    SELECT
        spot_id,
        COUNT(*) AS reservation_total
    FROM reservations
    GROUP BY spot_id
),
sensor_counts AS (
    SELECT
        sn.spot_id,
        COUNT(*) AS sensor_total
    FROM sensor_events se
    JOIN sensors sn ON se.sensor_id = sn.id
    GROUP BY sn.spot_id
)
SELECT
    s.id AS spot_id,
    l.lot_name,
    s.spot_number,
    s.zone_type,
    COALESCE(rc.reservation_total, 0) AS reservation_total,
    COALESCE(sc.sensor_total, 0) AS sensor_total,
    COALESCE(rc.reservation_total, 0) + COALESCE(sc.sensor_total, 0) AS activity_score
FROM spots s
JOIN lots l ON s.lot_id = l.id
LEFT JOIN reservation_counts rc ON s.id = rc.spot_id
LEFT JOIN sensor_counts sc ON s.id = sc.spot_id
ORDER BY activity_score DESC, l.lot_name, s.spot_number;