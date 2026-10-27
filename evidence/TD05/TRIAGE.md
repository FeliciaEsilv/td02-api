* **Composant :** `bsdutils` (Vulnérabilités : CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410)
  * **Version actuelle :** `1:2.41.5-0+deb13u1`
  * **Version corrigée :** Aucune (pas de correctif mentionné par le scanner)
  * **Accessibilité :** Inaccessible. Ces vulnérabilités concernent l'escalade de privilèges via `mount` ou `nsenter` pour un utilisateur local. Notre conteneur s'exécute avec un utilisateur non-root (`api_user` UID 10001).
  * **Chemin d'attaque :** Un attaquant devrait d'abord compromettre l'API Python, obtenir un shell, puis tenter d'utiliser les utilitaires de `bsdutils` (comme `mount`).
  * **Décision (Disposition) :** Atténuer (Mitigate). L'exploitation est bloquée par nos défenses en profondeur (`CapDrop=ALL`, `no-new-privileges`, `ReadonlyRootfs`).
  * **Propriétaire :** Felicia
  * **Date de révision :** 2026-11-27
  * **Risque résiduel :** Faible. Les restrictions au niveau du noyau empêchent l'exploitation, même si le code vulnérable est présent dans l'image.