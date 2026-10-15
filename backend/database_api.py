from flask import Flask, jsonify
from flask_cors import CORS
import sqlite3

app = Flask(__name__)
CORS(app, resources={
    r"/api/*": {
        "origins": "*"
    }
})

def get_database():
    con = sqlite3.connect("data.db")
    return con


@app.route('/api/movies', methods=['GET'])
def get_movies():
    con = get_database()
    con.row_factory = sqlite3.Row  # This allows us to access columns by name
    cur = con.cursor()

    cur.execute(f"SELECT * FROM movie")
    rows = cur.fetchall()

    con.close()

    movies = []

    for row in rows:
          movies.append({
               "Mname": row["Mname"],
               "release_date": row["release_date"],
               "picture": row["picture"],
               "company": row["company"],
               "description": row["description"]
          })

    return jsonify(movies)

@app.route('/api/books', methods=['GET'])
def get_books():
    con = get_database()
    con.row_factory = sqlite3.Row  # This allows us to access columns by name
    cur = con.cursor()

    cur.execute(f"SELECT * FROM books")
    rows = cur.fetchall()

    con.close()

    books = []

    for row in rows:
          books.append({
               "Bname": row["Bname"],
               "release_date": row["release_date"],
               "picture": row["picture"],
               "author": row["author"],
               "description": row["description"]
          })

    return jsonify(books)

@app.route('/api/tvshows', methods=['GET'])
def get_tvshows():
    con = get_database()
    con.row_factory = sqlite3.Row  # This allows us to access columns by name
    cur = con.cursor()

    cur.execute(f"SELECT * FROM TVshows")
    rows = cur.fetchall()

    con.close()

    tvshows = []

    for row in rows:
          tvshows.append({
               "Tname": row["Tname"],
               "release_date": row["release_date"],
               "picture": row["picture"],
               "company": row["company"],
               "description": row["description"]
          })

    return jsonify(tvshows)

@app.route('/api/reviews', methods=['GET'])
def get_reviews():
    con = get_database()
    cur = con.cursor()

    cur.execute(f"SELECT * FROM review")
    rows = cur.fetchall()

    con.close()

    reviews = []

    for row in rows:
          reviews.append({
               "Mname": row["Mname"],
               "creator": row["creator"],
               "rating": row["rating"],
               "content": row["content"],
               "date": row["date"]
          })

    return jsonify(reviews)

@app.route('/api/users', methods=['GET'])
def get_users():
    con = get_database()
    cur = con.cursor()

    cur.execute(f"SELECT * FROM users")
    rows = cur.fetchall()

    con.close()

    users = []

    for row in rows:
          users.append({
               "Uname": row["Uname"],
               "email": row["email"],
               "picture": row["picture"],
               "password": row["password"]
          })

    return jsonify(users)

@app.route('/api/userHasReviewed', methods=['GET'])
def get_user_has_reviewed():
    con = get_database()
    cur = con.cursor()

    cur.execute(f"SELECT * FROM userHasReviewed")
    rows = cur.fetchall()

    con.close()

    user_has_reviewed = []

    for row in rows:
          user_has_reviewed.append({
               "Uname": row["Uname"],
               "Mname": row["Mname"],
               "company": row["company"]
          })

    return jsonify(user_has_reviewed)

@app.route('/api/userHasWrittenReview', methods=['GET'])
def get_user_has_written_review():
    con = get_database()
    cur = con.cursor()

    cur.execute(f"SELECT * FROM userHasWrittenReview")
    rows = cur.fetchall()

    con.close()

    user_has_written_review = []

    for row in rows:
          user_has_written_review.append({
               "Uname": row["Uname"],
               "Mname": row["Mname"],
               "company": row["company"]
          })

    return jsonify(user_has_written_review)


#Keeping for reference, but not used in the current implementation. This function can be used to fetch data from any table in the database.
@app.route('/api/<table_name>', methods=['GET'])
def get_table_data(table_name):

    con = get_database()
    cur = con.cursor()

    cur.execute(f"SELECT * FROM {table_name}")
    rows = cur.fetchall()

    con.close()

    return jsonify([dict(row) for row in rows])

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)