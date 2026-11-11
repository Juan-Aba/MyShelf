"""Unique public handles. Emails and credentials are never returned publicly."""
import json
import re
import sqlite3
from flask import Blueprint, g, jsonify, request
from firebase_authentication import require_auth


def create_profiles_api(get_database):
    api = Blueprint('profiles', __name__)

    def connect():
        con = get_database()
        con.row_factory = sqlite3.Row
        con.execute("""CREATE TABLE IF NOT EXISTS public_profiles (
            uid TEXT PRIMARY KEY,
            username TEXT NOT NULL UNIQUE COLLATE NOCASE)""")
        con.commit()
        return con

    @api.route('/api/profile', methods=['GET', 'PUT'])
    @require_auth
    def own_profile():
        uid = g.firebase_user['uid']
        con = connect()
        try:
            if request.method == 'GET':
                row = con.execute('SELECT username FROM public_profiles WHERE uid=?', (uid,)).fetchone()
                return jsonify(profile=dict(row) if row else None)
            data = request.get_json(silent=True)
            username = data.get('username') if isinstance(data, dict) else None
            if not isinstance(username, str) or not re.fullmatch(r'[A-Za-z0-9_]{3,20}', username):
                return jsonify(error='Use 3–20 letters, numbers, or underscores.'), 400
            username = username.lower()
            with con:
                existing = con.execute('SELECT username FROM public_profiles WHERE uid=?', (uid,)).fetchone()
                if existing:
                    if existing['username'] != username:
                        return jsonify(error='Your username is already set.'), 409
                else:
                    con.execute('INSERT INTO public_profiles(uid,username) VALUES (?,?)', (uid, username))
            return jsonify(profile={'username': username})
        except sqlite3.IntegrityError:
            return jsonify(error='That username is already taken.'), 409
        finally:
            con.close()

    @api.get('/api/profiles')
    def search():
        query = request.args.get('q', '').strip().lower()
        if not 2 <= len(query) <= 20:
            return jsonify(profiles=[])
        # Treat '_' as a literal, not a SQL LIKE wildcard.
        pattern = query.replace('!', '!!').replace('%', '!%').replace('_', '!_')
        con = connect()
        try:
            rows = con.execute(
                "SELECT username FROM public_profiles WHERE username LIKE ? ESCAPE '!' ORDER BY username LIMIT 30",
                (pattern + '%',)).fetchall()
            return jsonify(profiles=[dict(row) for row in rows])
        finally:
            con.close()

    @api.get('/api/profiles/<username>')
    def public_profile(username):
        con = connect()
        try:
            row = con.execute('SELECT uid,username FROM public_profiles WHERE username=? COLLATE NOCASE',
                              (username,)).fetchone()
            if row is None:
                return jsonify(error='Profile not found.'), 404
            exists = con.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name='personal_shelf'").fetchone()
            items = []
            if exists:
                for entry in con.execute('SELECT entry FROM personal_shelf WHERE uid=? ORDER BY rowid', (row['uid'],)):
                    data = json.loads(entry['entry'])
                    # Explicit public projection excludes arbitrary stored fields.
                    items.append({key: data.get(key) for key in
                        ('title', 'creator', 'type', 'picture', 'rating', 'review', 'status', 'liked')})
            return jsonify(username=row['username'], items=items)
        finally:
            con.close()

    return api
