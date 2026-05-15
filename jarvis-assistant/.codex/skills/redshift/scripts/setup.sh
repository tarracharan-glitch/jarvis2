#!/bin/bash
# Setup script for Redshift skill

echo "Setting up Redshift skill dependencies..."

# Check if we're in a virtual environment
if [ -z "$VIRTUAL_ENV" ]; then
    echo "Installing dependencies with uv (system-wide)..."
    uv pip install --system psycopg2-binary python-dotenv
else
    echo "Installing dependencies in virtual environment..."
    uv pip install psycopg2-binary python-dotenv
fi

echo "Setup complete! Test with: python3 redshift.py list-schemas"
