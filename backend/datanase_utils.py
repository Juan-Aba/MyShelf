import sqlite3

try:
    from .database import database_boot
except ImportError:
    from database import database_boot



def print_rows(connection, table_name):
    rows = connection.execute(f"SELECT * FROM {table_name}").fetchall()

    if not rows:
        print("No records found.")
        return

    for row in rows:
        print(row)


def main():
    database_boot()
    connection = sqlite3.connect("data.db")
    table_by_choice = {
        "1": "users",
        "2": "movie",
        "3": "review",
        "4": "userHasReviewed",
        "5": "userHasWrittenReview",
    }

    try:
        while True:
            print("\n1. View users")
            print("2. View movies")
            print("3. View reviews")
            print("4. View userHasReviewed")
            print("5. View userHasWrittenReview")
            print("6-10. Add records (not implemented)")
            print("0. Exit")

            choice = input("Which would you like to do? ").strip()

            if choice == "0":
                break
            if choice in table_by_choice:
                try:
                    print_rows(connection, table_by_choice[choice])
                except sqlite3.OperationalError as error:
                    print(f"Database error: {error}")
            elif choice in {"6", "7", "8", "9", "10"}:
                print("Adding records is not implemented yet.")
            else:
                print("Invalid choice. Please try again.")
    finally:
        connection.close()


if __name__ == "__main__":
    main()