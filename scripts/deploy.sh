#!/usr/bin/env bash
set -Eeuo pipefail

IMAGE_REF="${1:-}"

# Contrat : n'accepter qu'un "digest" GHCR immuable
case "$IMAGE_REF" in
  ghcr.io/*@sha256:*)
    echo "Image valide détectée : $IMAGE_REF"
    ;;
  *)
    echo "ERROR: Only immutable GHCR digests are allowed" >&2
    exit 1
    ;;
esac

# (La suite de la logique de déploiement et de vérification sera 
# exécutée ici si l'image est valide)