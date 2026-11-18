#!/usr/bin/env bash
set -Eeuo pipefail

echo "Démarrage des tests de non-régression..."

# 1. Vérification de l'isolation réseau
echo "1. Vérification de l'isolation réseau..."
PROXY_PORT=$(docker compose -p docker-delivery port proxy 8080)
if [[ "$PROXY_PORT" != 127.0.0.1:* ]]; then
    echo "ERREUR : Le proxy est exposé sur $PROXY_PORT au lieu de 127.0.0.1" >&2
    exit 1
fi

# 2. Vérification de l'état de l'API et de la version
echo "2. Vérification de l'état de l'API et de la version..."
curl --fail --silent --show-error http://127.0.0.1:8080/healthz > /dev/null
curl --fail --silent --show-error http://127.0.0.1:8080/version > /dev/null

# 3. Vérification de la persistance des données du TD3
echo "3. Vérification de la persistance de l'item du TD3..."
# On interroge l'item 1 (ou la liste) via la route découverte dans l'API
curl --fail --silent --show-error http://127.0.0.1:8080/api/items/1 > /dev/null

echo "✅ Succès : Tous les tests de régression sont passés avec succès !"