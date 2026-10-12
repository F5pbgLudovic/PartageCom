# ADR-0016 — Garde-fous au démarrage automatique

Statut : accepté

## Contexte
Panne vécue : liaison Bluetooth perdue (dongle vu « périphérique inconnu »),
hub4com ne démarre plus (« port radio déjà ouvert… »), nécessitant un
redémarrage du PC. Au redémarrage, le démarrage automatique relançait aussitôt
le partage et rejouait l'erreur. L'utilisatrice veut que, dans ce cas, la
fenêtre s'ouvre mais que le partage reste inactif.

## Décision
Deux garde-fous évalués au démarrage automatique (`/auto`), avant de lancer le
partage. Dans l'un ou l'autre cas : fenêtre visible (non réduite), partage
laissé INACTIF, message explicite dans le journal.

1. **Marque « problème »** : un fichier `PartageCOM.problem` (à côté du .bat)
   est écrit dès qu'un incident survient — échec de `Start-Partage` (port
   occupé, débit, hub4com qui sort aussitôt) ou arrêt inattendu de hub4com
   détecté par le timer. Il est effacé dès qu'un partage démarre correctement
   (`Clear-Problem` après `Set-Etat $true`) et sur un arrêt propre
   (`Stop-Partage`). S'il est présent au démarrage auto → partage inactif.
   Une réouverture auto (Soft-Reset) qui réussit efface la marque ; seule une
   panne non récupérée la laisse en place.

2. **Port de l'émetteur absent/changé** : si le port enregistré n'est plus
   dans `GetPortNames()` au démarrage auto → partage inactif. La liste des
   ports est rafraîchie pour que l'utilisatrice choisisse le bon. Le nouveau
   numéro n'est PAS deviné automatiquement (rien ne garantit lequel est la
   radio).

## Conséquences
- Après un incident ou un changement de port, le démarrage auto n'enchaîne plus
  l'erreur : il s'arrête, visible, en attente d'un clic sur MARCHE.
- Le fichier `PartageCOM.problem` est un marqueur d'exécution (comme le .log et
  le .json) : à ignorer par git (voir .gitignore).
