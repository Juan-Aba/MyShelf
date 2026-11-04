import sqlite3

from click import clear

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
        "6": "books",
        "7": "TVshows"
    }

    try:
        while True:
            print("\n1. View users")
            print("2. View movies")
            print("3. View reviews")
            print("4. View userHasReviewed")
            print("5. View userHasWrittenReview")
            print("6. view books")
            print("7. View TV shows")
            print("8. Add movies")
            print("9. Add books")
            print("10. Add TV shows")
            print("0. Exit")

            choice = input("Which would you like to do? ").strip()
            clear()

            if choice == "0":
                break
            if choice in table_by_choice:
                try:
                    print_rows(connection, table_by_choice[choice])
                except sqlite3.OperationalError as error:
                    print(f"Database error: {error}")
            elif choice in {'8'}:
                name = input("Enter movie name: ")
                release_date = input("Enter release date (YYYY/MM/DD): ")
                picture = input("Enter picture URL: ")
                company = input("Enter company name: ")
                description = input("Enter description: ")
                try:
                    connection.execute(
                        "INSERT INTO movie (Mname, release_date, picture, company, description) VALUES (?, ?, ?, ?, ?)",
                        (name, release_date, picture, company, description)
                    )
                    connection.commit()
                    print("Movie added successfully.")
                except sqlite3.IntegrityError as error:
                    print(f"Error adding movie: {error}")
            elif choice in {'9'}:
                name = input("Enter book name: ")
                release_date = input("Enter release date (YYYY/MM/DD): ")
                picture = input("Enter picture URL: ")
                author = input("Enter author name: ")
                description = input("Enter description: ")
                try:
                    connection.execute(
                        "INSERT INTO books (Bname, release_date, picture, author, description) VALUES (?, ?, ?, ?, ?)",
                        (name, release_date, picture, author, description)
                    )
                    connection.commit()
                    print("Book added successfully.")
                except sqlite3.IntegrityError as error:
                    print(f"Error adding book: {error}")
            elif choice in {'10'}:
                name = input("Enter TV show name: ")
                release_date = input("Enter release date (YYYY/MM/DD): ")
                picture = input("Enter picture URL: ")
                company = input("Enter company name: ")
                description = input("Enter description: ")
                try:
                    connection.execute(
                        "INSERT INTO TVshows (Tname, release_date, picture, company, description) VALUES (?, ?, ?, ?, ?)",
                        (name, release_date, picture, company, description)
                    )
                    connection.commit()
                    print("TV show added successfully.")
                except sqlite3.IntegrityError as error:
                    print(f"Error adding TV show: {error}")
            else:
                print("Invalid choice. Please try again.")
    finally:
        connection.close()


if __name__ == "__main__":
    main()