import json
import os
import sqlite3
import tempfile
import unittest
from unittest.mock import patch
from database_api import app

class ProfilesTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        path = os.path.join(self.tmp.name, 'data.db')
        # The blueprint captures get_database; override its sqlite connection.
        original = sqlite3.connect
        self.db = patch('database_api.sqlite3.connect', side_effect=lambda _: original(path))
        self.db.start()
        self.addCleanup(self.db.stop)
        self.app_patch = patch('firebase_authentication.firebase_admin.get_app')
        self.app_patch.start()
        self.addCleanup(self.app_patch.stop)
        self.token = patch('firebase_authentication.auth.verify_id_token')
        self.verify = self.token.start()
        self.addCleanup(self.token.stop)
        self.verify.return_value = {'uid': 'alice-id', 'email_verified': True}
        self.client = app.test_client()
        self.headers = {'Authorization': 'Bearer token'}

    def claim(self, username):
        return self.client.put('/api/profile', json={'username': username}, headers=self.headers)

    def test_missing_existing_user_must_claim(self):
        self.assertEqual(self.client.get('/api/profile', headers=self.headers).json, {'profile': None})
        self.assertEqual(self.claim('Alice').json, {'profile': {'username': 'alice'}})
        self.assertEqual(self.client.get('/api/profile', headers=self.headers).json['profile']['username'], 'alice')
        self.assertEqual(self.claim('alice').status_code, 200)

    def test_unique_case_insensitive_and_auth_required(self):
        self.assertEqual(self.client.put('/api/profile', json={'username': 'alice'}).status_code, 401)
        self.assertEqual(self.claim('Alice').status_code, 200)
        self.verify.return_value = {'uid': 'bob-id', 'email_verified': True}
        self.assertEqual(self.claim('ALICE').status_code, 409)
        self.assertEqual(self.claim('a b').status_code, 400)
        self.assertEqual(self.claim('a' * 21).status_code, 400)
        self.assertEqual(self.claim('bob').status_code, 200)

    def test_public_search_and_shelf_exclude_private_fields(self):
        self.claim('Alice')
        data = dict(title='A title', creator='A creator', type='book', rating=8,
                    review='My real review', email='private@example.com', uid='secret')
        self.client.put('/api/my-shelf', headers=self.headers, json=data)
        self.assertEqual(self.client.get('/api/profiles?q=AL').json, {'profiles': [{'username': 'alice'}]})
        profile = self.client.get('/api/profiles/alice').json
        self.assertEqual(profile['username'], 'alice')
        self.assertEqual(profile['items'][0]['review'], 'My real review')
        self.assertNotIn('private@example.com', json.dumps(profile))
        self.assertNotIn('secret', json.dumps(profile))
        self.assertNotIn('alice-id', json.dumps(profile))
        self.assertEqual(self.client.get('/api/profiles/nobody').status_code, 404)

    def test_literal_underscore_does_not_match_any_character(self):
        self.claim('a_b')
        self.verify.return_value = {'uid': 'other-id', 'email_verified': True}
        self.claim('axb')
        self.assertEqual(self.client.get('/api/profiles?q=a_').json, {'profiles': [{'username': 'a_b'}]})
