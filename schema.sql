DROP VIEW IF EXISTS View_EventDashboard;
DROP TRIGGER IF EXISTS trg_AfterMembershipInsert;
DROP TRIGGER IF EXISTS trg_AfterMembershipDelete;

DROP TABLE IF EXISTS EventEquipment;
DROP TABLE IF EXISTS Events;
DROP TABLE IF EXISTS Equipment;
DROP TABLE IF EXISTS Funding;
DROP TABLE IF EXISTS Membership;
DROP TABLE IF EXISTS Venue;
DROP TABLE IF EXISTS Clubs;
DROP TABLE IF EXISTS Students;

CREATE TABLE Students (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(250) NOT NULL,
    student_email VARCHAR(100) NOT NULL,
    grade_level VARCHAR(10) NOT NULL,
    major VARCHAR(5)
);

CREATE TABLE Clubs(
    club_id INTEGER PRIMARY KEY,
    meeting_days TEXT,
    club_name VARCHAR(100),
    club_advisor VARCHAR(100),
    club_room VARCHAR(100),
    member_count DECIMAL(3) NOT NULL CHECK (member_count >= 0),
    description TEXT
);

CREATE TABLE Membership(
    member_id INTEGER PRIMARY KEY,
    date_joined DATETIME DEFAULT CURRENT_TIMESTAMP,
    club_position VARCHAR(10) NOT NULL,
    club_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    UNIQUE (club_id, student_id),
    FOREIGN KEY (club_id) REFERENCES Clubs(club_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES Students(student_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE Funding(
    funding_id INTEGER PRIMARY KEY,
    funding_date DATE NOT NULL,
    funding_type VARCHAR(100) NOT NULL,
    amount_raised DECIMAL(10,2) NOT NULL CHECK (amount_raised > 0),
    club_id INTEGER NOT NULL,
    FOREIGN KEY (club_id) REFERENCES Clubs(club_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE Venue(
    venue_id INTEGER PRIMARY KEY,
    address VARCHAR(500) NOT NULL,
    capacity INTEGER NOT NULL CHECK (capacity > 0)
);

CREATE TABLE Events(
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

CREATE TABLE Equipment(
    equipment_id INTEGER PRIMARY KEY,
    location VARCHAR(250) NOT NULL,
    equipment_cost DECIMAL(8, 2) NOT NULL CHECK (equipment_cost >= 0),
    purchase_date DATE NOT NULL,
    equipment_status VARCHAR(250) NOT NULL,
    club_id INTEGER,
    description TEXT,
    FOREIGN KEY (club_id) REFERENCES Clubs(club_id) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE EventEquipment(
    event_id INTEGER NOT NULL,
    equipment_id INTEGER NOT NULL,
    PRIMARY KEY (event_id, equipment_id),
    FOREIGN KEY (event_id) REFERENCES Events(event_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (equipment_id) REFERENCES Equipment(equipment_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE INDEX idx_events_club ON Events(club_id);
CREATE INDEX idx_equipment_club ON Equipment(club_id);

CREATE VIEW View_EventDashboard AS
SELECT E.event_id, E.event_date, C.club_name, V.address AS location,
       E.attendee_count, E.event_cost
FROM Events E
JOIN Clubs C ON E.club_id = C.club_id
JOIN Venue V ON E.venue_id = V.venue_id;

CREATE TRIGGER trg_AfterMembershipInsert
AFTER INSERT ON Membership
FOR EACH ROW
BEGIN
    UPDATE Clubs
    SET member_count = member_count + 1
    WHERE club_id = NEW.club_id;
END;

CREATE TRIGGER trg_AfterMembershipDelete
AFTER DELETE ON Membership
FOR EACH ROW
BEGIN
    UPDATE Clubs
    SET member_count = member_count - 1
    WHERE club_id = OLD.club_id;
END;