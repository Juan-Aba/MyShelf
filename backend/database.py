import sqlite3


def database_boot():
    with sqlite3.connect("data.db") as connection:
        connection.execute("PRAGMA foreign_keys = ON")

        connection.execute("""
            CREATE TABLE IF NOT EXISTS movie (
                Mname TEXT,
                release_date TEXT,
                picture TEXT,
                company TEXT,
                description TEXT,
                PRIMARY KEY (Mname, company)
            )
        """)

        connection.execute("""
            CREATE TABLE IF NOT EXISTS books (
                Bname TEXT,
                release_date TEXT,
                picture TEXT,
                author TEXT,
                description TEXT,
                PRIMARY KEY (Bname, author)
            )
        """)    

        connection.execute("""
            CREATE TABLE IF NOT EXISTS TVshows (
                Tname TEXT,
                release_date TEXT,
                picture TEXT,
                company TEXT,
                description TEXT,
                PRIMARY KEY (Tname, company)
            )
        """)    

        connection.execute("""
            CREATE TABLE IF NOT EXISTS review (
                Mname TEXT,
                creator TEXT,
                rating INTEGER,
                content TEXT,
                date TEXT,
                PRIMARY KEY (Mname, creator)
            )
        """)

        connection.execute("""
            CREATE TABLE IF NOT EXISTS users (
                Uname TEXT,
                email TEXT,
                picture TEXT,
                password TEXT,
                PRIMARY KEY (Uname, email)
            )
        """)

        # The relationship tables reference Uname directly.
        connection.execute("""
            CREATE UNIQUE INDEX IF NOT EXISTS users_uname_unique
            ON users (Uname)
        """)

        connection.execute("""
            CREATE TABLE IF NOT EXISTS userHasReviewed (
                Uname TEXT,
                Mname TEXT,
                company TEXT,
                PRIMARY KEY (Uname, Mname, company),
                FOREIGN KEY (Uname) REFERENCES users(Uname),
                FOREIGN KEY (Mname, company) REFERENCES movie(Mname, company)
            )
        """)

        connection.execute("""
            CREATE TABLE IF NOT EXISTS userHasWrittenReview (
                Uname TEXT,
                Mname TEXT,
                company TEXT,
                PRIMARY KEY (Uname, Mname, company),
                FOREIGN KEY (Uname) REFERENCES users(Uname),
                FOREIGN KEY (Mname, company) REFERENCES movie(Mname, company)
            )
        """)

        # Seed one row in each table. INSERT OR IGNORE keeps this idempotent.
        connection.execute("""
            INSERT OR IGNORE INTO movie
                (Mname, release_date, picture, company, description)
            VALUES (?, ?, ?, ?, ?)
        """, (
            "Dr. Strange",
            "10/13/2016",
            "https://thumb.wikimedia.org/wikipedia/en/thumb/a/a1/Doctor_Strange_%282016_film%29_poster.jpg/250px-Doctor_Strange_%282016_film%29_poster.jpg?utm_source=en.wikipedia.org&utm_campaign=parser&utm_content=thumbnail",
            "Marvel Studios",
            "Movie about Dr. Strange, a neurosurgeon who becomes a powerful sorcerer after a car accident.",
        ))

        connection.execute("""
            INSERT OR IGNORE INTO review
                (Mname, creator, rating, content, date)
            VALUES (?, ?, ?, ?, ?)
        """, (
            "Dr. Strange",
            "John Doe",
            5,
            "An example review for Dr. Strange. Great movie!",
            "9/16/2026",
        ))

        connection.execute("""
            INSERT OR IGNORE INTO books
                (Bname, release_date, picture, author, description)
            VALUES (?, ?, ?, ?, ?)
        """, (
            "The Great Gatsby",
            "4/10/1925",
            "https://upload.wikimedia.org/wikipedia/commons/7/7a/The_Great_Gatsby_Cover_1925_Retouched.jpg?utm_source=en.wikipedia.org&utm_campaign=index&utm_content=original",
            "F. Scott Fitzgerald",
            "A classic American novel about the Jazz Age.",
        ))

        connection.execute("""
            INSERT OR IGNORE INTO TVshows
                (Tname, release_date, picture, company, description)
            VALUES (?, ?, ?, ?, ?)
        """, (
            "The Office",
            "3/24/2005",
            "https://m.media-amazon.com/images/M/MV5BZjQwYzBlYzUtZjhhOS00ZDQ0LWE0NzAtYTk4MjgzZTNkZWEzXkEyXkFqcGc@._V1_.jpg",
            "NBC",
            "A mockumentary on the everyday lives of office employees.",
        ))

        connection.execute("""
            INSERT OR IGNORE INTO users
                (Uname, email, picture, password)
            VALUES (?, ?, ?, ?)
        """, (
            "JuanAba",
            "juan.aba1315@gmail.com",
            "https://t4.ftcdn.net/jpg/06/23/68/39/360_F_623683902_68mrSdc0QFone24x7n4amcmJUv5QWIel.jpg",
            "1234567890",
        ))

        connection.execute("""
            INSERT OR IGNORE INTO userHasReviewed
                (Uname, Mname, company)
            VALUES (?, ?, ?)
        """, ("John Doe", "Dr. Strange", "Marvel Studios"))

        connection.execute("""
            INSERT OR IGNORE INTO userHasWrittenReview
                (Uname, Mname, company)
            VALUES (?, ?, ?)
        """, ("John Doe", "Dr. Strange", "Marvel Studios"))


if __name__ == "__main__":
    database_boot()
