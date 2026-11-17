-- ============================================================================
-- CSE 111 Fall 2026: Project Checkpoint 2 Script
-- Project Title: Club Management System
-- Team Members: Bhargav Balamurali, Justin Luis Guevarra
-- File: Checkpoint2-script.sql
-- ============================================================================

-- ============================================================================
-- SCHEMA MODIFICATIONS SINCE CHECKPOINT 1
-- ============================================================================
-- Modifications:
-- 1. Fixed Syntax Errors: Added missing commas, corrected FOREIGN KEY syntax.
-- 2. Performance Indexes Added: Added secondary indexes on Events(club_id) and
--    Equipment(club_id) to optimize join and filtering performance. 
-- 3. New Column in Events: Added description attribute to Events.
-- 4. New Column in Equipment: Added description attribute to Equipment.
-- ============================================================================

-- ============================================================================
-- MEMBER CONTRIBUTIONS SUMMARY
-- ============================================================================
-- SECTION 1: SIMPLE STATEMENTS
-- Statement 01: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 02: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 03: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 04: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 05: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 06: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 07: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 08: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 09: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 10: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%

-- SECTION 2: INTERMEDIATE STATEMENTS
-- Statement 11: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 12: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 13: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 14: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 15: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 16: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 17: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 18: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 19: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 20: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%

-- SECTION 3: COMPLEX STATEMENTS
-- Statement 21: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 22: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 23: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 24: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 25: Bhargav Balamurali: 100%, Justin Luis Guevarra: 0%
-- Statement 26: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 27: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 28: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 29: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- Statement 30: Bhargav Balamurali: 0%, Justin Luis Guevarra: 100%
-- ============================================================================

PRAGMA foreign_keys = ON;

.headers on
.mode column

-- ============================================================================
-- SECTION 1: SIMPLE STATEMENTS
-- Focus: Single-table projections/filters, simple inserts/updates/deletes,
--        basic sorting, simple aggregate functions, and pattern matching.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Statement 01: Computer Science Students Directory
-- Explanation: Retrieve the student ID, name, and email for all students who
--              are majoring in Computer Science and Engineering (CSE)
-- ----------------------------------------------------------------------------
SELECT student_id, student_name, student_email
FROM Students
WHERE major = 'CSE'
ORDER BY student_name ASC;

-- ----------------------------------------------------------------------------
-- Statement 02: Large Capacity Venues
-- Explanation: Find the address and rental costs of all venues that can
--              accomodate 100 or more attendees.
-- ----------------------------------------------------------------------------
SELECT address, venue_cost, capacity
FROM Venue
WHERE capacity >= 100
ORDER BY capacity DESC;

-- ----------------------------------------------------------------------------
-- Statement 03: Distinct Funding Categories
-- Explanation: List all unique funding types currently in the Funding table
--              to verify budget allocation.
-- ----------------------------------------------------------------------------
SELECT DISTINCT funding_type
FROM Funding;

-- ----------------------------------------------------------------------------
-- Statement 04: Broken Equipment Search
-- Explanation: Find all club equipment pieces currently marked as 'Damaged' 
-- ----------------------------------------------------------------------------
SELECT equipment_id, location, equipment_status
FROM Equipment
WHERE equipment_status = 'Damaged';

-- ----------------------------------------------------------------------------
-- Statement 05: Aggregate Event Details
-- Explanation: Compute the total number of events held, the overall attendance, 
--              and the average cost of running an event across all clubs.
-- ----------------------------------------------------------------------------
SELECT COUNT(*) AS total_events_hosted, SUM(attendee_count) AS total_attendance, ROUND(AVG(event_cost), 2) AS average_event_cost
FROM Events;

-- ----------------------------------------------------------------------------
-- Statement 06: Insert New Venue
-- Explanation: Insert a newly available campus lecture hall into the Venue 
--              registry with its standard hourly cost and capacity.
-- ----------------------------------------------------------------------------
INSERT INTO Venue (venue_id, address, venue_cost, capacity)
VALUES (106, 'Classroom and Office Building 2 - 110', 150.00, 100.00);

-- ----------------------------------------------------------------------------
-- Statement 07: Insert New Student Profile
-- Explanation: Record a new transfer student into the Students registry 
--              before they register for their first club.
-- ----------------------------------------------------------------------------
INSERT INTO Students (student_id, student_name, student_email, major)
VALUES (261479432, 'Jane Doe', 'jdoe@ucmerced.edu', 'BIO');

-- ----------------------------------------------------------------------------
-- Statement 08: Update Equipment Status
-- Explanation: Mark a specific piece of equipment as 'Available' and update 
--              its current location after being returned.
-- ----------------------------------------------------------------------------
UPDATE Equipment
SET equipment_status = 'Available', location = 'Glacier Point - 120'
WHERE equipment_id = 12;

-- ----------------------------------------------------------------------------
-- Statement 09: Update Club Meeting Rooms
-- Explanation: Move all clubs currently meeting in Kolligian Library - 217 to 
--              Kolligian Library - 216.
-- ----------------------------------------------------------------------------
UPDATE Clubs
SET club_room = 'Kolligian Library - 216'
WHERE club_room = 'Kolligian Library - 217';

-- ----------------------------------------------------------------------------
-- Statement 10: Delete Cancelled Low-Attendance Events
-- Explanation: Remove placeholder events that have an attendee count of 0 
--              and incurred no event cost.
-- ----------------------------------------------------------------------------
DELETE FROM Events
WHERE attendee_count = 0 AND event_cost = 0.00;

-- ============================================================================
-- SECTION 2: INTERMEDIATE STATEMENTS
-- Focus: Multi-table inner joins, left outer joins, aggregations with GROUP BY
--        and HAVING, scalar subqueries, table aliasing, and conditional updates.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Statement 11: Student Club Roles (2-Table Inner Join)
-- Explanation: Retrieve student names alongside the specific grade level 
--              and leadership position they hold in their respective clubs.
-- ----------------------------------------------------------------------------
SELECT S.student_name, S.major, M.club_position, M.grade_level
FROM Students S
JOIN Membership M ON S.student_id = M.student_id
ORDER BY M.club_position, S.student_name;

-- ----------------------------------------------------------------------------
-- Statement 12: Comprehensive Event Details (Multi-Table Join)
-- Explanation: List all scheduled events, showing the hosting club's name, 
--              the venue address, and the event date.
-- ----------------------------------------------------------------------------
SELECT C.club_name, E.event_date, V.address AS event_location, E.attendee_count
FROM Events E
JOIN Clubs C ON E.club_id = C.club_id
JOIN Venue V ON E.venue_id = V.venue_id
ORDER BY E.event_date DESC;

-- ----------------------------------------------------------------------------
-- Statement 13: Funding Raised per Club
-- Explanation: Summarize the total amount of money raised by each club 
--              based on their recorded funding campaigns.
-- ----------------------------------------------------------------------------
SELECT C.club_id, C.club_name, COUNT(F.funding_id) AS total_campaigns, SUM(F.amount_raised) AS total_funds_raised
FROM Clubs C
JOIN Funding F ON C.club_id = F.club_id
GROUP BY C.club_id, C.club_name;

-- ----------------------------------------------------------------------------
-- Statement 14: Equipment-Heavy Clubs (GROUP BY & HAVING)
-- Explanation: Identify clubs that manage at least 3 distinct pieces of 
--              equipment and calculate their total equipment value.
-- ----------------------------------------------------------------------------
SELECT C.club_id, C.club_name, COUNT(EQ.equipment_id) AS equipment_count, SUM(EQ.equipment_cost) AS total_inventory_value
FROM Clubs C
JOIN Equipment EQ ON C.club_id = EQ.club_id
GROUP BY C.club_id, C.club_name
HAVING COUNT(EQ.equipment_id) >= 3;

-- ----------------------------------------------------------------------------
-- Statement 15: Venue Utilization Rates
-- Explanation: Count how many distinct events each venue has hosted, 
--              filtering for venues used strictly more than once.
-- ----------------------------------------------------------------------------
SELECT V.venue_id, V.address, COUNT(E.event_id) AS times_booked
FROM Venue V
JOIN Events E ON V.venue_id = E.venue_id
GROUP BY V.venue_id, V.address
HAVING COUNT(E.event_id) > 1;

-- ----------------------------------------------------------------------------
-- Statement 16: Students Not in Any Club (LEFT OUTER JOIN)
-- Explanation: Identify students registered in the database who have not yet 
--              joined any clubs by using a left outer join filtering for NULLs.
-- ----------------------------------------------------------------------------
SELECT S.student_id, S.student_name, S.student_email
FROM Students S
LEFT JOIN Membership M ON S.student_id = M.student_id
WHERE M.club_id IS NULL;

-- ----------------------------------------------------------------------------
-- Statement 17: Events Exceeding Average Costs (Scalar Subquery)
-- Explanation: Find all events where the event cost is strictly higher than 
--              the overall average cost of all events in the system.
-- ----------------------------------------------------------------------------
SELECT event_id, event_date, event_cost, attendee_count
FROM Events
WHERE event_cost > (
    SELECT AVG(event_cost) 
    FROM Events
);

-- ----------------------------------------------------------------------------
-- Statement 18: Total Equipment Asset Valuation per Location
-- Explanation: Calculate the total inventory asset valuation (cost) 
--              grouped by physical storage location.
-- ----------------------------------------------------------------------------
SELECT location, COUNT(equipment_id) AS items_stored, ROUND(SUM(equipment_cost), 2) AS total_location_value
FROM Equipment
GROUP BY location
ORDER BY total_location_value DESC;

-- ----------------------------------------------------------------------------
-- Statement 19: Club Roster Sizes (LEFT OUTER JOIN)
-- Explanation: Determine how many members are actually recorded in the 
--              Membership table per club, including clubs with 0 members.
-- ----------------------------------------------------------------------------
SELECT C.club_id, C.club_name, COUNT(M.member_id) AS computed_roster_size
FROM Clubs C
LEFT JOIN Membership M ON C.club_id = M.club_id
GROUP BY C.club_id, C.club_name;

-- ----------------------------------------------------------------------------
-- Statement 20: Reduce Capacity of Overbooked Venues (Subquery Update)
-- Explanation: Automatically reduce the capacity by 10 for any venue that 
--              costs more than $500 to rent per event.
-- ----------------------------------------------------------------------------
UPDATE Venue
SET capacity = capacity - 10
WHERE venue_cost > 500.00;

-- ============================================================================
-- SECTION 3: COMPLEX STATEMTENTS
-- Focus: Correlated subqueries (EXISTS/NOT EXISTS), set operations
--        (UNION/INTERSECT/EXCEPT), Common Table Expressions (WITH / CTEs),
--        window functions (ROW_NUMBER, DENSE_RANK), VIEW creation/querying,
--        multi-condition triggers, and complex analytics.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Statement 21 Correlated Subquery with EXISTS
-- Explanation: Find students who hold a 'President' position in at least 
--              one club using a correlated EXISTS subquery.
-- ----------------------------------------------------------------------------
SELECT S.student_id, S.student_name, S.major
FROM Students S
WHERE EXISTS (
    SELECT 1
    FROM Membership M
    WHERE M.student_id = S.student_id
      AND M.club_position = 'President'
);

-- ----------------------------------------------------------------------------
-- Statement 22: Set Difference (EXCEPT)
-- Explanation: Find the IDs and names of students who are members of Club 1 
--              but are NOT members of Club 2 using the EXCEPT operator.
-- ----------------------------------------------------------------------------
SELECT S.student_id, S.student_name
FROM Students S
JOIN Membership M ON S.student_id = M.student_id
WHERE M.club_id = 1
EXCEPT
SELECT S.student_id, S.student_name
FROM Students S
JOIN Membership M ON S.student_id = M.student_id
WHERE M.club_id = 2;

-- ----------------------------------------------------------------------------
-- Statement 23: Set Intersection (INTERSECT)
-- Explanation: Find venues that have been utilized by both Club 3 AND Club 2 
--              for their events.
-- ----------------------------------------------------------------------------
SELECT V.venue_id, V.address
FROM Venue V
JOIN Events E ON V.venue_id = E.venue_id
WHERE E.club_id = 3
INTERSECT
SELECT V.venue_id, V.address
FROM Venue V
JOIN Events E ON V.venue_id = E.venue_id
WHERE E.club_id = 2;

-- ----------------------------------------------------------------------------
-- Statement 24: Set Union (UNION ALL) for Directory
-- Explanation: Build a consolidated communications directory combining all 
--              student emails and club advisor names.
-- ----------------------------------------------------------------------------
SELECT student_name AS contact_name, student_email AS contact_info, 'STUDENT MEMBER' AS role
FROM Students
UNION ALL
SELECT club_advisor AS contact_name, club_room AS contact_info, 'FACULTY ADVISOR' AS role
FROM Clubs
ORDER BY role, contact_name ASC;

-- ----------------------------------------------------------------------------
-- Statement 25: Common Table Expression (CTE) for Financial Analysis
-- Explanation: Calculate total funds raised using a CTE, then list clubs 
--              that raised more than the overall campus average.
-- ----------------------------------------------------------------------------
WITH CampusFunding AS (
    SELECT C.club_id, C.club_name, COALESCE(SUM(F.amount_raised), 0) AS total_raised
    FROM Clubs C
    LEFT JOIN Funding F ON C.club_id = F.club_id
    GROUP BY C.club_id, C.club_name
)
SELECT club_name, total_raised
FROM CampusFunding
WHERE total_raised > (SELECT AVG(total_raised) FROM CampusFunding)
ORDER BY total_raised DESC;

-- ----------------------------------------------------------------------------
-- Statement 26: Window Function (RANK) for Popular Clubs
-- Explanation: Rank clubs by their official member count using the DENSE_RANK() 
--              window function.
-- ----------------------------------------------------------------------------
SELECT club_id, club_name, member_count, DENSE_RANK() OVER (ORDER BY member_count DESC) AS popularity_rank
FROM Clubs;

-- ----------------------------------------------------------------------------
-- Statement 27: DDL View Creation for Event Dashboard
-- Explanation: Create an administrative view joining events, clubs, and venues 
--              to expose a clean dashboard of all scheduled activities.
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS View_EventDashboard;

CREATE VIEW View_EventDashboard AS
SELECT E.event_id, E.event_date, C.club_name, V.address AS location, E.attendee_count, E.event_cost
FROM Events E
JOIN Clubs C ON E.club_id = C.club_id
JOIN Venue V ON E.venue_id = V.venue_id;

-- ----------------------------------------------------------------------------
-- Statement 28: Query Against Event Dashboard View
-- Explanation: Query the newly created View_EventDashboard to retrieve all 
--              activities that cost more than $100 to run.
-- ----------------------------------------------------------------------------
SELECT event_date, club_name, location, event_cost
FROM View_EventDashboard
WHERE event_cost > 100.00
ORDER BY event_date ASC;

-- ----------------------------------------------------------------------------
-- Statement 29: Automated Membership Increment Trigger
-- Explanation: Create a trigger that automatically increments the member_count 
--              in the Clubs table whenever a new Membership row is inserted.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_AfterMembershipInsert;

CREATE TRIGGER trg_AfterMembershipInsert
AFTER INSERT ON Membership
FOR EACH ROW
BEGIN
    UPDATE Clubs
    SET member_count = member_count + 1
    WHERE club_id = NEW.club_id;
END;

-- ----------------------------------------------------------------------------
-- Statement 30: Automated Membership Decrement Trigger
-- Explanation: Create a trigger that decrements the member_count in the Clubs 
--              table when a student leaves a club (Membership deletion).
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_AfterMembershipDelete;

CREATE TRIGGER trg_AfterMembershipDelete
AFTER DELETE ON Membership
FOR EACH ROW
BEGIN
    UPDATE Clubs
    SET member_count = member_count - 1
    WHERE club_id = OLD.club_id;
END;