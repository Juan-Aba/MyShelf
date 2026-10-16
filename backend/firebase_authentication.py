"""Firebase authentication for the Flask API. Credentials stay on the server."""
from functools import wraps

import firebase_admin
from firebase_admin import auth
from flask import g, jsonify, request


def require_auth(view):
    @wraps(view)
    def wrapped(*args, **kwargs):
        header = request.headers.get('Authorization', '')
        if not header.startswith('Bearer ') or not header[7:].strip():
            return jsonify(error='Sign in to continue.'), 401
        try:
            try:
                firebase_admin.get_app()
            except ValueError:
                firebase_admin.initialize_app()
            claims = auth.verify_id_token(header[7:].strip(), check_revoked=True)
        except (auth.InvalidIdTokenError, auth.RevokedIdTokenError,
                auth.UserDisabledError, ValueError):
            return jsonify(error='Your session is invalid. Please sign in again.'), 401
        except Exception:
            # Fail closed if credentials or the verification service are unavailable.
            return jsonify(error='Authentication is temporarily unavailable.'), 503
        if not claims.get('email_verified', False):
            return jsonify(error='Verify your email to continue.'), 403
        g.firebase_user = claims
        return view(*args, **kwargs)
    return wrapped
