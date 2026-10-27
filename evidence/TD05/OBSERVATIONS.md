* **Heure UTC actuelle :** 2026-10-27 19:33:00 UTC
* **Version Docker :** 29.8.0
* **Digest scanné/exécuté :** `sha256:7f63d2d83a0595bb19b5310e731baa6cf45412b1401e0dfba3b73dac279c79c1`
* **Statut de la base de données du scanner :** Trivy v0.73.0 (Scan effectué le 2026-10-26)
* **Hachages SBOM/Scan :** 
  * `98b94163fbecb9562cb15dc6638b376dc275551b509ae62197007115dad1c167  evidence/TD05/sbom.cdx.json`
  * `1785c8ccfbd3fabd4ad94ffd25d5acac3a6bc6e20fcca58a30b670b00e8ddc47  evidence/TD05/vulnerabilities.json`
* **Décision de Triage & Expiration :** Vulnérabilités `bsdutils` atténuées par l'isolation Docker. Valide jusqu'au 2026-11-27.
* **Contrôles API/Proxy :** Actifs (`ReadonlyRootfs=true`, `CapDrop=["ALL"]`, `security=["no-new-privileges:true"]`)
* **Résultats des actions (autorisées/refusées) :** 
  * Création de fichier root bloquée : `exit_code=1`
  * Tests fonctionnels applicatifs post-blocage : PASS
* **Résultats de restauration (Recovery outputs) :** Le redéploiement de la définition `known-good-sha` puis le retour à la version durcie ont réussi. Les tests `smoke.sh` et de régression sont passés avec succès.
* **Limitation restante :** Le démon Docker s'exécute en tant que root sur la machine hôte. Une compromission critique au niveau de ce démon reste un risque résiduel.