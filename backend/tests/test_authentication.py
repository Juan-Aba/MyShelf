from contextlib import closing
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from firebase_admin import auth
from database_api import app


class AuthenticationTests(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()

    def test_all_existing_data_routes_require_login(self):
        for path in ['reviews', 'me',
                     'userHasWrittenReview']:
            with self.subTest(path=path):
                self.assertEqual(self.client.get('/api/' + path).status_code, 401)

    def test_adding_a_movie_requires_a_user_name(self):
        response = self.client.post('/api/userHasReviewed', json={
            'Mname': 'Example Movie',
            'company': 'Example Studio',
        })
        self.assertEqual(response.status_code, 400)

    @patch('database_api.get_database')
    def test_catalog_is_public(self, database):
        database.return_value.cursor.return_value.fetchall.return_value = []
        for path in ['movies', 'books', 'tvshows']:
            with self.subTest(path=path):
                response = self.client.get('/api/' + path)
                self.assertEqual(response.status_code, 200)
                self.assertEqual(response.json, [])
    def test_sensitive_routes_are_removed(self):
        for path in ['users', 'sqlite_master', 'unknown_table']:
            self.assertEqual(self.client.get('/api/' + path).status_code, 404)

    @patch('firebase_authentication.firebase_admin.get_app')
    @patch('firebase_authentication.auth.verify_id_token')
    def test_verified_user_gets_only_own_identity(self, verify, get_app):
        verify.return_value = {'uid': 'alice', 'email_verified': True,
                               'email': 'alice@example.com', 'name': 'Alice'}
        response = self.client.get('/api/me', headers={'Authorization': 'Bearer valid'})
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json['uid'], 'alice')
        self.assertNotIn('password', response.json)
        verify.assert_called_once_with('valid', check_revoked=True)

    @patch('firebase_authentication.firebase_admin.get_app')
    @patch('firebase_authentication.auth.verify_id_token')
    def test_unverified_user_is_rejected(self, verify, get_app):
        verify.return_value = {'uid': 'alice', 'email_verified': False}
        self.assertEqual(self.client.get('/api/me', headers={
            'Authorization': 'Bearer unverified'}).status_code, 403)

    @patch('firebase_authentication.firebase_admin.get_app')
    @patch('firebase_authentication.auth.verify_id_token')
    def test_invalid_token_is_rejected(self, verify, get_app):
        verify.side_effect = auth.InvalidIdTokenError('invalid')
        self.assertEqual(self.client.get('/api/me', headers={
            'Authorization': 'Bearer invalid'}).status_code, 401)

    @patch('firebase_authentication.firebase_admin.get_app')
    @patch('firebase_authentication.auth.verify_id_token')
    def test_verification_outage_fails_closed(self, verify, get_app):
        verify.side_effect = RuntimeError('unavailable')
        self.assertEqual(self.client.get('/api/me', headers={
            'Authorization': 'Bearer token'}).status_code, 503)

    def test_browser_preflight_does_not_require_token(self):
        response = self.client.options('/api/movies', headers={
            'Origin': 'http://localhost:3000',
            'Access-Control-Request-Method': 'GET',
            'Access-Control-Request-Headers': 'authorization',
        })
        self.assertEqual(response.status_code, 200)
        self.assertIn('authorization', response.headers.get(
            'Access-Control-Allow-Headers', '').lower())

    def test_user_has_reviewed_publicly_returns_only_requested_users_movies(self):
        with tempfile.TemporaryDirectory() as directory:
            database_path = Path(directory) / 'data.db'
            with closing(sqlite3.connect(database_path)) as con, con:
                con.executescript("""
                    PRAGMA foreign_keys = ON;
                    CREATE TABLE movie (
                        Mname TEXT,
                        company TEXT,
                        picture TEXT,
                        description TEXT,
                        release_date TEXT,
                        PRIMARY KEY (Mname, company)
                    );
                    CREATE TABLE users (
                        Uname TEXT UNIQUE,
                        email TEXT,
                        picture TEXT,
                        password TEXT
                    );
                    CREATE TABLE userHasReviewed (
                        Uname TEXT,
                        Mname TEXT,
                        company TEXT,
                        PRIMARY KEY (Uname, Mname, company),
                        FOREIGN KEY (Uname) REFERENCES users(Uname),
                        FOREIGN KEY (Mname, company)
                            REFERENCES movie(Mname, company)
                    );
                    INSERT INTO movie (Mname, company)
                    VALUES ('Example Movie', 'Example Studio');
                """)
                con.execute(
                    'UPDATE movie SET picture = ?, description = ?, '
                    'release_date = ? WHERE Mname = ?',
                    ('cover.jpg', 'Example description', '2020',
                     'Example Movie'),
                )

            with patch('database_api.get_database',
                       side_effect=lambda: sqlite3.connect(database_path)):
                response = self.client.post(
                    '/api/userHasReviewed',
                    json={
                        'Mname': 'Example Movie',
                        'company': 'Example Studio',
                        'Uname': 'Alice',
                    },
                )

            self.assertEqual(response.status_code, 200)
            self.assertEqual(response.json, {
                'Uname': 'Alice',
                'Mname': 'Example Movie',
                'company': 'Example Studio',
            })
            with closing(sqlite3.connect(database_path)) as con, con:
                self.assertEqual(
                    con.execute(
                        'SELECT Uname, Mname, company FROM userHasReviewed'
                    ).fetchone(),
                    ('Alice', 'Example Movie', 'Example Studio'),
                )
                self.assertEqual(
                    con.execute(
                        'SELECT Uname, email FROM users'
                    ).fetchone(),
                    ('Alice', None),
                )
                con.execute(
                    'INSERT INTO users (Uname) VALUES (?)', ('Bob',)
                )
                con.execute(
                    'INSERT INTO userHasReviewed (Uname, Mname, company) '
                    'VALUES (?, ?, ?)',
                    ('Bob', 'Example Movie', 'Example Studio'),
                )

            with patch('database_api.get_database',
                       side_effect=lambda: sqlite3.connect(database_path)):
                response = self.client.get(
                    '/api/userHasReviewed',
                    query_string={'Uname': 'Alice'},
                )
            self.assertEqual(response.status_code, 200)
            self.assertEqual(response.json, [{
                'Uname': 'Alice',
                'Mname': 'Example Movie',
                'company': 'Example Studio',
                'picture': 'cover.jpg',
                'description': 'Example description',
                'release_date': '2020',
            }])


if __name__ == '__main__':
    unittest.main()

