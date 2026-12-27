#!/bin/sh
# Run the Dickgang agent on a Fly Sprite (or anywhere with python3).
exec python3 "$(dirname "$0")/app.py"
