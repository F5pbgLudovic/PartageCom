# ADR-0018 — EmuOverrun=yes sur l'extrémité HUBxx (côté hub4com)

Statut : accepté (précise ADR-0004)

## Contexte
Constat (v1.02) : si l'un des logiciels n'est pas lancé (ex. OpsLog), l'autre
(ex. HRD) ne reçoit plus rien de la radio. Le partage entier se fige tant que
le port virtuel inoccupé n'est pas ouvert.

Mécanisme : avec `EmuOverrun=no`, com0com fait attendre indéfiniment une
écriture sur HUBxx tant que personne n'a ouvert COMxx en face. hub4com
duplique chaque trame de la radio vers tous les ports : les écritures vers le
HUBxx orphelin s'accumulent dans sa file, et dès que cette file dépasse son
seuil (2/3 de `--write-limit`, 256 octets par défaut) hub4com applique un
contre-flux et **cesse de lire le port de la radio**. Plus rien ne circule
pour personne.

## Décision
Réglages asymétriques par paire :
- **COMxx (côté logiciel)** : `EmuBR=no,EmuOverrun=no` — inchangé, aucun octet
  envoyé par le logiciel vers la radio ne doit être perdu (ADR-0004).
- **HUBxx (côté hub4com)** : `EmuBR=no,EmuOverrun=yes` — ce que hub4com écrit
  vers un logiciel absent est jeté au lieu de rester en attente.

Complément (v1.04) : `EmuOverrun=yes` côté HUBxx n'a pas suffi en pratique.
hub4com relie par défaut chaque route de données à une route de **contrôle de
flux** : un port de destination dont la file d'écriture se remplit fait
suspendre la lecture du port source. On ajoute donc **`--no-default-fc-route=0:All`** à la
ligne hub4com : la radio est lue en permanence, et les octets destinés à un
port que personne ne lit sont simplement perdus au-delà de la file (256 octets
par défaut), sans effet sur les autres ports.

`Ensure-Pair` compare les deux extrémités à ces valeurs attendues (paramètre
absent = `no`) et corrige les paires existantes au démarrage du partage.

## Conséquences
- Un logiciel fermé ou jamais lancé n'empêche plus les autres de dialoguer
  avec la radio ; l'ouvrir ou le fermer en cours de partage est sans effet
  sur les autres.
- Le logiciel qui démarre ne reçoit plus un flot de données périmées
  accumulées pendant son absence.
- Risque résiduel : si un logiciel lit très lentement et que son tampon de
  réception se remplit, des octets peuvent être perdus côté HUBxx→COMxx (c'est
  l'effet redouté dans ADR-0004). À surveiller ; solution de repli si cela se
  produit : `--write-limit=0` sur les ports HUBxx dans la ligne hub4com (file
  illimitée, mais réapparition des données périmées à l'ouverture du port).
