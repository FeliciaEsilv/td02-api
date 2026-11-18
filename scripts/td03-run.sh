#!/usr/bin/env bash
set -euo pipefail

# Chargement de l'environnement (dans scripts) et de la release (à la racine)
source "$(dirname "$0")/course-env.sh"
source "$(dirname "$0")/../release.env"

docker run -d \
  --name td03-postgres \
  --network td03-private \
  --label course.lab=TD03 \
  --label course.environment=course-lab \
  --mount type=volume,source=pg-data,target=/var/lib/postgresql/data \
  --mount type=volume,source=pg-secret,target=/run/secrets,readonly \
  --mount type=bind,source="$(pwd)/db/init",target=/docker-entrypoint-initdb.d,readonly \
  -e POSTGRES_PASSWORD_FILE=/run/secrets/db_password \
  -e POSTGRES_DB=delivery \
  -e POSTGRES_USER=postgres \
  --memory="512m" \
  --cpus="1.0" \
  postgres:15-alpine

# 2. Attente de la disponibilité de PostgreSQL
echo "=== En attente de PostgreSQL ==="
until docker exec td03-postgres pg_isready -U postgres > /dev/null 2>&1; do
  sleep 1
done
echo "PostgreSQL est prêt !"

# 3. Démarrage de l'API
echo "=== Démarrage de l'API ==="
docker run -d \
  --name td03-api \
  --network td03-private \
  --label course.lab=TD03 \
  --label course.environment=course-lab \
  --mount type=volume,source=pg-secret,target=/run/secrets,readonly \
  -e POSTGRES_PASSWORD_FILE=/run/secrets/db_password \
  -e DATABASE_HOST=td03-postgres \
  -e POSTGRES_DB=delivery \
  -e POSTGRES_USER=postgres \
  --memory="512m" \
  --cpus="1.0" \
  ${DELIVERY_API_IMAGE}