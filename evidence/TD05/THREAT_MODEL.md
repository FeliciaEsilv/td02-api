# Threat Model & Risk Assessment — TD05

## 1. Scope & Assets Analysis

Pour chaque actif critique de notre stack, nous identifions le chemin d'attaque, le cas d'abus potentiel, le contrôle de sécurité implémenté et le test de validation.

* **Actif 1 : Le Démon Docker (Docker Daemon)**
  * **Chemin d'attaque :** Un conteneur compromis accède au socket Docker pour lancer des conteneurs privilégiés sur l'hôte.
  * **Cas d'abus :** Élévation de privilèges complète et prise de contrôle de la machine hôte.
  * **Contrôle spécifique :** Absence totale de montage du socket Docker (`/var/run/docker.sock`) dans les conteneurs d'application et de proxy.
  * **Test de validation :** Vérification par inspection du fichier `compose.yaml` (absence de volume pointant vers le socket).

* **Actif 2 : Le Réseau de la Base de Données (Database Network)**
  * **Chemin d'attaque :** Un conteneur tiers ou le proxy tente d'intercepter les requêtes SQL entre l'API et PostgreSQL.
  * **Cas d'abus :** Vol ou manipulation des données sensibles en transit.
  * **Contrôle spécifique :** Isolation de PostgreSQL sur un réseau interne dédié (`delivery-internal`), inaccessible depuis l'extérieur ou le proxy.
  * **Test de validation :** Échec d'une tentative de connexion directe à PostgreSQL depuis le réseau externe ou le proxy.

* **Actif 3 : Le Fichier de Mot de Passe / Secrets**
  * **Chemin d'attaque :** Un processus malveillant lit en clair les identifiants de la base de données stockés dans l'environnement ou les fichiers de configuration.
  * **Cas d'abus :** Connexion non autorisée à la base de données.
  * **Contrôle spécifique :** Utilisation de montages en lecture seule (`ro`) pour les fichiers de configuration et secrets.
  * **Test de validation :** Tentative d'écriture ou de modification du fichier de secret dans le conteneur (doit retourner une erreur `Read-only file system`).

* **Actif 4 : Le Système de Fichiers de l'API / Proxy (Root Filesystem)**
  * **Chemin d'attaque :** Un attaquant exploitant une faille RCE (Remote Code Execution) dans l'API écrit des scripts malveillants ou modifie les binaires système.
  * **Cas d'abus :** Persistance d'un malware ou altération du code applicatif en cours d'exécution.
  * **Contrôle spécifique :** Système de fichiers racine monté en lecture seule (`read_only: true`), avec un stockage temporaire restreint (`/tmp`) si nécessaire.
  * **Test de validation :** Exécution d'une commande d'écriture à la racine du conteneur (ex: `touch /test.txt` doit échouer).

* **Actif 5 : L'Identité de l'Image (Image Integrity)**
  * **Chemin d'attaque :** Substitution de l'image de l'API par une version compromise contenant des portes dérobées (supply-chain attack).
  * **Cas d'abus :** Exécution de code non audité en production.
  * **Contrôle spécifique :** Utilisation d'empreintes numériques immuables (`digest SHA256`) dans le fichier de release (`release.env`) et vérification par script.
  * **Test de validation :** Le script de contrôle d'intégrité bloque le déploiement si le digest ne correspond pas exactement à la référence.

* **Actif 6 : Dépendance d'Exécution (Runtime Dependency / PostgreSQL Storage)**
  * **Chemin d'attaque :** Saturation ou corruption du stockage persistant de la base de données.
  * **Cas d'abus :** Déni de service (DoS) par perte de données ou indisponibilité du stockage.
  * **Contrôle spécifique :** Utilisation d'un volume Docker nommé sécurisé et isolé (`/var/lib/postgresql/data`) avec des droits stricts.
  * **Test de validation :** Le script de non-régression valide que les données persistent après un redémarrage complet des conteneurs.

---

## 2. Exemple Non Évalué (Non-Assessed Example)
* **Actif :** Page de documentation technique interne du projet.
* **Propriétaire :** Équipe DevOps / Sécurité.
* **Date de révision :** 2026-10-26.
* **Test de validation :** Vérification que le lien HTTP de la documentation résout toujours avec un code `200 OK`.

---

## 3. Observations de l'Hôte & Arbitrages (Tradeoffs)

* **Observations réelles sur l'hôte :** L'exécution de `docker compose ps` confirme que le proxy est strictement lié à l'interface de boucle locale (`127.0.0.1:8080`), empêchant toute exposition non désirée sur le réseau local ou public.
* **Arbitrage / Tradeoff justifié :** Bien que le verrouillage complet du système de fichiers en lecture seule renforce considérablement la sécurité contre les modifications malveillantes, cela nécessite d'allouer explicitement des volumes ou des dossiers temporaires (`/tmp`) en écriture pour les applications qui en ont besoin, augmentant légèrement la complexité de configuration du fichier Compose.