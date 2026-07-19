#!/bin/sh
set -e

mkdir -p /app/models

if [ -z "$(find /app/models -maxdepth 1 -name '*.tar.gz' -print -quit)" ]; then
  rasa train --data data --config config.yml --domain domain.yml --out models
fi

exec rasa run --enable-api --cors "*" --debug --port 5005 --host 0.0.0.0
