# Architecture du jeu natif

[Retour au jeu](../README.md) · [Atelier](Atelier.md) · [Compilation](Compilation.md) · [Validation](Validation.md)

Le projet utilise Godot 4.7.2 Standard, GDScript et le moteur de rendu Compatibility. Le même jeu tourne dans les applications Android, iOS, Windows et Linux. La partie se déroule dans un plan. Les volumes, la lumière, les animations et les défilements à plusieurs profondeurs produisent le rendu 2,5D. Le dépôt ne contient aucune cible Web.

## Suivre une commande jusqu’à l’écran

1. [Adventure](../game/main.gd), la racine de [main.tscn](../game/main.tscn), met en place le journal, la banque graphique, la scène de jeu, le mélangeur et l’interface. Elle gère aussi les transitions, la mise en arrière-plan et la reprise.
2. [Controls](../game/services/controls.gd) associe chaque doigt à sa commande, mémorise les appuis brefs entre deux pas et combine les touches avec le stick ou la croix. [Drive](../game/sim/drive.gd) distingue les boutons maintenus, pressés et relâchés.
3. À chaque pas de physique de 1/60 s, [Tour](../game/sim/tour.gd) reçoit un axe horizontal entre −1 et 1 et un entier de boutons. Les masques sont `1` pour le saut, `2` pour le feu, `4` pour l’action, `8` pour le bas et `16` pour le haut. Un axe de `1` et un masque de `3` font courir, sauter et tirer vers la droite.
4. La simulation fait expirer les canaux temporaires, déplace les surfaces, calcule le milieu et les attaques du gardien, déplace le héros puis traite les objets, les tirs et les contacts. Une chute prime sur le drapeau et l’arrivée. Les états possibles sont `PLAY`, `FALL`, `LOST` et `WON`.
5. Les événements du pas, dont `fire`, `checkpoint`, `hurt` et `seal`, déclenchent animations, sons, vibrations et écritures du profil. Les tests pilotent le même `Tour.step` que l’application. Les plans de test restent dans `tests/` et sont exclus des exports.
6. Entre les pas, `_process` avance le fondu, les particules, la caméra et les menus avec le temps écoulé. La simulation s’arrête pendant les menus, les transitions et la suspension. Le mode Éco 30 limite le rendu à 30 images/s et les effets graphiques. La fréquence de physique demeure à 60 Hz.

## Collisions et repères

[Runner](../game/sim/runner.gd) stocke la position aux pieds. Le corps mesure 34 × 57 unités, ou 34 × 29 pendant une glissade. Avant de se redresser, même au dernier pas de la glissade ou après un coup, le personnage vérifie la place disponible pour le corps debout sur toute sa largeur. Un obstacle au-dessus d’une épaule suffit à le maintenir en position basse.

La marche atteint 195 unités/s et la course 375. Le premier saut part à 730 unités/s vers le haut et le second à 695. Relâcher tôt raccourcit le saut. Une fenêtre de six pas permet de sauter juste après le bord et un tampon de huit pas conserve un saut anticipé avant l’atterrissage.

[Terrain](../game/sim/terrain.gd) regroupe les surfaces, les objets et les zones proches dans des cellules horizontales de 480 unités. Les cellules tiennent compte de l’amplitude des plateaux. Le déplacement balaie les deux axes séparément. Les faces pleines arrêtent le corps sur les côtés et à la tête. Une face supérieure accepte l’atterrissage si les pieds franchissent le dessus depuis la position du pas précédent. La position précédente du plateau empêche une plateforme ascendante de capturer le héros par le côté.

- [Platform](../game/sim/platform.gd) conserve les positions initiale et courante, le déplacement du support, les canaux et le temps depuis le déclenchement. Le personnage déjà posé reçoit le déplacement du support avant son propre mouvement.
- [Fields](../game/sim/fields.gd) fournit la même emprise, la même phase et les mêmes avertissements aux collisions et au dessin. Les bassins et lianes changent les commandes verticales. Les limites de chute s’adaptent à la hauteur locale.
- [Critter](../game/sim/critter.gd) sépare l’espèce graphique du comportement. Dix-sept comportements gouvernent les patrouilles locales, les créatures volantes et les adversaires que le héros peut manipuler. Un Roulon étourdi devient un projectile. Un Pavois expose son dos après une charge. Geler un Croquepom crée un appui temporaire. [Shot](../game/sim/shot.gd) représente les projectiles, les fronts d’onde et les volumes d’attaque retardés. Une zone en cours d’armement ne blesse pas le joueur.

Pour modifier un saut, commencer par les constantes de `Runner`, puis contrôler `tests/check_core.gd`, les itinéraires et les détours. Le dessin du [personnage](Sprites.md) peut changer sans modifier le corps physique.

## Mouvement et objectifs

La hauteur des pieds et le signe de la vitesse verticale déterminent si Chochodile retombe sur une cible, la heurte latéralement ou passe par-dessous. La ruée dure 13 pas à 906 unités/s. Le plongeon, son rebond et la roulade ont leurs propres fenêtres. La glissade sur une descente amorce la roulade à 656 unités/s. Le tir chargé demande 32 pas de maintien puis un relâchement. Le tracé d’éjection d’une fleur utilise la même vitesse et la même gravité que le départ réel.

Les mécanismes s’appuient sur les mêmes données que le rendu.

| Module | Rôle |
| --- | --- |
| [Balance](../game/sim/balance.gd) | Déplace les deux plateaux d’une poulie selon le poids appliqué. |
| [Zephyr](../game/sim/zephyr.gd), [Foam](../game/sim/foam.gd) | Gèrent le vol entre les arches et les rebonds en bulle. |
| [Pursuit](../game/sim/pursuit.gd) | Suit le Gobe-pont, les travées qui cèdent et les cloches. |
| [Sanctuary](../game/sim/sanctuary.gd), [Azure](../game/sim/azure.gd) | Régissent les règles locales des salles et la course sur les balises d’une sortie secrète. |
| [Blaze](../game/sim/blaze.gd) | Lit la règle de [Brasier](../levels/brasier.json) pour le niveau, suit les événements et contrôle la réussite à l’arrivée. |
| [Practice](../game/sim/practice.gd) et [Dojo](../game/ui/dojo.gd) | Préparent les exercices guidés dans une simulation distincte de la partie mise en pause. |

## Gardiens

[Guardian](../game/sim/guardian.gd) verrouille l’arène à l’approche du point `boss`. Le cadrage s’élargit et la musique change. Les deux balises latérales anticipent les salves à partir de la même horloge que les projectiles. La position du sceau dépend de l’orientation du gardien, de sa vitesse et de la phase. [Ritual](../game/sim/ritual.gd) protège ce point faible jusqu’à l’accomplissement d’une suite de gestes. Seule la cible courante est active. Un geste manqué peut être retenté.

| Monde | Vie | Attaques dans `PATTERNS` | Défaire la protection |
| --- | ---: | --- | --- |
| Prairie | 7 | `spores`, `stomp`, `caps` | Rebondir sur les chapeaux dorés |
| Jungle | 9 | `roots`, `seeds`, `pounce` | Brûler les fleurs des lianes |
| Désert | 10 | `roller`, `dunes`, `quicksand` | Plonger sur les dalles |
| Cristal | 12 | `prism`, `needles`, `mirror` | Réfléchir une flamme vers les cristaux |
| Royaume aquatique | 13 | `ink`, `arms`, `tide` | Traverser les perles en propulsion |
| Neige | 14 | `frost`, `dash`, `hail` | Faire fondre la glace avec un tir chargé |
| Ciel | 15 | `storm`, `breath`, `cyclone` | Passer les anneaux en ruée |
| Cité mécanique | 16 | `gear`, `piston`, `beam` | Glisser contre les rouages |
| Volcan | 17 | `magma`, `crater`, `eruption` | Fermer les soupapes avant la coulée |
| Cosmos | 20 | `vortex`, `eclipse`, `nova`, `collapse` | Enchaîner les techniques et renvoyer le météore blanc |

À chaque changement de phase, les tirs disparaissent et les nouvelles cibles entrent en jeu. Les salves se rapprochent. Au terme de la troisième phase du monde 10, [Constellation](../game/sim/constellation.gd) ajoute trois plateformes aux collisions et change leurs positions et leurs largeurs à chaque série. Il faut se poser sur les neuf sceaux dans l’ordre sous une pluie de météores. Le combat ne se termine qu’après cette séquence.

## Rendu, mémoire et commandes mobiles

Le projet part d’un canevas de 1 280 × 720 et l’étend selon le format de la fenêtre. [Interface](../game/ui/interface.gd) convertit la zone sûre fournie par le système en unités du canevas et ajoute une marge. Les zones de commande utilisent le même repère. Elles sont inversées en mode gaucher. La souris émulée par les contacts est désactivée pour éviter les doubles actions.

| Module | Travail effectué |
| --- | --- |
| [ArtBank](../game/services/art_bank.gd) | Charge les éléments communs, puis prépare le panorama, les créatures et les gardiens du monde. Les textures sortantes restent vivantes pendant le dernier dessin. |
| [Playfield](../game/visual/playfield.gd) et [CameraRig](../game/visual/camera_rig.gd) | Organisent les couches, le suivi amorti, l’anticipation horizontale et le changement immédiat de position après téléportation. |
| [Diorama](../game/visual/sculpt/diorama.gd) | Place le terrain, les bâtiments et les créatures autour du plan de jeu sous une caméra orthographique inclinée. Les couches lointaines avancent moins vite. |
| [Sovereign](../game/visual/sculpt/sovereign.gd) et [Arena](../game/visual/sculpt/arena.gd) | Animent les postures des gardiens et les décors réactifs du combat. |
| [Horizon](../game/visual/horizon.gd), [Skylight](../game/visual/skylight.gd), [BounceLight](../game/visual/sculpt/bounce_light.gd) | Superposent le panorama, les transitions de ciel, les ombres et la lumière réfléchie des projectiles. |
| [Interactions](../game/visual/interactions.gd) et [Encounter](../game/visual/encounter.gd) | Filtrent les mécanismes, les bassins, les adversaires, les avertissements et les projectiles visibles. |
| [Animator](../game/visual/animator.gd), [Ribbon](../game/visual/ribbon.gd) et [Trails](../game/visual/trails.gd) | Gèrent la [planche de poses](Sprites.md), les traînées et jusqu’à 136 particules. Les tirages visuels restent indépendants de la simulation. |
| [Interface](../game/ui/interface.gd), [HUD](../game/ui/hud.gd) et [Cartography](../game/ui/cartography.gd) | Dessinent les écrans français, les commandes contextuelles, les records et le plan interactif du secteur. |

[Cadence](../game/visual/cadence.gd) distingue les tampons de rendu 3D de l’interface et de la physique. En mode Auto, 11 images au-delà de 21,1 ms dans une fenêtre de 48 font baisser le détail d’un cran. Les premières images de chargement sont ignorées. Après 20 fenêtres stables, le jeu peut remonter d’un cran au niveau suivant. Les trois échelles sont 100 %, 90 % et 78 % de la résolution interne, elle-même plafonnée à 1 984 pixels de large. Qualité fixe le premier palier. Fluide et Éco 30 fixent le dernier.

### Orientation de Chochodile

[Runner](../game/sim/runner.gd) compte les pas sans action. Après 600 pas à 60 Hz, [Animator](../game/visual/animator.gd) affiche la pose de face. La simulation conserve la direction du dernier déplacement, y compris pour le tir suivant. L’arrêt du jeu en pause fige le compteur. Une commande maintenue empêche le regard, même si deux directions se neutralisent. Les axes analogiques ont une zone morte de 20 %. Une exposition aux dégâts ou une réapparition réinitialise le délai.

Dans un lotus, la visée des pétales continue de tourner pendant le regard. Le calcul du lancement utilise toujours l’angle de la fleur à l’instant de l’appui. Avant la première commande d’un exercice, [Practice](../game/sim/practice.gd) avance le même compteur via `Runner.count_idle()` sans appeler `Tour.step()`. Les trois exercices qui donnent un équipement au premier pas conservent ce pas de préparation.

Le titre et les menus ont leur propre compteur en secondes. Les portraits de profil et de face proviennent de la même planche. [Le guide des sprites](Sprites.md) détaille les poses, les costumes et la reconstruction des ressources.

## Reconstruire les modèles

Les 22 bibliothèques de maillages sont déjà dans [assets/models](../assets/models). Une compilation ordinaire les charge directement. Les scripts de construction utilisent [Clay](../scripts/models/clay.gd) pour les courbes, les volumes et les couleurs de sommets. Les parties fixes de certains décors passent par [Visibility](../scripts/models/visibility.gd) afin de retirer les triangles invisibles depuis la caméra. Conserver les faces arrière des pièces qui tournent.

Depuis la racine, après l’import du projet, régénérer uniquement les bibliothèques concernées. Les exemples ci-dessous traitent les dix mondes. Ajouter `-- 0 2` à la commande des décors ou des gardiens limite la sélection à la prairie et au désert.

```bash
godot --headless -s scripts/models/bake.gd
godot --headless -s scripts/models/guardians.gd
```

Le titre et les îles du menu ont leur propre étape. La police Fredoka est livrée avec le projet. Python et les dépendances suivantes servent uniquement à la triangulation des lettres.

```bash
mkdir -p build
touch build/.gdignore
python3 -m venv build/lettres
build/lettres/bin/python -m pip install 'fonttools>=4.61' 'shapely>=2.1'
build/lettres/bin/python scripts/models/lettering.py
godot --headless -s scripts/models/inscription.gd
godot --headless -s tests/geometry.gd
```

Contrôler le résultat visuellement en jeu, puis inclure le script modifié et les fichiers `.res` correspondants dans la même révision.

## Audio

[Soundscape](../game/services/soundscape.gd) utilise deux lecteurs de musique et deux lecteurs d’ambiance pour les fondus. Douze voix réutilisables jouent les effets ponctuels. Les pistes `0.ogg` à `9.ogg` correspondent aux dix mondes, `10.ogg` aux gardiens et `11.ogg` au combat final. Les pistes 12 à 14 accompagnent les sanctuaires de feux follets, de sentinelles et de mécanismes. Le lecteur mémorise la position de la musique extérieure pour la reprendre à la sortie. Les effets ont une limite de répétition et un volume lié à la distance. La perte de focus suspend le son, relâche les contacts et met le jeu en pause.

## Profil et reprise

Le [journal](../game/services/journal.gd) utilise `user://voyage.save`. La racine contient `contents`, une chaîne JSON, et `check`, son empreinte SHA-256. Le profil de format 1 contient `levels` pour l’Aventure, `trials` pour Brasier, `prefs`, `costume`, `ribbon`, `practice`, `deaths`, `played`, `wins` et `checkpoint`. Le contrôle détecte une écriture incomplète. Les données restent locales, sans identifiant de joueur ni compte distant.

L’écriture passe par `.new`. Après fermeture du fichier, le dernier profil valide devient `.bak` et la nouvelle génération prend le nom principal. Au chargement, le journal essaie successivement le profil principal, `.new` et `.bak`. Une notification signale la récupération. Fermer le jeu et copier les trois fichiers présents avant une intervention manuelle.

Le drapeau enregistre le niveau, la révision, l’index du drapeau, les vies, l’orbe porté, les scores de collecte, les ennemis vaincus, les mécanismes persistants, les blocs détruits et les temps. La fonction `Tour.accepts` vérifie la révision et les indices avant la reprise. Un changement de disposition des objets nécessite une nouvelle révision du niveau. L’atelier le fait automatiquement. Les parcours 2.0 reconnaissent aussi la révision 1.0.1 indiquée dans `legacy_rev`. Les indices conservés sont contrôlés, puis les blocs dont le type a changé sont retirés de la liste des destructions.

À l’arrivée, le journal fusionne les étoiles par masque de trois bits, conserve la relique et la meilleure série, puis compare les temps et scores dans leur mode et leur révision. À la première victoire sur un tracé modifié, les anciens temps et scores passent dans `archive`. [Album](../game/services/album.gd) fait l’union des indices des pièces et des fragments trouvés en Aventure. Une cache de pièces vaut cinq unités. Les totaux anciens servent de minimum lorsque le profil antérieur ne connaît pas les indices individuels.

[Encore](../game/services/encore.gd) rejoue une course entière dans un second `Tour`. Chaque pas consomme cinq octets, quatre pour l’axe analogique et un pour les boutons. L’enregistrement est limité à 108 000 pas, soit 30 minutes. Un fichier `voyage.save.aNN.race` ou `voyage.save.bNN.race` conserve le meilleur parcours continu par niveau et par mode. Une empreinte, la révision du tracé et le temps du journal permettent d’écarter un enregistrement obsolète ou incomplet. Une course issue d’une reprise ou d’une vie perdue ne remplace jamais le fantôme.

## Score d’une traversée

Chaque pièce rapporte 10 points, chaque fragment 90, chaque étoile 600 et la relique 1 250. Un ennemi vaincu ajoute 75 points et chaque cœur restant 100. Le gardien vaut 2 500 points et la sortie secrète 3 200. Chaque tranche entière de six pas gagnés sur le temps cible ajoute un point.

Les gestes réussis alimentent une série qui expire après 135 pas sans événement et s’interrompt à la première blessure. À partir du deuxième geste, le bonus vaut 75 fois la longueur de la série, plafonné à 750 par pas primé. Les événements pris en compte se trouvent dans `Tour._chain`.
