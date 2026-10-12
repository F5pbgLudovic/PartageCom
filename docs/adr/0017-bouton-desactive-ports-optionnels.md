# ADR-0017 — Bouton « Désactivé » des ports optionnels (3, 4, 5)

Statut : accepté

## Contexte
Pour couper un port optionnel, il fallait remettre son menu sur « Aucun », ce
qui faisait perdre le numéro COM choisi (à resaisir ensuite).

## Décision
À côté des ports virtuels optionnels 3, 4 et 5, un bouton **« Désactivé »** :
- apparaît uniquement quand le menu n'est PAS sur « Aucun » (un vrai COM choisi) ;
- bascule l'état au clic ; **rouge = port coupé**, aspect normal = port actif ;
- le menu conserve son numéro COM même désactivé (pas besoin de le resaisir).

« Aucun » reste dans le menu (port off sans numéro). Un port optionnel est donc
actif seulement si un COM est choisi ET le bouton n'est pas en rouge. L'état est
mémorisé (clés `Dis3/Dis4/Dis5` du .json). Les COM réservés le restent même
désactivés (non proposés aux autres menus).

## Disposition
Fenêtre NON agrandie : les menus déroulants sont décalés à gauche (x=220) et une
colonne de boutons à droite (x=346) accueille « Actualiser » et les « Désactivé ».

## Conséquences
- On coupe/réactive un port optionnel sans perdre son numéro.
- `Start-Partage` exclut les ports désactivés ; `Set-Etat` grise les boutons
  pendant un partage actif.
