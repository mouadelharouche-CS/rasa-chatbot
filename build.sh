#!/bin/bash
# Build script pour Render

echo "Building Rasa chatbot..."

# Install dependencies
pip install --upgrade pip
pip install -r requirements.txt

# Train the model
rasa train --data data --config config.yml --domain domain.yml --out models

echo "Build complete!"
