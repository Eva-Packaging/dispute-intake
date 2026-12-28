
#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

for topic in dispute-events dispute-events.DLT; do
    docker compose exec -T kafka \
        /opt/kafka/bin/kafka-topics.sh \
        --bootstrap-server localhost:29092 \
        --create \
        --if-not-exists \
        --topic "$topic" \
        --partitions 1 \
        --replication-factor 1
done

echo "Kafka topics created successfully."
