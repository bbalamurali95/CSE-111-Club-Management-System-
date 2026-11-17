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
-- ============================================================================

-- ============================================================================
-- MEMBER CONTRIBUTIONS SUMMARY
-- ============================================================================
-- SECTION 1: SIMPLE STATEMENTS
-- Statement 01: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 02: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 03: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 04: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 05: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 06: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 07: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 08: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 09: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 10: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%

-- SECTION 2: INTERMEDIATE STATEMENTS
-- Statement 11: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 12: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 13: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 14: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 15: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 16: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 17: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 18: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 19: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 20: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%

-- SECTION 3: COMPLEX STATEMENTS
-- Statement 21: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 22: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 23: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 24: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 25: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 26: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 27: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 28: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 29: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
-- Statement 30: Bhargav Balamurali: XX%, Justin Luis Guevarra: XX%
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
-- Statement 04: Broken
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 05:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 06:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 07:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 08:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 09:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 10:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ============================================================================
-- SECTION 2: INTERMEDIATE STATEMENTS (Roughly 10 Statements)
-- Focus: Multi-table inner joins, left outer joins, aggregations with GROUP BY
--        and HAVING, scalar subqueries, table aliasing, and conditional updates.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Statement 11:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 12:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 13:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 14:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 15:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 16:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 17:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 18:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 19:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 20:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ============================================================================
-- SECTION 3: COMPLEX STATEMTENTS
-- Focus: Correlated subqueries (EXISTS/NOT EXISTS), set operations
--        (UNION/INTERSECT/EXCEPT), Common Table Expressions (WITH / CTEs),
--        window functions (ROW_NUMBER, DENSE_RANK), VIEW creation/querying,
--        multi-condition triggers, and complex analytics.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Statement 21:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 22:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 23:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 24:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 25:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 26:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 27:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 28:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 29:
-- Explanation:
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- Statement 30:
-- Explanation:
-- ----------------------------------------------------------------------------