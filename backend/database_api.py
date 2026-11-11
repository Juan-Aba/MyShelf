from firebase_authentication import require_auth
from flask import Flask, jsonify, g, request
from flask_cors import CORS
import sqlite3
from profiles_api import create_profiles_api

app = Flask(__name__)
CORS(app, resources={
    r"/api/*": {
        "origins": "*"
    }
})

def get_database():
    con = sqlite3.connect("data.db")
    return con


app.register_blueprint(create_profiles_api(get_database))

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

@app.route('/api/my-shelf', methods=['GET', 'PUT'])
@require_auth
def my_shelf():
    import json
    uid = g.firebase_user['uid']
    entry = request.get_json(silent=True) if request.method == 'PUT' else None
    if request.method == 'PUT':
        if not isinstance(entry, dict) or entry.get('type') not in ('book', 'movie', 'tv'):
            return jsonify(error='Invalid media type.'), 400
        if any(not isinstance(entry.get(k), str) or not entry[k].strip()
               for k in ('title', 'creator')):
            return jsonify(error='A title and creator are required.'), 400
        rating = entry.get('rating')
        if rating is not None and (type(rating) is not int or not 1 <= rating <= 10):
            return jsonify(error='Invalid score.'), 400
        if any(entry.get(k) is not None and not isinstance(entry[k], str)
               for k in ('review', 'picture', 'status')):
            return jsonify(error='Invalid review fields.'), 400
        if entry.get('liked') is not None and type(entry['liked']) is not bool:
            return jsonify(error='Invalid reaction.'), 400
    con = get_database()
    try:
        with con:
            con.execute("""CREATE TABLE IF NOT EXISTS personal_shelf (
                uid TEXT NOT NULL, type TEXT NOT NULL, title TEXT NOT NULL,
                creator TEXT NOT NULL, entry TEXT NOT NULL,
                PRIMARY KEY(uid, type, title, creator))""")
            if request.method == 'PUT':
                con.execute("""INSERT INTO personal_shelf VALUES (?, ?, ?, ?, ?)
                    ON CONFLICT(uid,type,title,creator) DO UPDATE SET entry=excluded.entry""",
                    (uid, entry['type'], entry['title'], entry['creator'], json.dumps(entry)))
                return jsonify(saved=True)
            rows = con.execute('SELECT entry FROM personal_shelf WHERE uid=? ORDER BY rowid', (uid,))
            return jsonify([json.loads(row[0]) for row in rows])
    finally:
        con.close()

@app.route('/api/userHasReviewed', methods=['GET'])
def get_user_has_reviewed():
    user_name = request.args.get('Uname', '').strip()
    if not user_name:
        return jsonify(error='A user name is required.'), 400

    con = get_database()
    con.row_factory = sqlite3.Row
    cur = con.cursor()

    try:
        rows = cur.execute(
            """
            SELECT shelf.Uname, shelf.Mname, shelf.company,
                   movie.picture, movie.description, movie.release_date
            FROM userHasReviewed AS shelf
            JOIN movie
              ON movie.Mname = shelf.Mname
             AND movie.company = shelf.company
            WHERE shelf.Uname = ?
            """,
            (user_name,),
        ).fetchall()
    finally:
        con.close()

    return jsonify([
        {
            'Uname': row['Uname'],
            'Mname': row['Mname'],
            'company': row['company'],
            'picture': row['picture'],
            'description': row['description'],
            'release_date': row['release_date'],
        }
        for row in rows
    ])

@app.route('/api/userHasReviewed', methods=['POST'])
def add_user_has_reviewed():
    payload = request.get_json(silent=True)
    if not isinstance(payload, dict):
        return jsonify(error='Provide a user name, movie name, and company.'), 400

    user_name = payload.get('Uname')
    movie_name = payload.get('Mname')
    company = payload.get('company')
    if not isinstance(user_name, str) or not user_name.strip():
        return jsonify(error='A user name is required.'), 400
    if not isinstance(movie_name, str) or not movie_name.strip():
        return jsonify(error='A movie name is required.'), 400
    if not isinstance(company, str) or not company.strip():
        return jsonify(error='A movie company is required.'), 400

    user_name = user_name.strip()
    movie_name = movie_name.strip()
    company = company.strip()

    con = get_database()
    con.execute('PRAGMA foreign_keys = ON')
    try:
        with con:
            cur = con.cursor()
            movie = cur.execute(
                'SELECT 1 FROM movie WHERE Mname = ? AND company = ?',
                (movie_name.strip(), company.strip()),
            ).fetchone()
            if movie is None:
                return jsonify(error='Movie not found.'), 404

            cur.execute(
                'INSERT OR IGNORE INTO users (Uname) VALUES (?)',
                (user_name,),
            )

            cur.execute(
                'INSERT OR IGNORE INTO userHasReviewed (Uname, Mname, company) '
                'VALUES (?, ?, ?)',
                (user_name, movie_name, company),
            )
    finally:
        con.close()

    return jsonify(Uname=user_name, Mname=movie_name, company=company), 200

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
