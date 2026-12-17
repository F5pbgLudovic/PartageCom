# PartageCOM

Partage d'un port série physique (émetteur radio) vers plusieurs ports série
virtuels, pour piloter la même radio depuis HRD, OpsLog, WSJT-X… en même temps.
Fichier unique auto-contenu (com0com + hub4com embarqués). Indicatif : F5PBG.

## Utilisation
Télécharger `PartageCOM.bat` (onglet *Releases*) et double-cliquer dessus,
accepter l'élévation, choisir le port de l'émetteur, les ports virtuels et le
débit, puis MARCHE. Windows 10 ou 11.

## Windows 11 (depuis avril 2026)
Windows 11 ne fait plus confiance à l'ancien pilote com0com (signature croisée).
Si c'est votre cas, PartageCOM le détecte et propose en une seule boîte
Oui/Non de retirer **uniquement** la règle Windows qui le bloque (Secure Boot et
intégrité de la mémoire restent actifs), puis de redémarrer. Cette étape n'a pas
encore été validée sur un Windows 11 en mode application : retours bienvenus.
Détail : `docs/adr/0019-windows11-pilote-refuse.md`.

## Développement
- Éditer `src/gui.ps1`.
- `python build.py` → régénère `dist/PartageCOM.bat`.
- Lire `CLAUDE.md` (reprise rapide, conventions, pièges) et `docs/adr/` (décisions).

## English summary
PartageCOM shares one physical serial port (the transceiver CAT port) with several
virtual COM ports so that HRD, OpsLog, WSJT-X… can control the same radio at once.
Single self-contained file (com0com + hub4com embedded). Download `PartageCOM.bat`
from *Releases*, double-click, accept elevation, pick the radio port, the virtual
ports and the baud rate, then press MARCHE (start). Windows 10/11.
Windows 11 note (April 2026 onwards): Windows no longer trusts the legacy
cross-signed com0com driver. PartageCOM detects this and offers, in one Yes/No
box, to remove only the Windows policy that blocks it (Secure Boot and memory
integrity stay on), then to restart. Not yet validated on a Windows 11 machine in
enforcement mode; feedback welcome. See `docs/adr/0019-windows11-pilote-refuse.md`.
For developers: edit `src/gui.ps1`, run `python build.py`, read `CLAUDE.md`
(quick resume section) and `docs/adr/`.

73 de F5PBG
