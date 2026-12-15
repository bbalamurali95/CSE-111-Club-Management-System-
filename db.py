"""
db.py
Database connection management, input validation, and formatted table output
for the UC Merced Club Management System.
"""

import os
import shutil
import textwrap
import sqlite3
from sqlite3 import Error

DEFAULT_DB_PATH = "Checkpoint3-dbase.sqlite3"


def get_connection(db_path=DEFAULT_DB_PATH):
    """Open a SQLite3 connection with foreign key constraints enabled."""
    if not os.path.exists(db_path):
        raise FileNotFoundError(f"Database file not found: {db_path}")

    conn = sqlite3.connect(db_path)
    # SQLite disables foreign key enforcement by default on every new connection
    conn.execute("PRAGMA foreign_keys = ON;")
    return conn


def print_table(headers, rows, empty_message="No matching records found."):
    """Render query results as an aligned ASCII table that fits the terminal width."""
    if not rows:
        print(f"\n  {empty_message}\n")
        return

    str_rows = [["" if val is None else str(val) for val in row] for row in rows]
    col_widths = [len(h) for h in headers]

    for row in str_rows:
        for i, val in enumerate(row):
            col_widths[i] = max(col_widths[i], len(val))

    # Shrink the widest columns if the table exceeds the current terminal width
    term_width = shutil.get_terminal_size(fallback=(140, 24)).columns
    max_table_width = max(60, term_width - 1)
    border_overhead = 3 * len(headers) + 1

    while sum(col_widths) + border_overhead > max_table_width:
        candidates = [
            i for i, w in enumerate(col_widths) if w > max(len(headers[i]), 12)
        ]
        if not candidates:
            candidates = [i for i, w in enumerate(col_widths) if w > 6]
        if not candidates:
            break
        widest_idx = max(candidates, key=lambda i: col_widths[i])
        col_widths[widest_idx] -= 1

    def format_wrapped_row(cells):
        wrapped_cols = [
            textwrap.wrap(
                cells[i],
                width=col_widths[i],
                break_long_words=True,
                break_on_hyphens=True,
            )
            or [""]
            for i in range(len(headers))
        ]
        height = max(len(lines) for lines in wrapped_cols)
        rendered = []
        for line_idx in range(height):
            line = "| " + " | ".join(
                (
                    wrapped_cols[col_idx][line_idx]
                    if line_idx < len(wrapped_cols[col_idx])
                    else ""
                ).ljust(col_widths[col_idx])
                for col_idx in range(len(headers))
            ) + " |"
            rendered.append(line)
        return rendered

    divider = "+-" + "-+-".join("-" * w for w in col_widths) + "-+"

    print()
    print(divider)
    for line in format_wrapped_row(headers):
        print(line)
    print(divider)
    for row in str_rows:
        for line in format_wrapped_row(row):
            print(line)
        print(divider)
    print(f"({len(rows)} row{'s' if len(rows) != 1 else ''})\n")


def prompt_int(prompt_text, allow_blank=False, min_val=None):
    """Safely prompt the user for an integer value."""
    while True:
        raw = input(prompt_text).strip()
        if allow_blank and raw == "":
            return None
        try:
            value = int(raw)
            if min_val is not None and value < min_val:
                print(f"  Please enter an integer >= {min_val}.")
                continue
            return value
        except ValueError:
            print("  Invalid input. Please enter a whole number.")


def prompt_float(prompt_text, allow_blank=False, min_val=None):
    """Safely prompt the user for a decimal/monetary value."""
    while True:
        raw = input(prompt_text).strip()
        if allow_blank and raw == "":
            return None
        try:
            value = float(raw)
            if min_val is not None and value < min_val:
                print(f"  Please enter a number >= {min_val}.")
                continue
            return value
        except ValueError:
            print("  Invalid input. Please enter a valid number.")


def prompt_non_empty(prompt_text):
    """Prompt until a non-empty string is entered."""
    while True:
        raw = input(prompt_text).strip()
        if raw:
            return raw
        print("  This field cannot be empty.")


def pause():
    """Wait for user acknowledgement before redisplaying a menu."""
    input("Press Enter to continue...")