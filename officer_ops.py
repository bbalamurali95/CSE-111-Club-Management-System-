"""
officer_ops.py
Interactive Club Officer operations for the UC Merced Club Management System.
Requires officer authentication (Student ID + UC Merced Email + non-'Member'
role in Membership) and scopes all events, funding, equipment, roster, and
reports strictly to the logged-in officer's club.
"""

from datetime import datetime
from sqlite3 import Error, IntegrityError
from db import (
    pause,
    print_table,
    prompt_float,
    prompt_int,
    prompt_non_empty,
)


def _prompt_date(prompt_text):
    """Prompt until a valid YYYY-MM-DD date string is entered."""
    while True:
        raw = input(prompt_text).strip()
        try:
            datetime.strptime(raw, "%Y-%m-%d")
            return raw
        except ValueError:
            print("  Invalid date format. Please use YYYY-MM-DD (e.g., 2026-04-20).")


def _officer_login(conn):
    """
    Authenticate a Club Officer via Student ID + UC Merced Email and verify that
    they hold a leadership position (club_position != 'Member') in at least one club.
    Returns (student_id, student_name, club_id, club_name, club_position) or None.
    """
    print("\n--- CLUB OFFICER LOGIN ---")
    student_id = prompt_int("Officer Student ID (0 to cancel): ", min_val=0)
    if student_id == 0:
        return None
    email = prompt_non_empty("UC Merced Email: ")

    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT S.student_id, S.student_name
            FROM Students S
            WHERE S.student_id = ?
              AND LOWER(S.student_email) = LOWER(?)
            """,
            (student_id, email),
        )
        student = cur.fetchone()
        if not student:
            print("\n  Access denied: Student ID and email do not match our records.\n")
            pause()
            return None

        cur.execute(
            """
            SELECT C.club_id, C.club_name, M.club_position
            FROM Membership M
            JOIN Clubs C ON M.club_id = C.club_id
            WHERE M.student_id = ?
              AND LOWER(M.club_position) != 'member'
            ORDER BY C.club_id ASC
            """,
            (student_id,),
        )
        officer_roles = cur.fetchall()
        if not officer_roles:
            print(
                f"\n  Access denied: {student[1]} does not hold an officer position "
                f"in any club.\n"
            )
            pause()
            return None

        if len(officer_roles) == 1:
            club_id, club_name, position = officer_roles[0]
            print(f"\n  Authenticated as {student[1]} ({position}, {club_name}).")
            return student[0], student[1], club_id, club_name, position

        print(f"\n  Welcome, {student[1]}! Select which club you want to manage:")
        print_table(
            ["Club ID", "Club Name", "Your Officer Role"],
            officer_roles,
        )
        valid_clubs = {row[0]: (row[1], row[2]) for row in officer_roles}
        chosen_id = prompt_int("Enter Club ID: ", min_val=1)
        if chosen_id not in valid_clubs:
            print("\n  Access denied: You are not an officer of that club.\n")
            pause()
            return None

        club_name, position = valid_clubs[chosen_id]
        return student[0], student[1], chosen_id, club_name, position
    except Error as e:
        print(f"\n  Login error: {e}\n")
        pause()
        return None


def _get_club_financials(conn, club_id):
    """Return (total_raised, total_event_spend, available_balance) for a club."""
    cur = conn.cursor()
    cur.execute(
        "SELECT COALESCE(SUM(amount_raised), 0.0) FROM Funding WHERE club_id = ?",
        (club_id,),
    )
    total_raised = float(cur.fetchone()[0])

    cur.execute(
        "SELECT COALESCE(SUM(event_cost), 0.0) FROM Events WHERE club_id = ?",
        (club_id,),
    )
    total_spend = float(cur.fetchone()[0])
    return total_raised, total_spend, round(total_raised - total_spend, 2)


def create_club_event(conn, club_id, club_name):
    """
    Primary Use Case Workflow: Create an event for the officer's club with checks for:
      1. Same-day venue booking conflicts across campus
      2. Venue attendee capacity
      3. Club available funding balance
      4. Optional M:N equipment availability check and reservation in EventEquipment
    """
    print(f"\n--- CREATE EVENT FOR {club_name.upper()} ---")
    try:
        raised, spent, balance = _get_club_financials(conn, club_id)
        print(
            f"  {club_name} Budget -> Raised: ${raised:.2f} | "
            f"Committed to Events: ${spent:.2f} | "
            f"Available Balance: ${balance:.2f}"
        )

        event_date = _prompt_date("Event Date (YYYY-MM-DD): ")
        description = prompt_non_empty("Event Description: ")
        attendee_count = prompt_int("Expected Attendee Count: ", min_val=1)
        event_cost = prompt_float(
            "Event Cost in $: ", min_val=0.0
        )

        # Show on-campus venues alongside availability on the chosen date
        cur = conn.cursor()
        cur.execute(
            """
            SELECT V.venue_id, V.address, V.capacity,
                   CASE
                       WHEN EXISTS (
                           SELECT 1 FROM Events E
                           WHERE E.venue_id = V.venue_id AND E.event_date = ?
                       ) THEN 'BOOKED'
                       ELSE 'AVAILABLE'
                   END AS status_on_date
            FROM Venue V
            ORDER BY V.venue_id ASC
            """,
            (event_date,),
        )
        venues = cur.fetchall()
        print_table(
            ["Venue ID", "On-Campus Venue", "Capacity", f"Status ({event_date})"],
            venues,
            "No venues registered.",
        )
        if not venues:
            return

        venue_id = prompt_int("Select Venue ID to reserve: ", min_val=1)
        cur.execute(
            "SELECT address, capacity FROM Venue WHERE venue_id = ?",
            (venue_id,),
        )
        venue = cur.fetchone()
        if not venue:
            print(f"\n  Venue ID {venue_id} does not exist.\n")
            return
        venue_addr, venue_capacity = venue

        # Check 1: Same-day venue conflict
        cur.execute(
            "SELECT 1 FROM Events WHERE venue_id = ? AND event_date = ?",
            (venue_id, event_date),
        )
        if cur.fetchone():
            print(
                f"\n  REQUEST REJECTED: '{venue_addr}' is already booked on "
                f"{event_date}. Please select a different venue or date.\n"
            )
            return

        # Check 2: Venue capacity
        if attendee_count > venue_capacity:
            print(
                f"\n  REQUEST REJECTED: Expected attendees ({attendee_count}) exceed "
                f"'{venue_addr}' capacity ({venue_capacity}).\n"
            )
            return

        # Check 3: Club budget sufficiency
        if round(event_cost, 2) > balance:
            print(
                f"\n  REQUEST REJECTED: Insufficient club funds. "
                f"Event cost (${event_cost:.2f}) exceeds {club_name}'s available "
                f"balance (${balance:.2f}).\n"
            )
            return

        # Optional funding source linkage (scoped to this club)
        funding_id = None
        cur.execute(
            """
            SELECT funding_id, funding_date, funding_type, printf('$%.2f', amount_raised)
            FROM Funding
            WHERE club_id = ?
            ORDER BY funding_date DESC
            """,
            (club_id,),
        )
        fund_rows = cur.fetchall()
        if fund_rows:
            print_table(
                ["Funding ID", "Date", "Type", "Amount Raised"],
                fund_rows,
            )
            funding_id = prompt_int(
                "Link a Funding ID (leave blank for none): ",
                allow_blank=True,
                min_val=1,
            )
            if funding_id is not None:
                cur.execute(
                    "SELECT 1 FROM Funding WHERE funding_id = ? AND club_id = ?",
                    (funding_id, club_id),
                )
                if not cur.fetchone():
                    print(
                        f"\n  REQUEST REJECTED: Funding ID {funding_id} does not "
                        f"belong to {club_name}.\n"
                    )
                    return

        # Check 4 (Optional <<extend>>): M:N Equipment reservations via EventEquipment
        selected_eq_ids = []
        need_eq = input("Reserve club equipment for this event? (y/n): ").strip().lower()
        if need_eq == "y":
            cur.execute(
                """
                SELECT EQ.equipment_id, EQ.description, EQ.location, EQ.equipment_status,
                       CASE
                           WHEN LOWER(EQ.equipment_status) = 'damaged' THEN 'UNAVAILABLE (Damaged)'
                           WHEN EXISTS (
                               SELECT 1
                               FROM EventEquipment EE
                               JOIN Events E ON EE.event_id = E.event_id
                               WHERE EE.equipment_id = EQ.equipment_id
                                 AND E.event_date = ?
                           ) THEN 'RESERVED ON DATE'
                           ELSE 'AVAILABLE'
                       END AS date_status
                FROM Equipment EQ
                WHERE EQ.club_id = ?
                ORDER BY EQ.equipment_id ASC
                """,
                (event_date, club_id),
            )
            eq_list = cur.fetchall()
            print_table(
                ["Equip ID", "Item", "Location", "Inventory Status", f"Status ({event_date})"],
                eq_list,
                f"No equipment assigned to {club_name}.",
            )
            if not eq_list:
                return

            while True:
                eq_id = prompt_int(
                    "Enter Equipment ID to reserve (leave blank when done): ",
                    allow_blank=True,
                    min_val=1,
                )
                if eq_id is None:
                    break
                if eq_id in selected_eq_ids:
                    print(f"  Equipment ID {eq_id} is already in your reservation list.")
                    continue

                cur.execute(
                    """
                    SELECT description, equipment_status
                    FROM Equipment
                    WHERE equipment_id = ? AND club_id = ?
                    """,
                    (eq_id, club_id),
                )
                eq_row = cur.fetchone()
                if not eq_row:
                    print(
                        f"\n  REQUEST REJECTED: Equipment ID {eq_id} does not "
                        f"belong to {club_name}.\n"
                    )
                    return
                if eq_row[1].lower() == "damaged":
                    print(
                        f"\n  REQUEST REJECTED: '{eq_row[0]}' is marked 'Damaged' "
                        f"and cannot be reserved.\n"
                    )
                    return

                cur.execute(
                    """
                    SELECT 1
                    FROM EventEquipment EE
                    JOIN Events E ON EE.event_id = E.event_id
                    WHERE EE.equipment_id = ? AND E.event_date = ?
                    """,
                    (eq_id, event_date),
                )
                if cur.fetchone():
                    print(
                        f"\n  REQUEST REJECTED: '{eq_row[0]}' is already reserved "
                        f"for another event on {event_date}.\n"
                    )
                    return

                selected_eq_ids.append(eq_id)
                print(f"  Added '{eq_row[0]}' (#{eq_id}) to event reservation.")

        cur.execute(
            """
            INSERT INTO Events
                (event_date, attendee_count, event_cost, club_id, venue_id, funding_id, description)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            """,
            (
                event_date,
                attendee_count,
                event_cost,
                club_id,
                venue_id,
                funding_id,
                description,
            ),
        )
        new_event_id = cur.lastrowid

        for eq_id in selected_eq_ids:
            cur.execute(
                "INSERT INTO EventEquipment (event_id, equipment_id) VALUES (?, ?)",
                (new_event_id, eq_id),
            )
            cur.execute(
                "UPDATE Equipment SET equipment_status = 'In Use' WHERE equipment_id = ?",
                (eq_id,),
            )

        conn.commit()
        print(f"\n  Event #{new_event_id} ('{description}') scheduled for {event_date}!")
        print(f"  Venue reserved: {venue_addr} | Event cost: ${event_cost:.2f}")
        if selected_eq_ids:
            print(f"  Reserved equipment ID(s) in EventEquipment: {selected_eq_ids}")
        print()
    except Error as e:
        conn.rollback()
        print(f"\n  Transaction rolled back due to database error: {e}\n")


def cancel_event(conn, club_id, club_name):
    """Cancel (DELETE) a scheduled event belonging to the officer's club."""
    print(f"\n--- CANCEL / DELETE {club_name.upper()} EVENT ---")
    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT E.event_id, E.event_date, E.description,
                   V.address, E.attendee_count, printf('$%.2f', E.event_cost)
            FROM Events E
            JOIN Venue V ON E.venue_id = V.venue_id
            WHERE E.club_id = ?
            ORDER BY E.event_date ASC
            """,
            (club_id,),
        )
        events = cur.fetchall()
        print_table(
            ["Event ID", "Date", "Description", "Venue", "Attendees", "Cost"],
            events,
            f"No events scheduled for {club_name}.",
        )
        if not events:
            return

        event_id = prompt_int("Enter Event ID to cancel (0 to abort): ", min_val=0)
        if event_id == 0:
            return

        cur.execute(
            "SELECT description FROM Events WHERE event_id = ? AND club_id = ?",
            (event_id, club_id),
        )
        target = cur.fetchone()
        if not target:
            print(f"\n  Event ID {event_id} not found for {club_name}.\n")
            return

        confirm = input(f"  Confirm deletion of '{target[0]}' (#{event_id})? (y/n): ").strip().lower()
        if confirm != "y":
            print("\n  Cancellation aborted.\n")
            return

        cur.execute(
            "DELETE FROM Events WHERE event_id = ? AND club_id = ?",
            (event_id, club_id),
        )
        conn.commit()
        print(f"\n  Event #{event_id} ('{target[0]}') has been deleted.\n")
    except Error as e:
        conn.rollback()
        print(f"\n  Could not delete event: {e}\n")


def manage_club_funds(conn, club_id, club_name):
    """Inspect the officer's club funding breakdown and optionally log a campaign."""
    print(f"\n--- {club_name.upper()} FUNDS & CAMPAIGNS ---")
    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT funding_id, funding_date, funding_type, printf('$%.2f', amount_raised)
            FROM Funding
            WHERE club_id = ?
            ORDER BY funding_date DESC
            """,
            (club_id,),
        )
        print_table(
            ["Funding ID", "Date", "Funding Type", "Amount Raised"],
            cur.fetchall(),
            f"No funding campaigns recorded for {club_name}.",
        )

        raised, spent, balance = _get_club_financials(conn, club_id)
        print(f"  Summary for {club_name}:")
        print(f"    Total Raised:     ${raised:.2f}")
        print(f"    Total Committed:  ${spent:.2f}")
        print(f"    Available Budget: ${balance:.2f}\n")

        add_new = input("Record a new funding campaign? (y/n): ").strip().lower()
        if add_new != "y":
            return

        funding_date = _prompt_date("Funding Date (YYYY-MM-DD): ")
        funding_type = prompt_non_empty(
            "Funding Type (e.g., ASUCM Grant, Bake Sale, Alumni Donation): "
        )
        amount = prompt_float("Amount Raised ($): ", min_val=0.01)

        cur.execute(
            """
            INSERT INTO Funding (funding_date, funding_type, amount_raised, club_id)
            VALUES (?, ?, ?, ?)
            """,
            (funding_date, funding_type, amount, club_id),
        )
        conn.commit()
        print(
            f"\n  Logged '${amount:.2f}' ({funding_type}) for {club_name}. "
            f"New available balance: ${balance + amount:.2f}\n"
        )
    except Error as e:
        conn.rollback()
        print(f"\n  Database error: {e}\n")


def manage_equipment(conn, club_id, club_name):
    """View and update equipment belonging to the officer's club."""
    print(f"\n--- {club_name.upper()} EQUIPMENT INVENTORY ---")
    status_filter = input(
        "Filter by status (Available / In Use / Damaged — leave blank for all): "
    ).strip()

    try:
        cur = conn.cursor()
        sql = """
            SELECT equipment_id, description, equipment_status,
                   location, printf('$%.2f', equipment_cost), purchase_date
            FROM Equipment
            WHERE club_id = ?
              AND (? = '' OR LOWER(equipment_status) = LOWER(?))
            ORDER BY equipment_id ASC
        """
        cur.execute(sql, (club_id, status_filter, status_filter))
        items = cur.fetchall()
        print_table(
            ["ID", "Item", "Status", "Location", "Cost", "Purchased"],
            items,
            f"No {club_name} equipment matched that filter.",
        )
        if not items:
            return

        do_update = input("Update an equipment item's status/location? (y/n): ").strip().lower()
        if do_update != "y":
            return

        eq_id = prompt_int("Enter Equipment ID to update: ", min_val=1)
        cur.execute(
            """
            SELECT description, equipment_status, location
            FROM Equipment
            WHERE equipment_id = ? AND club_id = ?
            """,
            (eq_id, club_id),
        )
        row = cur.fetchone()
        if not row:
            print(f"\n  Equipment ID {eq_id} not found in {club_name}'s inventory.\n")
            return

        print(f"  Current -> Item: {row[0]} | Status: {row[1]} | Location: {row[2]}")
        new_status = input(
            "  New Status (Available / In Use / Damaged, blank to keep): "
        ).strip() or row[1]
        new_location = input(
            "  New Location (blank to keep): "
        ).strip() or row[2]

        cur.execute(
            """
            UPDATE Equipment
            SET equipment_status = ?, location = ?
            WHERE equipment_id = ? AND club_id = ?
            """,
            (new_status, new_location, eq_id, club_id),
        )
        conn.commit()
        print(
            f"\n  Updated '{row[0]}' (#{eq_id}) -> "
            f"Status: {new_status}, Location: {new_location}\n"
        )
    except Error as e:
        conn.rollback()
        print(f"\n  Database error: {e}\n")


def manage_club_roster(conn, club_id, club_name):
    """View the officer's club roster and update member positions."""
    print(f"\n--- {club_name.upper()} ROSTER & ROLES ---")
    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT M.member_id, S.student_id, S.student_name, S.grade_level,
                   S.major, S.student_email, M.club_position, M.date_joined
            FROM Membership M
            JOIN Students S ON M.student_id = S.student_id
            WHERE M.club_id = ?
            ORDER BY M.club_position ASC, S.student_name ASC
            """,
            (club_id,),
        )
        roster = cur.fetchall()
        print_table(
            ["Mem ID", "Student ID", "Name", "Grade", "Major", "Email", "Position", "Joined"],
            roster,
            f"No recorded members in {club_name}.",
        )
        if not roster:
            return

        edit = input("Update a member's club position? (y/n): ").strip().lower()
        if edit != "y":
            return

        member_id = prompt_int("Enter Member ID (Mem ID) to update: ", min_val=1)
        cur.execute(
            """
            SELECT S.student_name, M.club_position
            FROM Membership M
            JOIN Students S ON M.student_id = S.student_id
            WHERE M.member_id = ? AND M.club_id = ?
            """,
            (member_id, club_id),
        )
        member = cur.fetchone()
        if not member:
            print(f"\n  Member ID {member_id} not found in {club_name}.\n")
            return

        new_pos = prompt_non_empty(
            f"New position for {member[0]} (currently {member[1]}; e.g., President, Treasurer, Secretary, Member): "
        )[:10]

        cur.execute(
            "UPDATE Membership SET club_position = ? WHERE member_id = ? AND club_id = ?",
            (new_pos, member_id, club_id),
        )
        conn.commit()
        print(f"\n  Updated {member[0]}'s role in {club_name}: {member[1]} -> {new_pos}\n")
    except Error as e:
        conn.rollback()
        print(f"\n  Database error: {e}\n")


def update_club_room(conn, club_id, club_name):
    """Update the officer's club meeting room and/or meeting days."""
    print(f"\n--- UPDATE {club_name.upper()} MEETING DETAILS ---")
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT meeting_days, club_room FROM Clubs WHERE club_id = ?", (club_id,)
        )
        curr_days, curr_room = cur.fetchone()
        print(f"  Current -> Days: {curr_days} | Room: {curr_room}")

        new_days = input("  New Meeting Days (leave blank to keep): ").strip() or curr_days
        new_room = input("  New Meeting Room (leave blank to keep): ").strip() or curr_room

        cur.execute(
            "UPDATE Clubs SET meeting_days = ?, club_room = ? WHERE club_id = ?",
            (new_days, new_room, club_id),
        )
        conn.commit()
        print(f"\n  Updated {club_name} -> Days: {new_days} | Room: {new_room}\n")
    except Error as e:
        conn.rollback()
        print(f"\n  Database error: {e}\n")


def manage_venues(conn):
    """View on-campus venues, add a venue, or attempt deletion."""
    print("\n--- ON-CAMPUS VENUES ---")
    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT V.venue_id, V.address, V.capacity,
                   COUNT(E.event_id) AS scheduled_events
            FROM Venue V
            LEFT JOIN Events E ON V.venue_id = E.venue_id
            GROUP BY V.venue_id, V.address, V.capacity
            ORDER BY V.venue_id ASC
            """
        )
        print_table(
            ["Venue ID", "Address", "Capacity", "Scheduled Events"],
            cur.fetchall(),
            "No venues registered.",
        )

        print("  1. Add a New On-Campus Venue")
        print("  2. Delete a Venue")
        print("  0. Back")
        action = input("  Choose action: ").strip()

        if action == "1":
            address = prompt_non_empty("  Venue Address / Building & Room: ")
            capacity = prompt_int("  Maximum Capacity: ", min_val=1)
            cur.execute(
                "INSERT INTO Venue (address, capacity) VALUES (?, ?)",
                (address, capacity),
            )
            conn.commit()
            print(f"\n  Added on-campus venue '{address}' (Venue ID: {cur.lastrowid}).\n")
        elif action == "2":
            venue_id = prompt_int("  Enter Venue ID to delete: ", min_val=1)
            try:
                cur.execute("DELETE FROM Venue WHERE venue_id = ?", (venue_id,))
                if cur.rowcount == 0:
                    print(f"\n  Venue ID {venue_id} not found.\n")
                    return
                conn.commit()
                print(f"\n  Venue #{venue_id} deleted.\n")
            except IntegrityError:
                conn.rollback()
                print(
                    f"\n  DELETE BLOCKED (ON DELETE RESTRICT): Venue #{venue_id} "
                    f"is referenced by scheduled event(s).\n"
                )
    except Error as e:
        conn.rollback()
        print(f"\n  Database error: {e}\n")


# ============================================================================
# CLUB-SCOPED OFFICER REPORTS & INSIGHTS
# ============================================================================


def report_event_cost_dashboard(conn, club_id, club_name):
    """View_EventDashboard scoped strictly to the officer's own club."""
    print(f"\n--- {club_name.upper()} EVENT COST DASHBOARD (View_EventDashboard) ---")
    min_cost = prompt_float(
        "Minimum event cost in $ (leave blank for all): ",
        allow_blank=True,
        min_val=0.0,
    )
    only_above_avg = (
        input(f"Show only events costing above {club_name}'s average? (y/n): ")
        .strip()
        .lower()
    )

    conditions = ["club_name = ?"]
    params = [club_name]

    if min_cost is not None:
        conditions.append("event_cost >= ?")
        params.append(min_cost)
    if only_above_avg == "y":
        conditions.append(
            "event_cost > (SELECT AVG(event_cost) FROM Events WHERE club_id = ?)"
        )
        params.append(club_id)

    where_clause = f"WHERE {' AND '.join(conditions)}"
    sql = f"""
        SELECT event_id, event_date, location, attendee_count,
               printf('$%.2f', event_cost)
        FROM View_EventDashboard
        {where_clause}
        ORDER BY event_cost DESC, event_date ASC
    """

    try:
        cur = conn.cursor()
        cur.execute(sql, params)
        print_table(
            ["Event ID", "Date", "Location", "Attendees", "Event Cost"],
            cur.fetchall(),
            f"No {club_name} events matched those criteria.",
        )

        cur.execute(
            """
            SELECT COUNT(*), COALESCE(SUM(attendee_count), 0),
                   ROUND(COALESCE(AVG(event_cost), 0.0), 2)
            FROM Events
            WHERE club_id = ?
            """,
            (club_id,),
        )
        total_events, total_att, avg_cost = cur.fetchone()
        print(
            f"  {club_name} Totals -> Events: {total_events} | "
            f"Total Attendance: {total_att} | Average Event Cost: ${avg_cost:.2f}\n"
        )
    except Error as e:
        print(f"\n  Database error: {e}\n")


def report_funding_benchmark(conn, club_id, club_name):
    """Compare the officer's club funding against the anonymized campus average (CTE)."""
    print(f"\n--- {club_name.upper()} FINANCIAL BENCHMARK (CTE) ---")
    sql = """
        WITH ClubRaised AS (
            SELECT C.club_id,
                   C.club_name,
                   COUNT(F.funding_id) AS campaigns,
                   COALESCE(SUM(F.amount_raised), 0.0) AS total_raised
            FROM Clubs C
            LEFT JOIN Funding F ON C.club_id = F.club_id
            GROUP BY C.club_id, C.club_name
        ),
        ClubSpent AS (
            SELECT club_id,
                   COALESCE(SUM(event_cost), 0.0) AS total_spent
            FROM Events
            GROUP BY club_id
        ),
        CampusSummary AS (
            SELECT R.club_id,
                   R.club_name,
                   R.campaigns,
                   R.total_raised,
                   COALESCE(S.total_spent, 0.0) AS total_spent,
                   ROUND(R.total_raised - COALESCE(S.total_spent, 0.0), 2) AS net_balance
            FROM ClubRaised R
            LEFT JOIN ClubSpent S ON R.club_id = S.club_id
        )
        SELECT club_name,
               campaigns,
               printf('$%.2f', total_raised),
               printf('$%.2f', total_spent),
               printf('$%.2f', net_balance),
               printf('$%.2f', (SELECT ROUND(AVG(total_raised), 2) FROM CampusSummary)),
               CASE
                   WHEN total_raised > (SELECT AVG(total_raised) FROM CampusSummary)
                   THEN 'Above Campus Avg'
                   ELSE 'At/Below Campus Avg'
               END AS benchmark
        FROM CampusSummary
        WHERE club_id = ?
    """

    try:
        cur = conn.cursor()
        cur.execute(sql, (club_id,))
        print_table(
            [
                "Club Name",
                "Campaigns",
                "Total Raised",
                "Event Spend",
                "Net Balance",
                "Campus Avg Raised",
                "Standing",
            ],
            cur.fetchall(),
            "No financial summary found.",
        )
    except Error as e:
        print(f"\n  Database error: {e}\n")


def report_equipment_analytics(conn, club_id, club_name):
    """Show asset valuation by location and EventEquipment reservations for the officer's club."""
    print(f"\n--- {club_name.upper()} EQUIPMENT VALUATION & RESERVATIONS ---")
    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT location, COUNT(equipment_id) AS items_stored,
                   printf('$%.2f', ROUND(SUM(equipment_cost), 2))
            FROM Equipment
            WHERE club_id = ?
            GROUP BY location
            ORDER BY SUM(equipment_cost) DESC, location ASC
            """,
            (club_id,),
        )
        print_table(
            ["Storage Location", "Items Stored", "Total Asset Value"],
            cur.fetchall(),
            f"No equipment assigned to {club_name}.",
        )

        cur.execute(
            """
            SELECT E.event_id, E.event_date, E.description,
                   EQ.equipment_id, EQ.description
            FROM EventEquipment EE
            JOIN Events E ON EE.event_id = E.event_id
            JOIN Equipment EQ ON EE.equipment_id = EQ.equipment_id
            WHERE E.club_id = ?
            ORDER BY E.event_date ASC, EQ.equipment_id ASC
            """,
            (club_id,),
        )
        print_table(
            ["Event ID", "Event Date", "Event", "Equip ID", "Reserved Equipment"],
            cur.fetchall(),
            f"No equipment reservations recorded for {club_name}.",
        )
    except Error as e:
        print(f"\n  Database error: {e}\n")

def report_venue_analytics(conn):
    """Show frequently booked on-campus venues across campus (GROUP BY / HAVING)."""
    print("\n--- ON-CAMPUS VENUE UTILIZATION ---")
    min_bookings = prompt_int(
        "Minimum bookings to display high-use venues (blank = 2): ",
        allow_blank=True,
        min_val=1,
    )
    if min_bookings is None:
        min_bookings = 2

    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT V.venue_id, V.address, V.capacity,
                   COUNT(E.event_id) AS times_booked
            FROM Venue V
            JOIN Events E ON V.venue_id = E.venue_id
            GROUP BY V.venue_id, V.address, V.capacity
            HAVING COUNT(E.event_id) >= ?
            ORDER BY times_booked DESC, V.venue_id ASC
            """,
            (min_bookings,),
        )
        print_table(
            ["Venue ID", "On-Campus Venue", "Capacity", "Times Booked"],
            cur.fetchall(),
            f"No venues have at least {min_bookings} scheduled events.",
        )
    except Error as e:
        print(f"\n  Database error: {e}\n")


def report_membership_insights(conn, club_id, club_name):
    """Recruitment and roster insights scoped to the officer's club."""
    print(f"\n--- {club_name.upper()} RECRUITMENT & ROSTER INSIGHTS ---")
    print("  1. Unaffiliated Students Not in Any Club (LEFT JOIN ... IS NULL)")
    print(f"  2. {club_name} Members Holding a Specific Role (Correlated EXISTS)")
    print(f"  3. {club_name} Members Exclusive to This Club (EXCEPT)")
    print("  0. Back")

    sub = input("  Choose insight: ").strip()
    try:
        cur = conn.cursor()
        if sub == "1":
            major = input("  Filter by major code (e.g., BIO, CE — blank for all): ").strip()
            cur.execute(
                """
                SELECT S.student_id, S.student_name, S.grade_level, S.major, S.student_email
                FROM Students S
                LEFT JOIN Membership M ON S.student_id = M.student_id
                WHERE M.club_id IS NULL
                  AND (? = '' OR UPPER(S.major) = UPPER(?))
                ORDER BY S.student_name ASC
                """,
                (major, major),
            )
            print_table(
                ["Student ID", "Name", "Grade", "Major", "Email"],
                cur.fetchall(),
                "No unaffiliated students matched that filter.",
            )
        elif sub == "2":
            role = (
                input("  Enter club position to search (blank = President): ").strip()
                or "President"
            )
            cur.execute(
                """
                SELECT S.student_id, S.student_name, S.grade_level, S.major, S.student_email
                FROM Students S
                WHERE EXISTS (
                    SELECT 1
                    FROM Membership M
                    WHERE M.student_id = S.student_id
                      AND M.club_id = ?
                      AND LOWER(M.club_position) = LOWER(?)
                )
                ORDER BY S.student_name ASC
                """,
                (club_id, role),
            )
            print_table(
                ["Student ID", "Name", "Grade", "Major", "Email"],
                cur.fetchall(),
                f"No {club_name} members currently hold the '{role}' position.",
            )
        elif sub == "3":
            cur.execute(
                """
                SELECT S.student_id, S.student_name, S.grade_level, S.major
                FROM Students S
                JOIN Membership M ON S.student_id = M.student_id
                WHERE M.club_id = ?
                EXCEPT
                SELECT S.student_id, S.student_name, S.grade_level, S.major
                FROM Students S
                JOIN Membership M ON S.student_id = M.student_id
                WHERE M.club_id != ?
                ORDER BY student_name ASC
                """,
                (club_id, club_id),
            )
            print_table(
                ["Student ID", "Name", "Grade", "Major"],
                cur.fetchall(),
                f"All {club_name} members are also enrolled in at least one other club.",
            )
    except Error as e:
        print(f"\n  Database error: {e}\n")


def report_communications_directory(conn, club_id, club_name):
    """Consolidated UNION ALL directory of this club's members and faculty advisor."""
    print(f"\n--- {club_name.upper()} CONTACT DIRECTORY (UNION ALL) ---")
    keyword = input(
        "Filter by name, contact info, or role (blank for all): "
    ).strip()
    pattern = f"%{keyword}%"

    sql = """
        SELECT contact_name, contact_info, role
        FROM (
            SELECT S.student_name AS contact_name,
                   S.student_email AS contact_info,
                   UPPER(M.club_position) AS role
            FROM Students S
            JOIN Membership M ON S.student_id = M.student_id
            WHERE M.club_id = ?
            UNION ALL
            SELECT club_advisor AS contact_name,
                   club_room AS contact_info,
                   'FACULTY ADVISOR' AS role
            FROM Clubs
            WHERE club_id = ?
        )
        WHERE (? = ''
               OR contact_name LIKE ?
               OR contact_info LIKE ?
               OR role LIKE ?)
        ORDER BY role ASC, contact_name ASC
    """

    try:
        cur = conn.cursor()
        cur.execute(sql, (club_id, club_id, keyword, pattern, pattern, pattern))
        print_table(
            ["Contact Name", "Email / Office Room", "Club Role"],
            cur.fetchall(),
            "No contacts matched that filter.",
        )
    except Error as e:
        print(f"\n  Database error: {e}\n")


def officer_reports_menu(conn, club_id, club_name):
    """Sub-menu for club-scoped officer reports."""
    while True:
        print(f"\n--- {club_name.upper()} REPORTS & INSIGHTS ---")
        print("1. Event Cost Dashboard")
        print("2. Club Financial Summary vs. Campus Average")
        print("3. Club Equipment Valuation by Location")
        print("4. On-Campus Venue Utilization")
        print("5. Recruitment & Roster Insights")
        print("6. Club Contact Directory")
        print("0. Back to Officer Portal")

        choice = input("\nSelect a report: ").strip()

        if choice == "1":
            report_event_cost_dashboard(conn, club_id, club_name)
            pause()
        elif choice == "2":
            report_funding_benchmark(conn, club_id, club_name)
            pause()
        elif choice == "3":
            report_equipment_analytics(conn, club_id, club_name)
            pause()
        elif choice == "4":
            report_venue_analytics(conn)
            pause()
        elif choice == "5":
            report_membership_insights(conn, club_id, club_name)
            pause()
        elif choice == "6":
            report_communications_directory(conn, club_id, club_name)
            pause()
        elif choice == "0":
            break
        else:
            print("\n  Invalid selection. Please choose a number from the menu.")


def officer_menu(conn):
    """Authenticate an officer and launch their club-specific management portal."""
    session = _officer_login(conn)
    if not session:
        return

    _, officer_name, club_id, club_name, position = session

    while True:
        print(f"\n=== CLUB OFFICER PORTAL: {club_name} ===")
        print(f"Logged in as: {officer_name} ({position})")
        print("1. Create Club Event")
        print("2. Cancel / Delete a Club Event")
        print("3. Manage Club Funds & Log Fundraiser")
        print("4. Manage Club Equipment Inventory")
        print("5. View Club Roster & Update Member Positions")
        print("6. Update Club Meeting Room / Days")
        print("7. Manage On-Campus Venues")
        print("8. Club Reports & Insights")
        print("0. Logout to Main Menu")

        choice = input("\nSelect an option: ").strip()

        if choice == "1":
            create_club_event(conn, club_id, club_name)
            pause()
        elif choice == "2":
            cancel_event(conn, club_id, club_name)
            pause()
        elif choice == "3":
            manage_club_funds(conn, club_id, club_name)
            pause()
        elif choice == "4":
            manage_equipment(conn, club_id, club_name)
            pause()
        elif choice == "5":
            manage_club_roster(conn, club_id, club_name)
            pause()
        elif choice == "6":
            update_club_room(conn, club_id, club_name)
            pause()
        elif choice == "7":
            manage_venues(conn)
            pause()
        elif choice == "8":
            officer_reports_menu(conn, club_id, club_name)
        elif choice == "0":
            print(f"\n  Logged out of {club_name} Officer Portal.")
            break
        else:
            print("\n  Invalid selection. Please choose a number from the menu.")