# MyShelf

This is the MyShelf project idea for our senior project class. This project's intended purpose is to create a media review website that merges elements from social media websites to provide a unique, interactive user environment.

This application uses dart to create a website front end users can interact with while relying on a flask api to provide the database of information that will be used by the website. Lastly, there is an NGROK tunnel used to link the Flask api to the dart website in order to ensure the data is properly relayed.

In order to run this application, you are required to simultaneously run these three process together. For the best result, open 3 terminals and run the following commands:

    python backend/database_api.py

    This will boot up the flask api that provides access to the database

Next:
    ngrok http 5000

    This will boot up the NGROK tunnel, allowing the dart website to access the information in the flask api

Finally:
    ./run.sh

    This will boot up the dart website and allow you to view said website and how the different elements interact.

## Account authentication

Before starting the app, complete [Firebase setup](docs/firebase-setup.md).
Home and Browse are public. My Shelf requires email/password login and email verification. Protected Flask API endpoints
require matching Firebase server credentials and validate each user's token.
Install its dependencies with `python -m pip install -r backend/requirements.txt`.


## Public usernames and user search

New accounts enter a username at signup and confirm its unique availability after
email verification. Existing verified accounts must choose a username the next
time they enter the app. Handles use 3–20 ASCII letters, digits, or underscores;
they are stored lowercase and cannot be claimed by two accounts. Display names
are not automatically treated as claimed usernames.

Home > Find people searches username prefixes (minimum two characters, maximum
30 results). Public profiles expose usernames and UID-owned shelf entries,
including ratings, reviews, status, and reactions. They never return email
addresses, tokens, or Firebase UIDs. Legacy username-based shelf entries still
appear for the owner; save them using the new shelf flow to make them available
on the public profile. Existing UID-owned entries do not need migration.

Deploy backend/profiles_api.py alongside database_api.py, then restart Flask.
The public_profiles table is created automatically in the same data.db database.
Firebase Admin configuration is required for claiming/checking your own username.
Until the backend is updated, signed-in verified users will see a retry screen.
The browser and server must be deployed together.
