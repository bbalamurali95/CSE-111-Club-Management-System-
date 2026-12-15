-- ============================================================================
-- SAMPLE DATA GENERATION (SEED SCRIPT)
-- Clubs start with member_count = 0 so trg_AfterMembershipInsert computes
-- exact roster totals automatically as Membership rows are inserted.
-- ============================================================================

PRAGMA foreign_keys = ON;

-- 1. Insert Sample Students
INSERT INTO Students (student_id, student_name, grade_level, student_email, major) VALUES
(261479426, 'Bruce Wayne', 'Junior', 'bwayne@ucmerced.edu', 'CSE'),
(261479427, 'Optimus Prime', 'Senior', 'oprime@ucmerced.edu', 'ME'),
(261479428, 'Leon Kennedy', 'Senior', 'lkennedy@ucmerced.edu', 'BIO'),
(261479429, 'Mary Sue', 'Sophomore', 'msue@ucmerced.edu', 'ARTS'),
(261479430, 'David Martinez', 'Freshman', 'dmartinez@ucmerced.edu', 'CSE'),
(261479431, 'John Smith', 'Freshman', 'jsmith@ucmerced.edu', 'CE'),
(261479432, 'Jane Doe', 'Junior', 'jdoe@ucmerced.edu', 'BIO'),
(261479433, 'Elena Vance', 'Senior', 'evance@ucmerced.edu', 'CSE'),
(261479434, 'Marcus Chen', 'Sophomore', 'mchen@ucmerced.edu', 'CSE'),
(261479435, 'Sofia Alvarez', 'Junior', 'salvarez@ucmerced.edu', 'ME'),
(261479436, 'Priya Patel', 'Senior', 'ppatel@ucmerced.edu', 'ECON'),
(261479437, 'Daniel Kim', 'Junior', 'dkim@ucmerced.edu', 'MGMT'),
(261479438, 'Maya Lin', 'Sophomore', 'mlin@ucmerced.edu', 'CSE'),
(261479439, 'Carlos Rivera', 'Freshman', 'crivera@ucmerced.edu', 'ARTS'),
(261479440, 'Hannah Brooks', 'Junior', 'hbrooks@ucmerced.edu', 'CSE'),
(261479441, 'Noah Foster', 'Sophomore', 'nfoster@ucmerced.edu', 'PSY'),
(261479442, 'Aisha Khan', 'Freshman', 'akhan@ucmerced.edu', 'ME'),
(261479443, 'Lucas Wright', 'Senior', 'lwright@ucmerced.edu', 'EE'),
(261479444, 'Chloe Nguyen', 'Freshman', 'cnguyen@ucmerced.edu', 'BIO'),
(261479445, 'Ethan Morales', 'Sophomore', 'emorales@ucmerced.edu', 'CE');

-- 2. Insert Sample Clubs (member_count starts at 0; populated by trigger below)
INSERT INTO Clubs (club_id, meeting_days, club_name, club_advisor, club_room, member_count, description) VALUES
(1, 'Monday, Wednesday', 'Robotics Club', 'Dr. Smith', 'Arts & Computational Sciences Building - 120', 0, 'Building autonomous robots for competition.'),
(2, 'Tuesday, Thursday', 'Business Society', 'Prof. Johnson', 'Kolligian Library - 217', 0, 'Networking and business case studies.'),
(3, 'Friday', 'Game Development Club', 'Dr. Adams', 'Classroom and Office Building 2 - 130', 0, 'Designing and coding indie games.'),
(4, 'Friday', 'Fighting Game Club', 'Dr. Patel', 'Classroom and Office Building 1 - 116', 0, 'Playing competitive fighting games.'),
(5, 'Monday', 'Film Society', 'Prof. Davis', 'Kolligian Library - 217', 0, 'Screening and discussing classic films.'),
(6, 'Wednesday', 'Cybersecurity Club', 'Dr. Morales', 'Granite Pass - 135', 0, 'Capture-the-flag competitions and security workshops.');

-- 3. Insert Sample Memberships (28 rows -> counts: C1=7, C2=6, C3=4, C4=6, C5=3, C6=2)
INSERT INTO Membership (member_id, date_joined, club_position, club_id, student_id) VALUES
-- Robotics Club (Club 1: 7 members)
(1,  '2025-09-01 10:00:00', 'President', 1, 261479426),
(2,  '2025-09-05 11:30:00', 'Treasurer', 1, 261479427),
(7,  '2025-10-01 08:30:00', 'Member',    1, 261479431),
(8,  '2025-10-03 14:15:00', 'Secretary', 1, 261479432),
(9,  '2025-10-04 12:00:00', 'Member',    1, 261479433),
(10, '2025-10-06 15:10:00', 'Member',    1, 261479434),
(11, '2025-10-08 16:00:00', 'Member',    1, 261479435),
-- Business Society (Club 2: 6 members; John Smith overlaps with Club 1 for EXCEPT)
(3,  '2025-09-10 14:00:00', 'Member',    2, 261479428),
(6,  '2025-09-25 13:20:00', 'Secretary', 2, 261479430),
(12, '2025-09-02 09:30:00', 'President', 2, 261479436),
(13, '2025-09-08 11:00:00', 'Treasurer', 2, 261479437),
(14, '2025-10-09 10:45:00', 'Member',    2, 261479438),
(15, '2025-10-12 13:00:00', 'Member',    2, 261479431),
-- Game Development Club (Club 3: 4 members; Bruce Wayne is President of two clubs)
(4,  '2025-09-15 09:15:00', 'President', 3, 261479426),
(16, '2025-09-18 14:30:00', 'Treasurer', 3, 261479432),
(17, '2025-10-02 16:20:00', 'Member',    3, 261479434),
(18, '2025-10-14 17:00:00', 'Member',    3, 261479440),
-- Fighting Game Club (Club 4: 6 members; ties Club 2 for DENSE_RANK)
(5,  '2025-09-20 16:45:00', 'Member',    4, 261479429),
(19, '2025-09-03 18:00:00', 'President', 4, 261479435),
(20, '2025-09-12 17:30:00', 'Treasurer', 4, 261479438),
(21, '2025-09-22 15:45:00', 'Secretary', 4, 261479441),
(22, '2025-10-15 19:00:00', 'Member',    4, 261479442),
(23, '2025-10-18 18:15:00', 'Member',    4, 261479443),
-- Film Society (Club 5: 3 members)
(24, '2025-09-07 15:00:00', 'President', 5, 261479429),
(25, '2025-09-19 16:00:00', 'Treasurer', 5, 261479439),
(26, '2025-10-11 14:30:00', 'Member',    5, 261479441),
-- Cybersecurity Club (Club 6: 2 members)
(27, '2025-09-04 13:00:00', 'President', 6, 261479433),
(28, '2025-09-16 14:00:00', 'Secretary', 6, 261479440);

-- 4. Insert Sample Funding (Club 6 intentionally has $0 until an officer logs funding)
INSERT INTO Funding (funding_id, funding_date, funding_type, amount_raised, club_id) VALUES
(1,  '2025-10-15', 'Bake Sale',       250.00,  1),
(2,  '2025-11-01', 'ASUCM Grant',    1000.00,  1),
(3,  '2025-10-20', 'Alumni Donation', 500.00,  2),
(4,  '2025-11-10', 'Merch Sales',     150.00,  3),
(5,  '2025-11-15', 'ASUCM Grant',     800.00,  4),
(6,  '2026-01-20', 'Sponsor Grant',   300.00,  1),
(7,  '2026-01-25', 'Career Mixer',    450.00,  2),
(8,  '2026-01-28', 'ASUCM Grant',     600.00,  3),
(9,  '2026-02-01', 'Tournament Entry',350.00,  4),
(10, '2026-02-05', 'Ticket Sales',    200.00,  5);

-- 5. Insert Sample Venues (Venue 107 has 0 events so you can test clean DELETE vs RESTRICT)
INSERT INTO Venue (venue_id, address, capacity) VALUES
(101, 'Kolligian Library - 355', 40),
(102, 'Classroom and Office Building 1 - 120', 150),
(103, 'Granite Pass - 160', 80),
(104, 'Conference Center Ballroom', 300),
(105, 'Student Union Pavilion', 120),
(106, 'Classroom and Office Building 2 - 110', 100),
(107, 'Arts & Computational Sciences Building - 120', 60);

-- 6. Insert Sample Events (No seed date/venue conflicts; Event 10 is 38/40 near capacity)
INSERT INTO Events (event_id, event_date, attendee_count, event_cost, club_id, venue_id, funding_id, description) VALUES
(1,  '2026-02-10',  35,  50.00, 1, 101, 1,    'Robotics club research and coffee'),
(2,  '2026-02-15', 120, 150.00, 2, 102, 3,    'Practice speeches for club members in an official setting'),
(3,  '2026-03-01',  25,   0.00, 3, 101, 4,    'Spring Game Jam'),
(4,  '2026-03-15', 200, 100.00, 4, 104, 5,    'Fighting game tournament with cash prize'),
(5,  '2026-04-05',   0,   0.00, 1, 103, NULL, 'Robotics club general meeting'),
(6,  '2026-04-10',  90, 150.00, 3, 102, 8,    'Game Jam Showcase and snacks'),
(7,  '2026-04-18',  55, 120.00, 1, 103, 2,    'Autonomous Rover Prototype Demo'),
(8,  '2026-04-22',  85, 200.00, 2, 105, 7,    'Spring Business Networking Night'),
(9,  '2026-04-25',  95,  75.00, 4, 106, 9,    'Regional Bracket Qualifier'),
(10, '2026-04-28',  38,  40.00, 5, 101, 10,   'Classic Sci-Fi Screening and Q&A');

-- 7. Insert Sample Equipment (Club 1 has 4+ items for HAVING >= 3; item 21 is unassigned)
INSERT INTO Equipment (equipment_id, location, equipment_cost, purchase_date, equipment_status, club_id, description) VALUES
(10, 'Terrace Center',                               350.00, '2024-01-15', 'Available', 1,    'Yellow Cart'),
(11, 'Mariposa',                                     150.00, '2024-05-20', 'In Use',    1,    'Lounge TV'),
(12, 'Granite Pass - 135',                            80.00, '2025-02-10', 'Damaged',   1,    'Projector'),
(13, 'Tennis Court',                                 120.00, '2024-11-05', 'Available', 2,    'Black Tennis Racket'),
(14, 'Multi-Cultural Center',                        500.00, '2025-08-15', 'Available', 3,    'Catan Board Game'),
(15, 'Admin Building - 205',                         200.00, '2023-09-30', 'Damaged',   3,    'Rolling Chair'),
(16, 'Arts & Computational Sciences Building - 120',  75.00, '2025-12-01', 'Available', 1,    'Microphone'),
(17, 'Classroom and Office Building 1 - 116',        420.00, '2025-01-18', 'Available', 4,    'Arcade Fight Stick Set'),
(18, 'Classroom and Office Building 1 - 116',        280.00, '2025-03-10', 'In Use',    4,    'Low-Latency Tournament Monitor'),
(19, 'Kolligian Library - 217',                      310.00, '2024-09-12', 'Available', 5,    'Portable Surround Speaker'),
(20, 'Granite Pass - 135',                           260.00, '2025-10-05', 'Available', 6,    'Raspberry Pi CTF Lab Kit'),
(21, 'Student Union Pavilion',                       140.00, '2024-06-14', 'Available', NULL, 'Folding Check-In Table');

-- 8. Insert Sample EventEquipment Reservations (M:N between Events and Equipment)
INSERT INTO EventEquipment (event_id, equipment_id) VALUES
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