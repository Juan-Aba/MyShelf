from firebase_authentication import require_auth
from flask import Flask, jsonify, g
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
@require_auth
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

@app.route('/api/me', methods=['GET'])
@require_auth
def get_current_user():
    claims = g.firebase_user
    return jsonify(uid=claims['uid'], email=claims.get('email'),
                   name=claims.get('name'), picture=claims.get('picture'))

@app.route('/api/userHasReviewed', methods=['GET'])
@require_auth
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
@require_auth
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


if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)

