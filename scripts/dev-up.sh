
#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
    echo "Missing .env. Copy .env.example to .env first."
    exit 1
fi

docker compose up -d --wait --wait-timeout 300

bash scripts/create-topics.sh

echo "Local development environment is ready."
