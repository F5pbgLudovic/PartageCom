# ADR-0018 — Un logiciel non lancé ne doit pas figer le partage (EmuOverrun / EmuBR)

Statut : accepté (remplace les réglages de ADR-0004)

## Contexte
Constat (v1.02) : si l'un des logiciels n'est pas lancé (ex. OpsLog), l'autre
(ex. HRD) affiche la fréquence une fois puis se fige. Lancer le logiciel
manquant débloque immédiatement ; fermer l'un des deux fige l'autre.
« Réinitialiser la liaison » ne change rien.

C'est exactement le cas décrit dans la FAQ de com0com (ReadMe.txt, « My
application hangs during its startup when it sends anything to one paired COM
port. The only way to unhang it is to start [another program] connected to the
other paired COM port ») : avec `EmuOverrun=no` (défaut), une écriture vers une
extrémité dont la paire n'est ouverte par personne **reste en attente**
indéfiniment. hub4com écrit chaque trame de la radio vers HUB14 puis HUB15 ;
l'écriture vers le HUBxx orphelin ne se termine jamais et hub4com ne traite
plus rien pour personne.

Remède com0com (FAQ) : « enable receive buffer overrun for the **receiving**
port, and baud rate emulation for the **sending** port ». Le port récepteur est
COMxx (le logiciel y lit ce que hub4com a écrit sur HUBxx) ; l'émetteur est
HUBxx.

## Décision
Réglages asymétriques par paire :
- **COMxx (côté logiciel)** : `EmuBR=no,EmuOverrun=yes` — ce que hub4com
  envoie à un logiciel absent est jeté.
- **HUBxx (côté hub4com)** : `EmuBR=yes,EmuOverrun=no` — cadencement au débit
  du partage (38400 bauds : ~0,26 ms par octet, négligeable devant le
  Bluetooth), recommandé par la FAQ pour éviter des problèmes de contrôle de
  flux avec un récepteur en overrun.

`Ensure-Pair` compare les deux extrémités à ces valeurs attendues (paramètre
absent dans `setupc list` = `no`) et corrige les paires existantes au démarrage
du partage.

La ligne hub4com garde `--no-default-fc-route=0:All` (ajouté en v1.04) : sans
effet sur ce blocage (qui se produit dans com0com, pas dans la file de
hub4com), mais il évite qu'une destination lente suspende la lecture de la
radio.

## Historique des tentatives (v1.03 → v1.05)
- v1.03 : `EmuOverrun=yes` sur **HUBxx** → aucun effet. Erreur de côté :
  EmuOverrun concerne le tampon de **réception** du port sur lequel il est
  posé, donc il faut le mettre sur COMxx.
- v1.04 : `--no-default-fc` → option inexistante, hub4com quittait
  immédiatement ; corrigé en `--no-default-fc-route=0:All` → partage actif mais
  blocage inchangé.
- v1.05 : réglages ci-dessus, conformes à la FAQ com0com.

## Conséquences
- Un logiciel fermé ou jamais lancé n'empêche plus les autres de dialoguer
  avec la radio.
- Le logiciel qui démarre ne reçoit plus un flot de données périmées.
- Risque résiduel (celui qui avait motivé ADR-0004) : un logiciel qui lit trop
  lentement peut perdre des octets reçus. Si des trames tronquées
  réapparaissent, c'est ce réglage qu'il faut regarder ; mais revenir à
  `EmuOverrun=no` sur COMxx ramène le blocage décrit ici.
