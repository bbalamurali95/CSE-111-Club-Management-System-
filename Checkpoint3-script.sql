-- ============================================================================
-- CSE 111 Fall 2026: Project Checkpoint 3 SQL Script
-- Project: UC Merced Club Management System
-- Authors: Justin Luis Guevarra, Bhargav Balamurali
--
-- Summary of Database & SQL Updates Since Checkpoint 2:
--   1. Normalized grade_level by moving it from Membership to Students.
--   2. Removed venue_cost from Venue (on-campus venues are free).
--   3. Added EventEquipment(event_id, equipment_id) M:N junction table
--      (bringing the schema to 8 tables and 2 M:N relationships).
--   4. Added UNIQUE(club_id, student_id) on Membership and CHECK constraints
--      on numeric columns (member_count, amount_raised, capacity,
--      attendee_count, event_cost, equipment_cost).
--   5. Added parameterized application queries for Officer Login, cost-hidden
--      member views, M:N EventEquipment conflict checks, and club-scoped reports.
-- ============================================================================

PRAGMA foreign_keys = ON;

-- ============================================================================
-- SECTION 1: UPDATED CHECKPOINT 3 SCHEMA (DDL), INDEXES, VIEW, AND TRIGGERS
-- ============================================================================

CREATE TABLE IF NOT EXISTS Students (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(250) NOT NULL,
    student_email VARCHAR(100) NOT NULL,
    grade_level VARCHAR(10) NOT NULL,
    major VARCHAR(5)
);

CREATE TABLE IF NOT EXISTS Clubs (
    club_id INTEGER PRIMARY KEY,
    meeting_days TEXT,
    club_name VARCHAR(100),
    club_advisor VARCHAR(100),
    club_room VARCHAR(100),
    member_count DECIMAL(3) NOT NULL CHECK (member_count >= 0),
    description TEXT
);

CREATE TABLE IF NOT EXISTS Membership (
    member_id INTEGER PRIMARY KEY,
    date_joined DATETIME DEFAULT CURRENT_TIMESTAMP,
    club_position VARCHAR(10) NOT NULL,
    club_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    UNIQUE (club_id, student_id),
    FOREIGN KEY (club_id) REFERENCES Clubs(club_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES Students(student_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Funding (
    funding_id INTEGER PRIMARY KEY,
    funding_date DATE NOT NULL,
    funding_type VARCHAR(100) NOT NULL,
    amount_raised DECIMAL(10,2) NOT NULL CHECK (amount_raised > 0),
    club_id INTEGER NOT NULL,
    FOREIGN KEY (club_id) REFERENCES Clubs(club_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Venue (
    venue_id INTEGER PRIMARY KEY,
    address VARCHAR(500) NOT NULL,
    capacity INTEGER NOT NULL CHECK (capacity > 0)
);

CREATE TABLE IF NOT EXISTS Events (
    event_id INTEGER PRIMARY KEY,
    event_date DATE NOT NULL,
    attendee_count INTEGER NOT NULL CHECK (attendee_count >= 0),
    event_cost DECIMAL(10,2) NOT NULL CHECK (event_cost >= 0),
    club_id INTEGER NOT NULL,
    venue_id INTEGER NOT NULL,
    funding_id INTEGER,
    description TEXT,
    FOREIGN KEY (club_id) REFERENCES Clubs(club_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (venue_id) REFERENCES Venue(venue_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (funding_id) REFERENCES Funding(funding_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Equipment (
    equipment_id INTEGER PRIMARY KEY,
    location VARCHAR(250) NOT NULL,
    equipment_cost DECIMAL(8, 2) NOT NULL CHECK (equipment_cost >= 0),
    purchase_date DATE NOT NULL,
    equipment_status VARCHAR(250) NOT NULL,
    club_id INTEGER,
    description TEXT,
    FOREIGN KEY (club_id) REFERENCES Clubs(club_id) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS EventEquipment (
    event_id INTEGER NOT NULL,
    equipment_id INTEGER NOT NULL,
    PRIMARY KEY (event_id, equipment_id),
    FOREIGN KEY (event_id) REFERENCES Events(event_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (equipment_id) REFERENCES Equipment(equipment_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_events_club ON Events(club_id);
CREATE INDEX IF NOT EXISTS idx_equipment_club ON Equipment(club_id);

CREATE VIEW IF NOT EXISTS View_EventDashboard AS
SELECT E.event_id, E.event_date, C.club_name, V.address AS location,
       E.attendee_count, E.event_cost
FROM Events E
JOIN Clubs C ON E.club_id = C.club_id
JOIN Venue V ON E.venue_id = V.venue_id;

CREATE TRIGGER IF NOT EXISTS trg_AfterMembershipInsert
AFTER INSERT ON Membership
FOR EACH ROW
BEGIN
    UPDATE Clubs
    SET member_count = member_count + 1
    WHERE club_id = NEW.club_id;
END;

CREATE TRIGGER IF NOT EXISTS trg_AfterMembershipDelete
AFTER DELETE ON Membership
FOR EACH ROW
BEGIN
    UPDATE Clubs
    SET member_count = member_count - 1
    WHERE club_id = OLD.club_id;
END;

-- ============================================================================
-- SECTION 2: NEW SEED DATA ADDED FOR EventEquipment (M:N RESERVATIONS)
-- ============================================================================

INSERT OR IGNORE INTO EventEquipment (event_id, equipment_id) VALUES
(1,  10),
(1,  16),
(2,  13),
(3,  14),
(4,  17),
(4,  18),
(6,  14),
(7,  10),
(9,  17),
(10, 19);

-- ============================================================================
-- SECTION 3: NEW & MODIFIED CHECKPOINT 3 APPLICATION QUERIES
-- (In app.py / member_ops.py / officer_ops.py, literal values below are bound
--  dynamically using SQLite '?' placeholders.)
-- ============================================================================

-- 1. Member Portal: Browse Club Directory ranked by popularity (hides club_id)
SELECT DENSE_RANK() OVER (ORDER BY member_count DESC) AS rank,
       club_name, meeting_days, club_room, club_advisor,
       member_count, description
FROM Clubs
WHERE club_name LIKE '%'
ORDER BY member_count DESC, club_name ASC;

-- 2. Member Portal: View Scheduled Events Dashboard (event_cost hidden from members)
SELECT event_id, event_date, club_name, location, attendee_count
FROM View_EventDashboard
WHERE event_date >= '2026-01-01'
ORDER BY event_date ASC;

-- 3. Member Portal: View Student Memberships (updated for Students.grade_level)
SELECT S.student_name, S.grade_level, C.club_name,
       M.club_position, M.date_joined
FROM Students S
JOIN Membership M ON S.student_id = M.student_id
JOIN Clubs C ON M.club_id = C.club_id
WHERE S.student_id = 261479426
ORDER BY M.date_joined DESC;

-- 4. Officer Portal: Officer Login & Per-Club Access Control
SELECT S.student_name, C.club_id, C.club_name, M.club_position
FROM Students S
JOIN Membership M ON S.student_id = M.student_id
JOIN Clubs C ON M.club_id = C.club_id
WHERE S.student_id = 261479426
  AND LOWER(S.student_email) = LOWER('bwayne@ucmerced.edu')
  AND LOWER(M.club_position) != 'member'
ORDER BY C.club_id ASC;

-- 5. Officer Portal: Same-Day Venue Availability Check (cost-free on-campus venues)
SELECT V.venue_id, V.address, V.capacity,
       CASE
           WHEN EXISTS (
               SELECT 1 FROM Events E
               WHERE E.venue_id = V.venue_id AND E.event_date = '2026-02-10'
           ) THEN 'BOOKED'
           ELSE 'AVAILABLE'
       END AS status_on_date
FROM Venue V
ORDER BY V.venue_id ASC;

-- 6. Officer Portal: Same-Day M:N Equipment Availability Check via EventEquipment
SELECT EQ.equipment_id, EQ.description, EQ.location, EQ.equipment_status,
       CASE
           WHEN LOWER(EQ.equipment_status) = 'damaged' THEN 'UNAVAILABLE (Damaged)'
           WHEN EXISTS (
               SELECT 1
               FROM EventEquipment EE
               JOIN Events E ON EE.event_id = E.event_id
               WHERE EE.equipment_id = EQ.equipment_id
                 AND E.event_date = '2026-02-10'
           ) THEN 'RESERVED ON DATE'
           ELSE 'AVAILABLE'
       END AS date_status
FROM Equipment EQ
WHERE EQ.club_id = 1
ORDER BY EQ.equipment_id ASC;

-- 7. Officer Reports: Club-Scoped Event Cost Dashboard (uses View_EventDashboard)
SELECT event_id, event_date, club_name, location, attendee_count,
       printf('$%.2f', event_cost) AS event_cost
FROM View_EventDashboard
WHERE club_name = 'Robotics Club'
  AND event_cost >= 0.00
ORDER BY event_cost DESC, event_date ASC;

-- 8. Officer Reports: Campus Funding Benchmark (CTE comparing raised, spent, net)
WITH ClubFunding AS (
    SELECT C.club_id,
           C.club_name,
           COALESCE(SUM(F.amount_raised), 0.0) AS total_raised
    FROM Clubs C
    LEFT JOIN Funding F ON C.club_id = F.club_id
    GROUP BY C.club_id, C.club_name
),
ClubSpending AS (
    SELECT club_id,
           COALESCE(SUM(event_cost), 0.0) AS total_spent
    FROM Events
    GROUP BY club_id
),
CampusAvg AS (
    SELECT AVG(total_raised) AS avg_raised
    FROM ClubFunding
)
SELECT CF.club_name,
       printf('$%.2f', CF.total_raised) AS total_raised,
       printf('$%.2f', COALESCE(CS.total_spent, 0.0)) AS total_spent,
       printf('$%.2f', CF.total_raised - COALESCE(CS.total_spent, 0.0)) AS net_balance,
       CASE
           WHEN CF.total_raised > CA.avg_raised THEN 'Above Campus Avg'
           ELSE 'At / Below Avg'
       END AS benchmark_status
FROM ClubFunding CF
LEFT JOIN ClubSpending CS ON CF.club_id = CS.club_id
CROSS JOIN CampusAvg CA
ORDER BY CF.total_raised DESC;

-- 9. Officer Reports: Club Equipment Asset Valuation & EventEquipment Schedule
SELECT location,
       COUNT(equipment_id) AS items_stored,
       printf('$%.2f', ROUND(SUM(equipment_cost), 2)) AS total_asset_value
FROM Equipment
WHERE club_id = 1
GROUP BY location
ORDER BY SUM(equipment_cost) DESC, location ASC;

SELECT E.event_id, E.event_date, E.description AS event_description,
       EQ.equipment_id, EQ.description AS reserved_equipment
FROM EventEquipment EE
JOIN Events E ON EE.event_id = E.event_id
JOIN Equipment EQ ON EE.equipment_id = EQ.equipment_id
WHERE E.club_id = 1
ORDER BY E.event_date ASC, EQ.equipment_id ASC;

-- 10. Officer Reports: Unaffiliated Students (LEFT JOIN ... IS NULL)
SELECT S.student_id, S.student_name, S.grade_level, S.major, S.student_email
FROM Students S
LEFT JOIN Membership M ON S.student_id = M.student_id
WHERE M.member_id IS NULL
ORDER BY S.student_name ASC;

-- ============================================================================
-- SECTION 4: TRANSACTIONAL DML DEMONSTRATION (SAFE ROLLBACK TEST)
-- Demonstrates updated Membership INSERT/DELETE (firing member_count triggers)
-- and atomic Event + EventEquipment reservation workflow.
-- ============================================================================

BEGIN TRANSACTION;

-- 11. Join a Club (grade_level omitted from Membership; fires trg_AfterMembershipInsert)
INSERT INTO Membership (club_position, club_id, student_id)
VALUES ('Member', 1, 261479428);

-- Verify trigger updated Robotics Club member_count
SELECT club_name, member_count FROM Clubs WHERE club_id = 1;

-- 12. Leave a Club (fires trg_AfterMembershipDelete)
DELETE FROM Membership
WHERE club_id = 1 AND student_id = 261479428;

-- 13. Transactional Event Creation + M:N EventEquipment Reservation
INSERT INTO Events (event_date, attendee_count, event_cost, club_id, venue_id, funding_id, description)
VALUES ('2026-05-01', 25, 45.00, 1, 101, NULL, 'End-of-Semester Robot Showcase');

INSERT INTO EventEquipment (event_id, equipment_id)
VALUES (last_insert_rowid(), 10);

UPDATE Equipment
SET equipment_status = 'In Use'
WHERE equipment_id = 10;

-- Roll back demo writes so Checkpoint3-dbase.sqlite3 stays in its clean seed state
ROLLBACK;