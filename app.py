"""
app.py
Main interactive CLI entry point for the UC Merced Club Management System.
CSE 111 - Project Checkpoint 3
"""

import sys
from sqlite3 import Error
from db import DEFAULT_DB_PATH, get_connection
from member_ops import member_menu
from officer_ops import officer_menu


def main():
    db_path = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_DB_PATH

    try:
        conn = get_connection(db_path)
    except (FileNotFoundError, Error) as e:
        print(f"Failed to open database: {e}")
        sys.exit(1)

    print("\n==========================================")
    print("   UC Merced Club Management System CLI")
    print("==========================================")
    print(f"Connected to: {db_path}")

    try:
        while True:
            print("\n--- MAIN MENU ---")
            print("1. Club Member Portal")
            print("2. Club Officer Portal")
            print("0. Exit")

            choice = input("\nSelect an option: ").strip()

            if choice == "1":
                member_menu(conn)
            elif choice == "2":
                officer_menu(conn)
            elif choice == "0":
                print("\nGoodbye!")
                break
            else:
                print("\n  Invalid selection. Please choose a number from the menu.")
    finally:
        conn.close()


if __name__ == "__main__":
    main()