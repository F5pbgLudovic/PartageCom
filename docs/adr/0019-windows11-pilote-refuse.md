# ADR-0019 — Windows 11 refuse com0com 3.0.0.0 (signature croisée)

Statut : accepté (retrait de la règle proposé, explication en cas d'échec) ; second fournisseur
de ports : à l'étude

## Contexte
Retour d'un utilisateur (Windows 11, Secure Boot, VBS et HVCI actifs) : les paires
COMxx/HUBxx semblent créées, mais hub4com s'arrête (`CreateFile("\\.\HUB14") ERROR 2`).
Les périphériques `ROOT\COM0COM\*` sont en erreur 52, événements CodeIntegrity 3004
« file hash could not be found ». Le pilote com0com 3.0.0.0 est signé par CyberCircuits
(certificat échu en 2018) selon l'ancien programme de signature croisée.

Microsoft (page « The Windows Driver Policy ») : depuis la mise à jour d'avril 2026,
les pilotes de ce programme ne sont plus approuvés par défaut. Mode évaluation (audit)
puis mode application automatique après 250 h de fonctionnement et 3 redémarrages.
Seuls passent les pilotes signés WHCP ou présents sur une liste d'autorisation.
« Il n'existe actuellement aucun moyen de contourner la politique pour un pilote
individuel. » (aucun com0com signé WHCP n'existe : FAQ com0com).

## Décision (1.06, gardée telle quelle en 1.07)
1. PartageCOM détecte le cas (`Test-Com0comBloque` : périphérique ROOT\COM0COM en erreur,
   après création des paires) et affiche l'explication au lieu de lancer hub4com.
2. Il indique la seule voie officielle qui garde Secure Boot et HVCI : retirer la seule
   politique des pilotes cross-signés :
   `CiTool.exe --remove-policy "{8F9CB695-5D48-48D6-A329-7202B44607E3}"` puis redémarrer
   (Windows avec la mise à jour de juillet 2026 ou plus récente ; sinon procédure
   Microsoft avec Secure Boot coupé temporairement). PartageCOM la propose dans une boîte Oui/Non (`Autoriser-Com0com`), une seule fois, avec explication ;
   il ne la lance qu'après accord, jamais en démarrage automatique, puis propose le redémarrage.
   Si `CiTool.exe` est absent (Windows sans la mise à jour de juillet 2026), il affiche la procédure manuelle.

## Complément (1.07, 2026-12-28)
L'auteur tient à cet essai de retrait, qui marche chez certains utilisateurs. La 1.07 garde donc toutes les
étapes de la 1.06, dans le même ordre, et n'ajoute que ceci :
1. Retrait impossible (CiTool absent ou en échec), refusé par l'utilisateur, ou démarrage automatique :
   `Explique-Refus` ouvre une fenêtre à la place du message d'erreur. Elle dit ce qui s'est passé, puis donne
   deux solutions : se passer des ports virtuels, ou suivre la page de Microsoft.
2. Retrait réussi : la date est notée dans `PartageCOM.json` (`RegleRetiree`) tant que com0com est refusé.
   - Pas encore redémarré : PartageCOM demande seulement de redémarrer. Il faut « Redémarrer » : avec le démarrage
     rapide, « Arrêter » garde les pilotes en mémoire.
   - Redémarré, mais com0com encore refusé : l'explication s'affiche, et le clic suivant propose un nouvel essai.
   - com0com marche : la date est effacée et le journal le dit.
3. Une ligne vide est envoyée à CiTool : s'il attendait la touche Entrée, PartageCOM resterait figé, car sa console
   est masquée. Simple précaution : la documentation de CiTool ne parle pas d'une telle attente.
4. Le journal note la version de Windows, Secure Boot et les valeurs de
   `HKLM\SYSTEM\CurrentControlSet\Control\CI\WhqlOnlyEvaluation` (lecture seule).

Échec connu : code 1 de CiTool chez un utilisateur de HamRadioLink (même commande). La page de Microsoft (lue le
2026-12-28) passe par un autre chemin : date remise à zéro dans `WhqlOnlyEvaluation`, fichier de la règle supprimé
de la partition de démarrage, puis redémarrage. PartageCOM ne le fait pas : la fenêtre renvoie à cette page.

Essai : `tests/essai-refus.ps1`, refus simulé. JAMAIS essayé ici sur un vrai Windows 11 qui bloque com0com.

## Pistes écartées / à l'étude
- Aucun pilote de port virtuel gratuit et signé Microsoft confirmé (2026-12-17).
- VSerial (MIT, pilote UMDF) : signé par un certificat de test auto-signé qu'il ajoute aux
  racines de confiance ; installeur non signé ; 1 commit. Écarté.
- HHD Free Virtual Serial Ports : pilote en mode utilisateur, mais version gratuite limitée
  (pas de ports permanents ni de noms choisis, usage commercial interdit). Non retenu.
- SerialLoom / pilotes WHQL commerciaux : non vérifiés.

## Retour du correspondant (2026-12-18) - Windows 11 Famille
PartageCOM 1.06 FONCTIONNE chez lui, sans toucher aux politiques de sécurité :
- 6 périphériques com0com présents et OK (ROOT\COM0COM\0000/0001, 4 ports CNCA/CNCB), paires COM14/HUB14 et COM15/HUB15 ;
- `sc query com0com` : RUNNING ; `Win32_PnPSignedDriver` : oem96.inf signé Microsoft (WHCP), oem93/oem94.inf non signés ;
- `citool -lp` : « Cross Certificates ... Audit Policy » et « Windows Driver Policy » TOUJOURS appliquées (rien retiré).
Interprétation (non prouvée) : la politique est encore en mode audit (avant 250 h de marche et 3 redémarrages),
ou un pilote signé Microsoft a été retenu. Le bouton Autoriser-Com0com n'a donc PAS été exercé : il reste
non validé en mode application. Non vérifié : stabilité après redémarrage, pilote réellement chargé par périphérique,
cohabitation des anciens oem93/94 non signés.

## À faire
Redemander à ce correspondant, après plusieurs jours et redémarrages : `citool -lp`, état des ports (`Get-PnpDevice -Class CNCPorts`),
événements CodeIntegrity 3076/3077. Si l'erreur 52 apparaît, PartageCOM proposera le retrait (voir CLAUDE.md).
