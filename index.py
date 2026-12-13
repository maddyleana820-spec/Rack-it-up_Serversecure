"""Entry point for Vercel: it looks for a Flask `app` in index.py at the top of the project.

The real app lives in server/. Vercel's file system is read-only except /tmp, so the database goes there.
Set SECRET_KEY in the Vercel project's Environment Variables, or everyone is signed out on each cold start.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "server"))

if os.environ.get("VERCEL"):
    os.environ.setdefault("SERVERSHIELD_DB", "/tmp/servershield.db")
    os.environ.setdefault("TRUST_PROXY", "1")          # Vercel sits in front of the app

from app import app  # noqa: E402  (server/app.py)
