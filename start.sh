#!/usr/bin/env bash
# Start ServerShield on macOS or Linux:  bash start.sh
set -e
cd "$(dirname "$0")"
PY="$(command -v python3 || command -v python || true)"
if [ -z "$PY" ]; then echo "Install Python 3.10 or newer: https://www.python.org/downloads/"; exit 1; fi
if [ ! -x .venv/bin/python ]; then
  echo "First run: setting up ServerShield (about a minute)..."
  "$PY" -m venv .venv
fi
.venv/bin/python -m pip install --quiet --disable-pip-version-check -r server/requirements.txt
PORT="${PORT:-5050}"   # macOS uses port 5000 for AirPlay
echo
echo "  ServerShield is running:  http://127.0.0.1:$PORT   (Ctrl+C to stop)"
echo
( sleep 3; (command -v open >/dev/null && open "http://127.0.0.1:$PORT") || (command -v xdg-open >/dev/null && xdg-open "http://127.0.0.1:$PORT") ) >/dev/null 2>&1 &
cd server && PORT="$PORT" exec ../.venv/bin/python app.py
