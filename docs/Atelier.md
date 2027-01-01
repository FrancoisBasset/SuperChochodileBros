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
| `rev` | Révision entière positive. Une reprise antérieure est ignorée, sauf migration explicite depuis `legacy_rev`. Intégrer un tracé modifié retire cette exception. |
| `par` | Temps cible positif en secondes, utilisé pour le score |
| `start`, `goal` | Points `{"x":142,"y":500}`. L’arrivée se trouve à droite du départ. |
| `boss` | Point de référence de l’arène pour les identifiants 9, 19, …, 99. Changer l’identifiant dans l’inspecteur ajoute ou retire ce repère. |
| `surfaces`, `fields`, `items`, `enemies` | Listes de 0 à 2 000 entrées typées chacune |
| `scenery` | Portions de paysage dans l’ordre des abscisses, sans chevauchement. Largeur minimale de 1 200 unités. La fin doit précéder ou rejoindre l’arrivée. |

Pour changer l’éclairage sur un tronçon, modifier la liste `scenery` dans les données du niveau. Le style `wild` garde le ciel ouvert et `vault` couvre le trajet d’une galerie. Le champ `sky` accepte `day`, `honey`, `blue`, `rain`, `peach`, `gale`, `embers`, `dusk`, `abyss`, `ribbons`, `lilac` et `mist`. Exemple extrait du niveau 1-1.

```json
[
  {"x":2900,"w":2500,"sky":"honey","style":"wild"},
  {"x":6300,"w":2700,"sky":"abyss","style":"vault"}
]
```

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
| `wheel`, `lift` | Nacelle sur une ellipse et ascenseur avec deux paliers. `dx`, `dy` donnent les rayons de la roue ou le décalage entre les paliers. Une vitesse négative inverse la rotation. |
| `recoil`, `cart` | Plateau à recul et chariot déclenchés par le premier appui. Tester aussi le retour après leur disparition. |
| `wall`, `slope` | Mur de rebond et pente. Le dénivelé signé `dy` de la pente doit être non nul et valoir au plus 72 % de sa largeur en valeur absolue. |
| `amber`, `cache` | Ambre à percer en ruée ou avec un tir chargé. Frapper le dessous d’une cache donne cinq pièces, un cœur avec `link: heart` ou un bouclier avec `link: shield`. |
| `prism` | Dalles sur le même circuit. Alterner `phase` 0 et 1 pour inverser les appuis à chaque saut. |
| `floe`, `basalt` | Appuis qui cèdent après `period` pas, entre 14 et 100. Délai de retour de 112 pas pour la glace et 84 pour le basalte. |
| `pulley` | Deux plateaux de 86 à 349 unités de large avec le même `link`, la même course verticale `dy` de 55 à 410 et la même vitesse de 61 à 420. Séparer leurs emprises horizontales, sans `dx`. |
| `sunbud` | Bourgeon de 124 à 291 unités. La phase 0 accepte une flamme simple, la phase 1 exige un tir chargé. Durée de 51 à 720 pas. |
| `shale` | Paroi destructible avec le Tatou. Chaque dimension doit être comprise entre 33 et 496. |
| `rusk` | Passerelle dévorable de 86 à 287 unités, dans une zone `hunt`. Une phase de 1 ajoute une cloche qui stoppe brièvement la poursuite. |

**Exemple de poulie.** Le niveau [Les pierres à carillon](../levels/01/06.json) montre comment placer les deux plateaux sur le trajet d’un saut. Pour une première expérience, ajouter cette paire dans `surfaces` sur une portée libre de l’exemple de départ. Ajuster les abscisses en fonction du trou.

```json
[
  {"type":"pulley","x":460,"y":500,"w":188,"h":48,"link":"balance","dy":120,"speed":164},
  {"type":"pulley","x":818,"y":500,"w":188,"h":48,"link":"balance","dy":120,"speed":164}
]
```

Le poids de Chochodile fait baisser la plateforme sous ses pieds. En plongeant dessus, le déplacement s’accélère. Le reste du niveau peut lire le canal de la poulie.

### Zones, dangers et créatures

- `water` et `current` forment des bassins d’au moins 120 × 60. `force` donne la poussée horizontale. Vérifier la sortie du bassin avec les sauts de nage.
- `vine` permet de grimper. `wind` et `well` poussent selon `force`, vers le haut avec une valeur négative ou à l’horizontale si `a` vaut 1. `gravity` applique un facteur de gravité et `frost` réduit la vitesse de déplacement.
- `mist` et `veil` dissimulent une partie du décor. `spikes`, `lava`, `saw` et `thorn` infligent des dégâts au contact. `dx` et `dy` permettent une oscillation.
- `jet`, `laser`, `storm`, `geyser`, `steam` et `meteor` sont cycliques. L’avertissement occupe la tranche de 44 % à 62 % du cycle. Le danger est actif de 62 % à la fin. `travel` règle la chute d’un météore. Un `link` actif neutralise une zone.
- Une liane `swing` tourne autour du centre du bord supérieur. `h` donne sa longueur et `travel` son débattement en degrés. Un lotus `lotus` demande un carré de 112 à 216 unités de côté et une période d’au moins 64 pas. Son tir part à l’angle `a` modulé par `travel`, avec une vitesse `speed`. Un angle négatif projette vers le haut.
- `lagoon` fait varier la hauteur du bassin avec `dy`. `bubbles` pousse vers la surface, `cross` remplace le courant local. `vent` alterne poussée ascendante et déplacement latéral. `chain` tourne autour de son axe et `spark` se traverse en ruée.
- `boulder`, `icicle` et `eruption` déclenchent une poursuite, une chute de glace ou une montée de lave. Une presse `press` se referme à partir de 52 % de sa période. Le rail double `rail` demande au moins 480 unités en largeur et entre 132 et 298 en hauteur. La zone `tide` inflige des dégâts.
- `planet` exige une boîte carrée de 150 à 476 unités. Tester le saut à plusieurs endroits de l’orbite. Dans une zone `nebula`, le joueur flotte et peut orienter sa ruée.

#### Faire voler Zéphyr

Le [verger suspendu](../levels/01/03.json) montre un trajet complet. Poser un rectangle `airway` d’au moins 720 unités de large, de 382 à 735 de haut. Les hauteurs des quais `a` et `b` sont mesurées depuis le haut du rectangle. Elles doivent être comprises entre 115 et `h - 48`. Choisir une vitesse de 277 à 735. Dégager les blocs pleins du couloir, y compris les marges latérales de 18 unités et les 9 unités supérieures. Chaque `archway` mesure entre 30 et 118 de large et entre 134 et 475 de haut. Toute sa course, amplitudes `dx` et `dy` comprises, doit rester dans le couloir.

#### Construire une poursuite

Placer une zone `hunt` d’au moins 650 × 360. L’ordonnée de départ du Gobe-pont vaut `y + a`, avec `a` compris entre 46 et `h - 15`. La vitesse va de 123 à 530 et `phase` règle le délai de départ de 26 à 160 pas. Les centres des dalles `rusk` doivent être dans la zone. Elles sont lues de gauche à droite. Les dalles dorées donnent le temps de préparer un saut plus long. Garder un appui stable après la dernière.

#### Choisir un adversaire

Le champ `skin` sélectionne une des trois espèces du monde de 0 à 2. Régler la vitesse `speed`, la portée `travel` et le décalage initial `phase`. Prévoir une marge au bord des plateformes pour la patrouille.

| Types | Rôle |
| --- | --- |
| `walk`, `guard`, `hop`, `fly`, `float`, `orbit`, `shoot`, `dash`, `dive` | Déplacements de base à pied, dans les airs ou dans l’eau |
| `bastion`, `sniper`, `hound`, `shield` | Gardes renforcés, tireurs qui visent, chasseurs et adversaires protégés par intermittence |
| `beat`, `roller` | Tambour volant à faire sonner et Roulon à lancer contre une cible `target` |
| `lancer` | Pavois dont la charge mesure entre 68 et 358 unités. Son canal peut ouvrir une porte. |
| `chomper` | Croquepom. Prévoir un flocon `snowdrop` accessible, une portée de 0 à 122, une amplitude verticale maximale de 112 et une période d’au moins 88 pas. |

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

Un anneau `ring` recharge la ruée. Un miroir `mirror` dévie les flammes et une plume `feather` permet de planer. Une cible `target` requiert au moins un Roulon sur le parcours. La carapace `armadillo`, la couronne `bubble` et le flocon `snowdrop` acceptent un champ `value` de 120 à 1 500 pas. Prévoir le retour au socle si le pouvoir expire avant la fin d’un passage.

### Salles annexes

Un niveau peut contenir un sanctuaire **ou** un passage azur. Placer sa zone à distance du trajet principal, avec des surfaces accessibles, une entrée et un retour. Les téléportations utilisent les coordonnées absolues dans le niveau. Conserver les drapeaux à l’extérieur de la salle.

**Sanctuaire** ([exemple](../levels/01/08.json))

1. Créer une zone `sanctuary` d’au moins 423 × 526, avec un identifiant unique dans `link` et une période d’au moins 120 pas. Ajouter les deux objets de téléportation qui franchissent la limite en sens inverse.
2. Choisir l’objectif. Placer des `wisp` de ce canal numérotés à partir de 1, ou y rattacher les ennemis de la salle, sauf `beat` et `roller`. Pour une énigme, renseigner `requires` avec les circuits à activer, séparés par `+`.
3. Placer la relique dans la salle avec `requires` égal à l’identifiant du sanctuaire. Une vie peut utiliser le même prérequis. Contrôler le retour à l’extérieur avant et après la résolution.

**Passage azur** ([exemple](../levels/01/03.json))

1. Créer une zone `shortcut` d’au moins 720 × 600, sans gardien ni luciole. Donner un identifiant à `link`, une durée à `period` en pas et l’identifiant du niveau à ouvrir à `value`. La destination doit être dans le même monde et sauter au moins un niveau. Le couple `to_x, to_y` place l’arche finale à l’intérieur de la salle.
2. Utiliser un `warp` portant le même identifiant à l’extérieur pour entrer. Placer une sortie de retour dans la salle. L’entrée exige trois étoiles en Aventure.
3. Placer au moins deux balises en donnant aux plateformes le même `link` et un `value` entier consécutif à partir de 1. Pour un premier essai, choisir des `ledge`. Le chronomètre part au premier appui et l’entrée dans l’arche arrête le décompte. Vérifier la marge de temps en partant du début du niveau.
4. Mettre à jour la branche correspondante dans [azure.json](../tests/azure.json). Lancer `godot --headless -s tests/campaign.gd -- 2 azure resume` pour l’exemple du verger.

### Défi Brasier

Les objectifs se règlent dans [brasier.json](../levels/brasier.json), à l’indice du parcours. Le premier objet est `{"time":44,"goal":"combo","need":4}`. La limite `time` est en secondes de 1 à 999. Le seuil `need` est un entier de 1 à 500. Choisir une clé dans [Blaze.TECHNIQUES](../game/sim/blaze.gd). Les objectifs `perfect` et `secret` imposent leurs propres conditions. Tester avec `godot --headless -s tests/campaign.gd -- 0 blaze trace` pour le premier niveau.

Après révision, `godot --headless -s tests/campaign.gd -- blaze pace` donne la marge de temps médiane du pilote par monde. Le [tableau de référence](Validation.md#progression-de-la-difficulté) indique aussi ses sauts et les coups reçus. Le test de variété contrôle l’alternance des objectifs et la présence d’au moins huit types par monde.

## Remplacer un niveau de la campagne

1. Vérifier le numéro affiché, le nom, les trois étoiles, la relique et le drapeau. Un essai libre accepte un nombre différent d’objets. L’intégration applique les contraintes de la campagne.
2. Tester les deux sens de déplacement, chaque porte et le retour depuis chaque drapeau. Vérifier le passage des personnages dans les tunnels et les points d’arrivée des téléporteurs.
3. Choisir **Intégrer** et confirmer le remplacement de l’emplacement indiqué. L’atelier sauvegarde l’ancien JSON dans `user://atelier-…json`, augmente `rev` et met à jour [l’index de la carte](../levels/atlas.json). Si l’écriture de l’index échoue, il tente de restaurer le niveau.
4. Examiner `git diff -- levels`. Adapter le parcours de test dans [routes.json](../tests/routes.json), les détours dans [branches.json](../tests/branches.json) et les objectifs Brasier si la géométrie ou les objets ont changé. Une modification qui doit préserver d’anciens drapeaux exige une migration testée. Ne rétablir `legacy_rev` qu’après vérification de la compatibilité des indices.
5. Vérifier le niveau puis relancer la suite. Remplacer `23` par l’identifiant choisi.

```bash
godot --headless -s tests/campaign.gd -- 23 trace resume
godot --headless -s tests/coins.gd -- 23
bash scripts/test.sh
```

La validation du format repère les coordonnées invalides, les éléments inconnus, les circuits incomplets, les dépendances circulaires et les destinations absentes. Le test de jouabilité vérifie ensuite qu’une suite de commandes mène réellement au portail.
