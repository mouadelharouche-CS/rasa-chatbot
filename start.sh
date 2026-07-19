#!/bin/bash
# Start script pour Render

echo "Starting Rasa server..."
python -m rasa run --enable-api --cors "*" --port 5005
