# CHAT.md — historique des échanges

Journal chronologique des demandes et de ce qui a été fait. Les décisions
d'architecture correspondantes sont dans `docs/adr/`.

1. **Explication de com0com + usage avec HRD et OpsLog.**
   Rappel du rôle de com0com (paires de ports série virtuels) et de la
   nécessité de hub4com pour partager un port physique vers deux logiciels.
   → ADR-0003.

2. **« Je n'ai besoin que de hub4com ? »**
   Non : hub4com ne crée pas de ports, com0com reste requis. Explication du
   montage paire par paire (COMxx côté logiciel, HUBxx côté hub4com).

3. **Premiers .bat.** Création des ports (COM14↔HUB14, COM15↔HUB15) + partage
   de COM5. D'abord deux fichiers, puis un seul .bat auto-élévé.

4. **Débit réglé à 38400.**

5. **Où télécharger com0com/hub4com + config.** Liens SourceForge et miroir
   GitHub ; version signée obligatoire. → ADR-0006.

6. **Application intégrée** avec sélection de port, débit, bouton MARCHE/ARRÊT.
   Interface PowerShell/WinForms. → ADR-0002.

7. **Tout dans un seul fichier cliquable.** Embarquement base64 de com0com
   (x64/x86) et hub4com dans le .bat. → ADR-0001.

8. **Ajout de l'indicatif F5PBG** dans l'interface (coin de fenêtre, titre,
   boîtes d'erreur).

9. **« Je n'ai plus rien à télécharger ? »** Confirmé.

10. **Erreur `SetupOpenInfFile(...com0com.inf) ERROR: 2`.** Diagnostic : setupc
    doit tourner dans son dossier. → ADR-0005.

11. **Antivirus (Bitdefender) bloque.** Faux positif ; exclusions + exécution
    en mémoire. → ADR-0007.

12. **Fenêtre qui se ferme aussitôt.** Ajout d'un journal fichier, erreurs
    visibles, exécution en mémoire sans fichier temporaire.

13. **Laisser com0com.sys dans System32 ?** Oui (inerte, le vrai pilote est
    dans `drivers\`).

14. **Ça marche.** Paires créées, hub4com actif.

15. **Ports 14/15 absents du Gestionnaire.** Normal (catégorie « com0com -
    serial port emulators »).

16. **COM14 absent de HRD.** Redémarrer HRD, vérifier GetPortNames, saisie
    manuelle possible ; option « use Ports class ».

17. **Lancement à chaque redémarrage ?** Oui pour hub4com ; proposition de
    démarrage automatique.

18. **Démarrage automatique** via tâche planifiée (admin, `/auto`, fenêtre
    réduite).

19. **Exclusions antivirus** (fichier .bat + dossier com0com) ; les exceptions
    System32 étaient une fausse piste.

20. **3e, puis 4e et 5e ports virtuels** optionnels (0 = aucun).

21. **Listes déroulantes filtrées** : exclure < COM11, ports physiques déjà
    pris, le port radio, les doublons ; menu pour les ports.

22. **Déconnexions OpsLog avec 15/16.** Correctif `EmuOverrun=no`. → ADR-0004.

23. **FT-2000 en direct (pas OmniRig).** Appliquer le correctif ; conseils
    CAT RTS / polling.

24. **Voyant vert/rouge** à côté du port émetteur (ajouté, puis synchronisé
    30 s, puis agrandi/jaune clignotant, puis supprimé — voir plus bas).

25. **Réactivité / EmuBR.** Passage EmuBR=no envisagé, annulé puis rétabli par
    la suite pour la latence. → ADR-0004.

26. **Surveillance + redémarrage Bluetooth** si perte, avec case « Surveiller »
    et champ périphérique. Détection d'abord par état du port, puis dongle.

27. **30 s au lieu de 3 s** pour la surveillance.

28. **Exe illisible ?** Expliqué : PS2EXE n'offre pas de vraie protection et
    aggrave l'antivirus ; proposition déclinée.

29. **Détection du dongle USB parent** (`Get-UsbAncestor`), bouton « Détecter »
    qui remplit la case ; choix direct si un seul candidat ; filtrage sur le
    port COM sélectionné. → ADR-0009.

30. **Détection auto au clic sur « Surveiller ».**

31. **USBDeview mal appelé** (guillemets cassés) → arguments en tableau.
    Détection fiabilisée. → ADR-0009.

32. **Le voyant reste vert** même dongle coupé : l'état PnP ne bouge pas.
    Bascule sur l'état du dongle, puis journalisation de diagnostic.

33. **Preuve par le journal** : port, périphérique et dongle restent « OK »
    liaison coupée. La vraie panne est une connexion RFCOMM figée ;
    arrêt/marche la rétablit. → ADR-0008.

34. **Sonde CAT** (port dédié, commande `ID;`) : fonctionne mais ralentit la
    liaison → **abandonnée**. → ADR-0008.

35. **Repli** : suppression de toute vérification périodique. Bouton de
    réouverture + réouverture auto si hub4com meurt ; voyant simplifié.

36. **Suppression du voyant** (il ne variait plus) et accents dans les
    libellés → encodage UTF-8 sans BOM. → ADR-0013, ADR-0014.

37. **Case « Surveiller » retirée** : réouverture auto rendue permanente ;
    champ périphérique conservé.

38. **Latence** : EmuBR=no appliqué partout. **Réinitialisation automatique
    Bluetooth** (case + menu 1–12 h) ajoutée (cycle dongle 20 s à l'origine).
    → ADR-0004.

39. **Titre de fenêtre** : `PartageCOM V1.00 @F5PBG 2026 - Partage de port
    série`.

40. **Croix de fermeture** : réduit si partage actif, ferme sinon. → ADR-0011.

41. **Réinit. automatique = bouton manuel.** La réinit. programmée fait
    désormais strictement la réouverture du port. → ADR-0010.

42. **Journal de la réinit. auto** visible dans la fenêtre et dans
    `PartageCOM.log`.

43. **Rétention du journal : 7 jours.** `Prune-Log` au démarrage. → ADR-0012.

44. **Mise en place du dépôt git**, de ce CHAT.md, des ADR et de CLAUDE.md.

## Suite (après v1.00)

45. **Priorité / lenteur au-delà de 2 ports.** Explication : pas de priorité
    possible (hub4com ne fait pas d'arbitrage, la radio traite une requête à la
    fois) ; seul levier = brider le polling des logiciels secondaires
    (surtout HRD). Aucune modification du soft.

46. **Fonctionnement hors Internet.** Confirmé : le .bat est 100 % autonome.

47. **Case « Garder la fenêtre au premier plan »** (TopMost), mémorisée.
    → ADR-0015.

48. **Réglages de hauteur de fenêtre / position de « F5PBG »** pour garder la
    signature visible.

49. **Boîte de sélection (Détecter) forcée au premier plan.** → ADR-0015.

## Suite (v1.02)

50. **Panne liaison Bluetooth « périphérique inconnu ».** Question (sans
    modif) : dongle perdu au niveau USB, hub4com ne démarre plus ; réponse :
    rebrancher le dongle ou redémarrer, aucun logiciel ne peut forcer Windows
    à réinstaller un périphérique perdu.

51. **Garde-fous au démarrage automatique.** Si un problème est survenu au
    dernier fonctionnement, ou si le port de l'émetteur n'est plus présent
    (disparu/changé), le démarrage auto ouvre la fenêtre mais laisse le
    partage INACTIF, avec message. → ADR-0016.

## Suite (v1.02, complément)

52. **Bouton « Désactivé » pour les ports optionnels 3/4/5.** Permet de couper
    un port optionnel tout en gardant son numéro COM affiché (plus besoin de
    repasser par « Aucun »). Rouge = coupé ; visible seulement si un COM est
    choisi. Menus décalés à gauche pour insérer la colonne de boutons, sans
    agrandir la fenêtre. → ADR-0017.

## Suite (v1.03)

53. **HRD se fige quand OpsLog n'est pas lancé.** Cause : avec
    `EmuOverrun=no` des deux côtés, l'écriture de hub4com vers le HUBxx dont
    le COMxx n'est ouvert par personne reste en attente ; la file d'écriture
    se remplit et hub4com cesse de lire la radio → plus rien pour aucun
    logiciel. Correctif : `EmuOverrun=yes` sur l'extrémité HUBxx seulement
    (COMxx reste en `no`), `Ensure-Pair` corrige les paires existantes au
    démarrage. → ADR-0018.

## Suite (v1.04)

54. **Toujours figé après v1.03** (vérifié dans les deux sens : HRD seul ou
    OpsLog seul). Le réglage com0com ne suffit pas : c'est le contrôle de flux
    par défaut de hub4com qui suspend la lecture de la radio quand une
    destination n'écoule pas. Ajout de `--no-default-fc-route=0:All` dans la ligne
    hub4com. → ADR-0018 (complément).

## Suite (v1.05)

55. **Toujours figé après v1.04** (HRD seul : fréquence affichée une fois puis
    plus rien ; lancer OpsLog débloque ; « Réinitialiser la liaison » sans
    effet). C'est le cas de la FAQ com0com « My application hangs… » : il
    faut `EmuOverrun=yes` sur le port **récepteur**, c'est-à-dire COMxx (côté
    logiciel), et non HUBxx comme fait en v1.03 ; et `EmuBR=yes` sur le port
    émetteur HUBxx. → ADR-0018 réécrit, ADR-0004 remplacé.

## Suite (v1.06)

56. **Windows 11 refuse com0com** (retour utilisateur : erreur 52, CodeIntegrity 3004, Secure
    Boot + HVCI). Cause : fin de confiance de Windows pour les pilotes à signature croisée
    (avril 2026). Ajout d'un diagnostic dans l'application + commande CiTool qui garde
    Secure Boot et HVCI. Second fournisseur de ports gratuit et signé : aucun trouvé.
    → ADR-0019.
    Suite : bouton unique Oui/Non `Autoriser-Com0com` (CiTool + redémarrage), détection limitée
    aux codes 37/38/39/52, docs FR/EN et reprise rapide (CLAUDE.md), release v1.06.

57. Retour 2026-12-18 : 1.06 fonctionne sur Windows 11 Famille sans modifier les politiques (audit probable) ; bouton CiTool non exercé ; docs ADR-0019 et CLAUDE.md mises à jour.

## Suite (v1.07)

58. **Le retrait de la règle Windows échoue chez un utilisateur** (HamRadioLink, même commande : CiTool, code 1),
    alors qu'il marche chez d'autres. L'auteur veut garder l'essai de retrait : la 1.07 refait donc exactement la
    1.06, et n'explique la situation (fenêtre avec deux solutions) que si le retrait échoue. Essai simulé
    `tests/essai-refus.ps1`, avec comparaison étape par étape à la 1.06. → ADR-0019, complément.
