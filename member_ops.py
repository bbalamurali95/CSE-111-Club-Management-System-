"""
member_ops.py
Interactive Club Member operations for the UC Merced Club Management System.
Covers club browsing, member-facing View_EventDashboard filtering, membership
enrollment/removal (with silent trigger-backed member_count updates), and
capacity-checked event RSVPs.
"""

from sqlite3 import Error
from db import (
    pause,
    print_table,
    prompt_int,
    prompt_non_empty,
)


def browse_clubs(conn):
    """Browse or search clubs ranked by official member_count using DENSE_RANK()."""
    print("\n--- BROWSE CLUB DIRECTORY ---")
    keyword = input(
        "Filter by name, meeting day, or description (leave blank for all): "
    ).strip()

    sql = """
        SELECT
            DENSE_RANK() OVER (ORDER BY member_count DESC) AS rank,
            club_name,
            meeting_days,
            club_room,
            club_advisor,
            member_count,
            description
        FROM Clubs
        WHERE (? = ''
               OR club_name LIKE ?
               OR meeting_days LIKE ?
               OR description LIKE ?)
        ORDER BY member_count DESC, club_name ASC
    """
    pattern = f"%{keyword}%"

    try:
        cur = conn.cursor()
        cur.execute(sql, (keyword, pattern, pattern, pattern))
        rows = cur.fetchall()
        print_table(
            [
                "Rank",
                "Club Name",
                "Meeting Days",
                "Room",
                "Advisor",
                "Members",
                "Description",
            ],
            rows,
            "No clubs matched your filter.",
        )
    except Error as e:
        print(f"\n  Database error: {e}\n")


def view_events_dashboard(conn):
    """Query View_EventDashboard for members (hiding internal event hosting costs)."""
    print("\n--- UPCOMING CLUB EVENTS (View_EventDashboard) ---")
    club_filter = input("Filter by club name (leave blank for all): ").strip()
    start_date = input(
        "Events on or after date YYYY-MM-DD (leave blank for all): "
    ).strip()
    location_filter = input(
        "Filter by venue/building name (leave blank for all): "
    ).strip()

    conditions = []
    params = []

    if club_filter:
        conditions.append("club_name LIKE ?")
        params.append(f"%{club_filter}%")
    if start_date:
        conditions.append("event_date >= ?")
        params.append(start_date)
    if location_filter:
        conditions.append("location LIKE ?")
        params.append(f"%{location_filter}%")

    where_clause = f"WHERE {' AND '.join(conditions)}" if conditions else ""
    sql = f"""
        SELECT event_id, event_date, club_name, location, attendee_count
        FROM View_EventDashboard
        {where_clause}
        ORDER BY event_date ASC
    """

    try:
        cur = conn.cursor()
        cur.execute(sql, params)
        rows = cur.fetchall()
        print_table(
            ["Event ID", "Date", "Hosting Club", "Location", "Attendees"],
            rows,
            "No events matched those criteria.",
        )
    except Error as e:
        print(f"\n  Database error: {e}\n")


def view_my_memberships(conn):
    """Display all clubs a given student belongs to."""
    print("\n--- MY CLUB MEMBERSHIPS ---")
    student_id = prompt_int("Enter your Student ID: ", min_val=1)

    sql = """
        SELECT S.student_name, S.grade_level, C.club_name,
               M.club_position, M.date_joined
        FROM Students S
        JOIN Membership M ON S.student_id = M.student_id
        JOIN Clubs C ON M.club_id = C.club_id
        WHERE S.student_id = ?
        ORDER BY M.date_joined DESC
    """

    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT student_name FROM Students WHERE student_id = ?", (student_id,)
        )
        student = cur.fetchone()
        if not student:
            print(f"\n  No student found with ID {student_id}.\n")
            return

        cur.execute(sql, (student_id,))
        rows = cur.fetchall()
        print_table(
            ["Student", "Grade", "Club Name", "Position", "Date Joined"],
            rows,
            f"{student[0]} is not currently enrolled in any clubs.",
        )
    except Error as e:
        print(f"\n  Database error: {e}\n")


def _ensure_student_exists(conn, student_id):
    """Look up a student; optionally register them if they are not in Students."""
    cur = conn.cursor()
    cur.execute(
        """
        SELECT student_name, grade_level, student_email, major
        FROM Students
        WHERE student_id = ?
        """,
        (student_id,),
    )
    existing = cur.fetchone()
    if existing:
        print(f"  Welcome back, {existing[0]} ({existing[1]}, {existing[3]}).")
        return True

    print(f"  Student ID {student_id} is not registered yet.")
    create = input("  Create a new student profile now? (y/n): ").strip().lower()
    if create != "y":
        return False

    name = prompt_non_empty("  Full Name: ")
    grade_level = prompt_non_empty(
        "  Grade Level (Freshman / Sophomore / Junior / Senior): "
    )[:10]
    email = prompt_non_empty("  UC Merced Email: ")
    major = prompt_non_empty("  Major Code (e.g., CSE, BIO, ME, CE): ").upper()[:5]

    cur.execute(
        """
        INSERT INTO Students (student_id, student_name, grade_level, student_email, major)
        VALUES (?, ?, ?, ?, ?)
        """,
        (student_id, name, grade_level, email, major),
    )
    conn.commit()
    print(f"  Registered student {name} (ID: {student_id}).")
    return True


def join_club(conn):
    """Enroll a student in a club (member_count increments automatically via trigger)."""
    print("\n--- JOIN A CLUB ---")
    student_id = prompt_int("Enter your Student ID: ", min_val=1)

    try:
        if not _ensure_student_exists(conn, student_id):
            return

        cur = conn.cursor()
        cur.execute(
            """
            SELECT club_id, club_name, meeting_days, member_count
            FROM Clubs
            ORDER BY club_id ASC
            """
        )
        print_table(
            ["Club ID", "Club Name", "Meeting Days", "Current Members"],
            cur.fetchall(),
        )

        club_id = prompt_int("Enter the Club ID you want to join: ", min_val=1)
        cur.execute("SELECT club_name FROM Clubs WHERE club_id = ?", (club_id,))
        club = cur.fetchone()
        if not club:
            print(f"\n  Club ID {club_id} does not exist.\n")
            return

        # Prevent duplicate enrollment in the same club
        cur.execute(
            "SELECT 1 FROM Membership WHERE student_id = ? AND club_id = ?",
            (student_id, club_id),
        )
        if cur.fetchone():
            print(f"\n  You are already a member of {club[0]}.\n")
            return

        cur.execute(
            """
            INSERT INTO Membership (club_position, club_id, student_id)
            VALUES ('Member', ?, ?)
            """,
            (club_id, student_id),
        )
        conn.commit()

        cur.execute("SELECT member_count FROM Clubs WHERE club_id = ?", (club_id,))
        updated_count = cur.fetchone()[0]
        print(f"\n  Successfully joined {club[0]}! (Total members: {updated_count})\n")
    except Error as e:
        conn.rollback()
        print(f"\n  Could not complete registration: {e}\n")


def leave_club(conn):
    """Remove a student's club membership (member_count decrements automatically via trigger)."""
    print("\n--- LEAVE A CLUB ---")
    student_id = prompt_int("Enter your Student ID: ", min_val=1)

    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT C.club_id, C.club_name, M.club_position, C.member_count
            FROM Membership M
            JOIN Clubs C ON M.club_id = C.club_id
            WHERE M.student_id = ?
            ORDER BY C.club_id ASC
            """,
            (student_id,),
        )
        memberships = cur.fetchall()
        if not memberships:
            print(f"\n  No active club memberships found for Student ID {student_id}.\n")
            return

        print_table(
            ["Club ID", "Club Name", "Your Position", "Current Members"],
            memberships,
        )

        club_id = prompt_int("Enter the Club ID to leave: ", min_val=1)
        cur.execute("SELECT club_name FROM Clubs WHERE club_id = ?", (club_id,))
        club = cur.fetchone()
        if not club:
            print(f"\n  Club ID {club_id} does not exist.\n")
            return

        cur.execute(
            "DELETE FROM Membership WHERE student_id = ? AND club_id = ?",
            (student_id, club_id),
        )
        if cur.rowcount == 0:
            print(f"\n  Student ID {student_id} is not a member of {club[0]}.\n")
            return

        conn.commit()

        cur.execute("SELECT member_count FROM Clubs WHERE club_id = ?", (club_id,))
        updated_count = cur.fetchone()[0]
        print(f"\n  Successfully left {club[0]}. (Total members: {updated_count})\n")
    except Error as e:
        conn.rollback()
        print(f"\n  Could not remove membership: {e}\n")


def rsvp_event(conn):
    """RSVP to a scheduled club event after verifying venue capacity."""
    print("\n--- RSVP TO A CLUB EVENT ---")

    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT E.event_id, E.event_date, C.club_name, E.description,
                   V.address, E.attendee_count, V.capacity,
                   (V.capacity - E.attendee_count) AS spots_left
            FROM Events E
            JOIN Clubs C ON E.club_id = C.club_id
            JOIN Venue V ON E.venue_id = V.venue_id
            ORDER BY E.event_date ASC
            """
        )
        events = cur.fetchall()
        print_table(
            [
                "Event ID",
                "Date",
                "Club",
                "Description",
                "Venue",
                "Attendees",
                "Capacity",
                "Spots Left",
            ],
            events,
            "No scheduled events found.",
        )
        if not events:
            return

        event_id = prompt_int("Enter Event ID to RSVP (0 to cancel): ", min_val=0)
        if event_id == 0:
            return

        cur.execute(
            """
            SELECT E.attendee_count, V.capacity, E.description
            FROM Events E
            JOIN Venue V ON E.venue_id = V.venue_id
            WHERE E.event_id = ?
            """,
            (event_id,),
        )
        row = cur.fetchone()
        if not row:
            print(f"\n  Event ID {event_id} not found.\n")
            return

        attendees, capacity, desc = row
        if attendees >= capacity:
            print(
                f"\n  RSVP rejected: Event '{desc}' is already at full capacity "
                f"({attendees}/{capacity}).\n"
            )
            return

        cur.execute(
            "UPDATE Events SET attendee_count = attendee_count + 1 WHERE event_id = ?",
            (event_id,),
        )
        conn.commit()
        print(
            f"\n  RSVP confirmed for '{desc}'! "
            f"Attendance is now {attendees + 1}/{capacity}.\n"
        )
    except Error as e:
        conn.rollback()
        print(f"\n  Could not complete RSVP: {e}\n")


def member_menu(conn):
    """Interactive sub-menu for Club Members."""
    while True:
        print("\n=== CLUB MEMBER PORTAL ===")
        print("1. Browse / Search Club Directory (Ranked by Popularity)")
        print("2. View Upcoming Club Events (Filterable)")
        print("3. View My Club Memberships")
        print("4. Join a Club")
        print("5. Leave a Club")
        print("6. RSVP to a Club Event")
        print("0. Back to Main Menu")

        choice = input("\nSelect an option: ").strip()

        if choice == "1":
            browse_clubs(conn)
            pause()
        elif choice == "2":
            view_events_dashboard(conn)
            pause()
        elif choice == "3":
            view_my_memberships(conn)
            pause()
        elif choice == "4":
            join_club(conn)
            pause()
        elif choice == "5":
            leave_club(conn)
            pause()
        elif choice == "6":
            rsvp_event(conn)
            pause()
        elif choice == "0":
            break
        else:
            print("\n  Invalid selection. Please choose a number from the menu.")