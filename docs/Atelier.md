# Créer et essayer un niveau

[Retour au jeu](../README.md) · [Format et validation](../game/data/route.gd) · [Tests de jouabilité](Validation.md)

L’atelier est une application Godot de bureau fournie avec les sources. Il ouvre les données de la campagne et permet de travailler sur des fichiers indépendants. Chaque niveau ajouté à la campagne remplace l’un de ses 100 emplacements.

```bash
godot --headless --import
godot --path . -s editor/workshop.gd -- --level 0
```

Le paramètre `--level` utilise les identifiants internes de 0 à 99. Le monde 3, niveau 4 correspond à l’identifiant 23 et au fichier `levels/03/04.json`.

![Atelier de niveaux avec inspecteur](images/atelier.png)

## Premier essai en cinq minutes

1. Choisir le niveau 1-1 dans la liste. Cliquer sur **Nouveau** pour partir d’un exemple avec deux îlots, trois étoiles, un drapeau et une relique.
2. Choisir **Niveau** à droite. Donner un nom au parcours, écrire son indice dans `hint` et indiquer le temps cible en secondes dans `par`. Cliquer sur **Appliquer**.
3. Sélectionner la catégorie des objets et `coin`. Cliquer sur **Placer**, puis dans le dessin. Avec **Maj** enfoncée, répartir plusieurs pièces entre les îlots. **Échap** quitte l’outil de placement.
4. Cliquer sur une pièce. L’onglet **Sélection** permet d’ajuster ses coordonnées exactes. **Appliquer** valide les valeurs. **Rétablir** sous le champ de texte recharge la sélection et abandonne la saisie en cours.
5. Cliquer sur **Copie…** et choisir un fichier `.json` en dehors de `levels/`. Appuyer sur **F5**. Une nouvelle fenêtre ouvre le parcours dans le moteur du jeu. Quitter par la pause, modifier la trajectoire puis tester de nouveau.

L’essai écrit un fichier `user://essai-…json` et utilise un profil en mémoire. Les pièces, records et déblocages du profil normal restent intacts. **Ouvrir** permet de poursuivre le travail sur une copie. Les exécutables distribués ignorent `--playtest`.

## Navigation

| Commande | Effet |
| --- | --- |
| Clic gauche et glisser | Sélectionner puis déplacer un élément |
| Alt + clic gauche | Parcourir les objets superposés |
| Maj pendant un déplacement | Déplacer sans aimantation à la grille |
| Molette ou boutons − et + | Zoomer autour du curseur ou du centre |
| Clic du milieu ou droit et glisser | Faire défiler le parcours |
| Départ, Arrivée, Gardien | Centrer la vue sur le repère |
| Origine, Fin | Aller au départ ou à l’arrivée |
| Cases des calques | Masquer un groupe pour atteindre les autres |
| Ctrl + D, Suppr | Dupliquer un élément ou le retirer |
| Ctrl + Z, Ctrl + Maj + Z ou Ctrl + Y | Annuler ou rétablir, sur 70 étapes au maximum |
| Ctrl + N, Ctrl + O, Ctrl + S | Nouveau, ouvrir, enregistrer une copie |
| F5 | Lancer une partie d’essai |

Utiliser **⌘** à la place de **Ctrl** sur Mac. Cliquer sur le dessin pour sortir de la zone de texte avant d’utiliser les raccourcis d’édition.

## Lire les données

Le fichier [Le réveil des moulins](../levels/01/01.json) montre la structure complète. Le moteur lit les données JSON sans exécuter de script externe. Les positions sont en unités du jeu, le repère part vers la droite et vers le bas. Une seconde dure 60 pas. Les surfaces et les zones indiquent leur angle supérieur gauche `x, y`, leur largeur `w` et leur hauteur `h`. Les acteurs, les drapeaux et les portails de départ et d’arrivée sont placés par les pieds. Les pièces indiquent leur centre.

| Champ | Sens |
| --- | --- |
| `id` | Entier `(monde - 1) × 10 + niveau - 1`. Le monde détermine les dessins, le son et les créatures disponibles. |
| `name`, `hint` | Nom et conseil affichés avant de jouer |
| `rev` | Révision entière positive. Une reprise antérieure à la révision du fichier est ignorée. |
| `par` | Temps cible positif en secondes, utilisé pour le score |
| `start`, `goal` | Points `{"x":142,"y":500}`. L’arrivée se trouve à droite du départ. |
| `boss` | Point de référence de l’arène pour les identifiants 9, 19, …, 99. Changer l’identifiant dans l’inspecteur ajoute ou retire ce repère. |
| `surfaces`, `fields`, `items`, `enemies` | Listes de 0 à 2 000 entrées typées chacune |

### Surfaces

| Types | Règles |
| --- | --- |
| `land`, `ledge` | Sol et corniche. La face supérieure permet d’atterrir après un saut par-dessous. |
| `stone`, `ceiling` | Blocs pleins et plafonds. Le corps mesure 34 × 57 et passe à 34 × 29 en glissade. |
| `move`, `raft` | Plateau et radeau. `dx` et `dy` donnent les amplitudes du mouvement sinusoïdal autour de la position de base. `period` et `phase` sont en pas. |
| `ice`, `belt`, `spring` | Glace, tapis de vitesse signée `speed` et ressort |
| `sand`, `crumble`, `cloud` | Disparition après 75, 38 et 51 pas de déclenchement. Retour 112 pas après la disparition. |
| `pulse` | Plateforme présente durant 72 % du cycle. L’avertissement commence à mi-cycle. |
| `crate`, `glass`, `crust`, `melt` | Caisse et verre sensibles au feu ou au plongeon, croûte à briser en plongeant, bloc à faire fondre |
| `gate`, `bridge` | Porte qui s’ouvre et pont qui apparaît quand tous les canaux de `link` sont actifs |

### Zones, dangers et créatures

- `water` et `current` forment des bassins d’au moins 120 × 60. `force` donne la poussée horizontale. Vérifier la sortie du bassin avec les sauts de nage.
- `vine` permet de grimper. `wind` et `well` poussent selon `force`, vers le haut avec une valeur négative ou à l’horizontale si `a` vaut 1. `gravity` applique un facteur de gravité et `frost` réduit la vitesse de déplacement.
- `mist` et `veil` dissimulent une partie du décor. `spikes`, `lava`, `saw` et `thorn` infligent des dégâts au contact. `dx` et `dy` permettent une oscillation.
- `jet`, `laser`, `storm`, `geyser`, `steam` et `meteor` sont cycliques. L’avertissement occupe la tranche de 44 % à 62 % du cycle. Le danger est actif de 62 % à la fin. `travel` règle la chute d’un météore. Un `link` actif neutralise une zone.
- Pour chaque ennemi, `skin` sélectionne une des trois espèces du monde, de 0 à 2. Choisir un déplacement parmi `walk`, `guard`, `hop`, `fly`, `float`, `orbit`, `shoot`, `dash` et `dive`. Régler la vitesse `speed`, la portée `travel` et le décalage initial `phase`. Prévoir une marge au bord des plateformes pour la patrouille.

### Objets et mécanismes

Placer exactement trois `star` avec les valeurs entières 0, 1 et 2, une relique `secret` et au moins un `checkpoint` sur une surface stable. Ajouter `coin`, `shard`, `life`, `heal`, `shield`, `magnet` ou `haste` selon le parcours. La fleur `flower` réagit au passage. Les objets `sign` et `beacon` affichent `text` sur action et à proximité respectivement.

Le champ `link` nomme un canal. Les objets `key`, `lever`, `rune`, `plate`, `gong`, `torch`, `switch` et `socket` activent un canal. Chacun a son propre geste. Il faut prendre une clé, actionner un levier, lire une rune numérotée avec `value`, plonger sur une dalle, glisser contre un gong ou tirer sur une vasque. L’interrupteur `switch` tient pendant `value` pas. Associer chaque `orb` à un `socket` du même canal. Les objets `portal` et `warp` envoient le joueur vers `to_x` et `to_y`.

Exemple de deux objets dans `items` pour exiger une flamme puis un plongeon.

```json
[
  {"type":"torch","x":400,"y":458,"link":"feu"},
  {"type":"plate","x":740,"y":500,"link":"poids","requires":"feu","text":"Allume la vasque avant de plonger."}
]
```

Ajouter la porte suivante à `surfaces` au-dessus d’un sol situé à `y = 500`.

```json
{"type":"gate","x":1070,"y":-44,"w":50,"h":544,"link":"feu+poids"}
```

Le signe `+` impose la présence simultanée des canaux d’une porte ou d’un pont. Le champ `requires` désigne un seul canal antérieur pour `lever`, `rune`, `torch`, `plate`, `gong`, `key` ou `switch`. Éviter les boucles et les noms contenant `+`. Un canal temporaire n’est pas mémorisé par les drapeaux. Toujours laisser un moyen de le réactiver.

## Remplacer un niveau de la campagne

1. Vérifier le numéro affiché, le nom, les trois étoiles, la relique et le drapeau. Un essai libre accepte un nombre différent d’objets. L’intégration applique les contraintes de la campagne.
2. Tester les deux sens de déplacement, chaque porte et le retour depuis chaque drapeau. Vérifier le passage des personnages dans les tunnels et les points d’arrivée des téléporteurs.
3. Choisir **Intégrer** et confirmer le remplacement de l’emplacement indiqué. L’atelier sauvegarde l’ancien JSON dans `user://atelier-…json`, augmente `rev` et met à jour [l’index de la carte](../levels/atlas.json). Si l’écriture de l’index échoue, il tente de restaurer le niveau.
4. Examiner `git diff -- levels`. Adapter le parcours de test dans [routes.json](../tests/routes.json) et les détours dans [branches.json](../tests/branches.json) si la géométrie ou les objets ont changé.
5. Vérifier le niveau puis relancer la suite. Remplacer `23` par l’identifiant choisi.

```bash
godot --headless -s tests/campaign.gd -- 23 trace resume
godot --headless -s tests/coins.gd -- 23
bash scripts/test.sh
```

La validation du format repère les coordonnées invalides, les éléments inconnus, les circuits incomplets, les dépendances circulaires et les destinations absentes. Le test de jouabilité vérifie ensuite qu’une suite de commandes mène réellement au portail.
