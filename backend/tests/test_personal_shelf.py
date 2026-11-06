import os
import sqlite3
import tempfile
import unittest
from unittest.mock import patch

from database_api import app


class PersonalShelfTest(unittest.TestCase):
    def test_roundtrip_update_and_owner_isolation(self):
        with tempfile.TemporaryDirectory() as folder, patch(
            'database_api.get_database',
            side_effect=lambda: sqlite3.connect(os.path.join(folder, 'shelf.db'))
        ), patch('firebase_authentication.firebase_admin.get_app'), patch(
            'firebase_authentication.auth.verify_id_token'
        ) as verify:
            client = app.test_client()
            url = '/api/my-shelf'
            headers = {'Authorization': 'Bearer test'}
            verify.return_value = {'uid': 'one', 'email_verified': True}
            data = dict(title='Dune', creator='Denis Villeneuve', type='movie',
                        rating=7, review='My review', liked=False, status='Completed')
            self.assertEqual(client.put(url, json=data).status_code, 401)
            self.assertEqual(client.put(url, json=data, headers=headers).status_code, 200)
            self.assertEqual(client.get(url, headers=headers).json, [data])
            data['rating'] = 8
            self.assertEqual(client.put(url, json=data, headers=headers).status_code, 200)
            self.assertEqual(client.get(url, headers=headers).json, [data])
            verify.return_value = {'uid': 'two', 'email_verified': True}
            self.assertEqual(client.get(url, headers=headers).json, [])
