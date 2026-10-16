# Firebase setup for MyShelf

Home and Browse are public. My Shelf requires an account and a verified email. Firebase stores
credentials; usernames are display names (not unique handles). No passwords are
saved to SQLite. Existing SQLite demo users are not Firebase accounts.

## Activate authentication

1. Open https://console.firebase.google.com/ and create a MyShelf project.
2. In Authentication > Sign-in method, enable Email/Password.
3. Under Authentication > Settings > Authorized domains, add localhost for local
   testing and your deployed site's hostname. Configure the email templates there.
4. Install the Firebase CLI, run `firebase login`, then install FlutterFire:
   `dart pub global activate flutterfire_cli`.
5. In the MyShelf project folder, run:
   `flutterfire configure --platforms=web --project=YOUR_PROJECT_ID`.
   Allow it to replace `lib/firebase_options.dart`, which is currently an explicit
   unconfigured placeholder. The generated client identifiers are not admin secrets.
6. Run `flutter pub get` and `flutter run -d chrome`.
   On Windows, enable Developer Mode if Flutter reports missing symlink support.

For native targets, rerun FlutterFire with those platforms selected; this setup
has been prepared for the web app. Firebase Auth restores the browser session by
default. Logout replaces the app navigator so old pages cannot be reopened.

## Configure the existing Flask backend

Install dependencies with `python -m pip install -r backend/requirements.txt`.
Use credentials for the SAME Firebase project as the Flutter app. For local
server development, create a service-account JSON in Firebase Project settings >
Service accounts. Store it OUTSIDE this repository. Set
`GOOGLE_APPLICATION_CREDENTIALS` to its absolute path in the server environment.
Never put it in Flutter, browser code, Git, or chat. In hosting environments,
prefer the platform's application-default credentials.

Start the Flask server as before, and deploy these backend changes alongside the
Flutter changes. Its protected endpoints now require a valid Firebase ID token
and a verified email. Clients must send that token in the Authorization header.
The movie, book, and TV catalog GET endpoints are public; Flutter fetches them without a token.
The old users/password listing and arbitrary table endpoint have been removed.
`GET /api/me` returns only the authenticated user's basic identity.

The existing user relationship tables still use usernames. Before implementing
personal shelves or review writes, migrate ownership to Firebase UID and enforce
ownership on the server using `g.firebase_user['uid']`. Authentication alone does
not implement that unfinished persistence feature. The legacy SQLite password
column is unused by this integration; do not populate it with real passwords.

## Verification checklist with a configured project

- Create an account; mismatched passwords and invalid inputs must be rejected.
- Open My Shelf, send the verification email, open its link, then click “I have verified my email”.
- Confirm guests can open Home and Browse, but My Shelf opens login.
- Confirm signed-in users can open My Shelf and see their name/email.
- Refresh and confirm your session remains signed in.
- Log out, then use browser back: protected pages must not return.
- Log in with a wrong password and verify a friendly error appears.
- Request a password reset and complete it using the email link.
- Protected endpoint requests without a valid token return 401; unverified users get 403.
- Catalog requests without a token return 200 when the database is available.
- Confirm `/api/users` and arbitrary table paths return 404.

Real account/email tests require your Firebase project and backend credentials;
local automated tests do not prove email delivery or live project configuration.

