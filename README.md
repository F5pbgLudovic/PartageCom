# PartageCOM

Partage d'un port série physique (émetteur radio) vers plusieurs ports série
virtuels, pour piloter la même radio depuis HRD, OpsLog, WSJT-X… en même temps.
Fichier unique auto-contenu (com0com + hub4com embarqués). Indicatif : F5PBG.

## Utilisation
Télécharger `PartageCOM.bat` (onglet *Releases*) et double-cliquer dessus,
accepter l'élévation, choisir le port de l'émetteur, les ports virtuels et le
débit, puis MARCHE. Windows 10 ou 11.

## Windows 11 (depuis avril 2026)
Windows 11 bloque peu à peu les anciens pilotes, dont com0com, nécessaire aux
ports virtuels. Si c'est votre cas, PartageCOM le détecte et propose en une seule
boîte Oui/Non de retirer **uniquement** la règle Windows qui le bloque, puis de
redémarrer. Secure Boot et l'intégrité de la mémoire restent actifs, mais
Microsoft prévient que l'ordinateur est alors moins bien protégé.

Ce retrait marche chez certains utilisateurs, pas chez tous. S'il échoue,
PartageCOM dit pourquoi et donne deux solutions :

1. **Sans rien changer à Windows** : se passer des ports virtuels. Certains
   logiciels savent partager le poste par OmniRig, ou par le réseau de
   l'ordinateur (adresse 127.0.0.1) quand le logiciel qui tient le poste a un
   serveur, comme HamRadioLink.
2. **Garder les ports virtuels** : désactiver vous-même ce blocage, en suivant la
   [page de Microsoft](https://support.microsoft.com/fr-fr/windows/hardware/drivers/the-windows-driver-policy).

Pour signaler un échec, joindre le fichier `PartageCOM.log`, créé à côté de
`PartageCOM.bat`. Détail : `docs/adr/0019-windows11-pilote-refuse.md`.

## Mettre à jour
Remplacer l'ancien `PartageCOM.bat` par le nouveau, au même endroit et sous le même
nom : les réglages et le démarrage automatique sont gardés. Là où PartageCOM marche
déjà, la 1.07 fonctionne exactement comme la 1.06.

## Développement
- Éditer `src/gui.ps1`.
- `python build.py` → régénère `dist/PartageCOM.bat`.
- `tests/essai-refus.ps1` → essai du refus de com0com, entièrement simulé.
- Lire `CLAUDE.md` (reprise rapide, conventions, pièges) et `docs/adr/` (décisions).

## English summary
PartageCOM shares one physical serial port (the transceiver CAT port) with several
virtual COM ports so that HRD, OpsLog, WSJT-X… can control the same radio at once.
Single self-contained file (com0com + hub4com embedded). Download `PartageCOM.bat`
from *Releases*, double-click, accept elevation, pick the radio port, the virtual
ports and the baud rate, then press MARCHE (start). Windows 10/11.

**Windows 11 (April 2026 onwards):** Windows gradually blocks older drivers, and
com0com, which provides the virtual ports, is one of them. PartageCOM detects this
and offers, in one Yes/No box, to remove only the Windows policy that blocks it,
then to restart. Secure Boot and memory integrity stay on, but Microsoft warns that
the computer is then less protected. The removal works for some users, not for all.
If it fails, PartageCOM says why and gives two ways out:

1. **Without changing Windows:** do without virtual ports. Some programs can share
   the radio through OmniRig, or over the computer's own network (address
   127.0.0.1) when the program that holds the radio has a server, as HamRadioLink
   does.
2. **Keeping the virtual ports:** turn this block off yourself, following
   [Microsoft's page](https://support.microsoft.com/en-us/windows/hardware/drivers/the-windows-driver-policy).

To report a failure, attach `PartageCOM.log`, created next to `PartageCOM.bat`. See
`docs/adr/0019-windows11-pilote-refuse.md` (in French).

**Updating:** replace the old `PartageCOM.bat` with the new one, in the same folder
and under the same name; settings and automatic start are kept. Where PartageCOM
already works, 1.07 behaves exactly like 1.06.

For developers: edit `src/gui.ps1`, run `python build.py`, read `CLAUDE.md`
(quick resume section) and `docs/adr/`.

73 de F5PBG
