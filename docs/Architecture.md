# Architecture du jeu natif

[Retour au jeu](../README.md) · [Atelier](Atelier.md) · [Compilation](Compilation.md) · [Validation](Validation.md)

Le projet utilise Godot 4.7.2 Standard, GDScript et le moteur de rendu Compatibility. Le même jeu tourne dans les applications Android, iOS, Windows et Linux. La partie se déroule dans un plan. Les volumes, la lumière, les animations et les défilements à plusieurs profondeurs produisent le rendu 2,5D. Le dépôt ne contient aucune cible Web.

## Suivre une commande jusqu’à l’écran

1. [Adventure](../game/main.gd), la racine de [main.tscn](../game/main.tscn), met en place le journal, la banque graphique, la scène de jeu, le mélangeur et l’interface. Elle gère aussi les transitions, la mise en arrière-plan et la reprise.
2. [Controls](../game/services/controls.gd) associe chaque doigt à sa commande, mémorise les appuis brefs entre deux pas et combine les touches avec le stick ou la croix. [Drive](../game/sim/drive.gd) distingue les boutons maintenus, pressés et relâchés.
3. À chaque pas de physique de 1/60 s, [Tour](../game/sim/tour.gd) reçoit un axe horizontal entre −1 et 1 et un entier de boutons. Les masques sont `1` pour le saut, `2` pour le feu, `4` pour l’action, `8` pour le bas et `16` pour le haut. Un axe de `1` et un masque de `3` font courir, sauter et tirer vers la droite.
4. La simulation fait expirer les canaux temporaires, déplace les surfaces, calcule le milieu et les attaques du gardien, déplace le héros puis traite les objets, les tirs et les contacts. Une chute prime sur le drapeau et l’arrivée. Les états possibles sont `PLAY`, `FALL`, `LOST` et `WON`.
5. Les événements du pas, dont `fire`, `checkpoint`, `hurt` et `seal`, déclenchent animations, sons, vibrations et écritures du profil. Les tests pilotent le même `Tour.step` que l’application. Les plans de test restent dans `tests/` et sont exclus des exports.
6. Entre les pas, `_process` avance le fondu, les particules, la caméra et les menus avec le temps écoulé. La simulation s’arrête pendant les menus, les transitions et la suspension. Le mode économie limite le rendu à 30 images/s et les effets graphiques. La fréquence de physique demeure à 60 Hz.

## Collisions et repères

[Runner](../game/sim/runner.gd) stocke la position aux pieds. Le corps mesure 34 × 57 unités, ou 34 × 29 pendant une glissade. Avant de se redresser, même au dernier pas de la glissade ou après un coup, le personnage vérifie la place disponible pour le corps debout sur toute sa largeur. Un obstacle au-dessus d’une épaule suffit à le maintenir en position basse.

La marche atteint 195 unités/s et la course 375. Le premier saut part à 730 unités/s vers le haut et le second à 695. Relâcher tôt raccourcit le saut. Une fenêtre de six pas permet de sauter juste après le bord et un tampon de huit pas conserve un saut anticipé avant l’atterrissage.

[Terrain](../game/sim/terrain.gd) regroupe les surfaces, les objets et les zones proches dans des cellules horizontales de 480 unités. Les cellules tiennent compte de l’amplitude des plateaux. Le déplacement balaie les deux axes séparément. Les faces pleines arrêtent le corps sur les côtés et à la tête. Une face supérieure accepte l’atterrissage si les pieds franchissent le dessus depuis la position du pas précédent. La position précédente du plateau empêche une plateforme ascendante de capturer le héros par le côté.

- [Platform](../game/sim/platform.gd) conserve les positions initiale et courante, le déplacement du support, les canaux et le temps depuis le déclenchement. Le personnage déjà posé reçoit le déplacement du support avant son propre mouvement.
- [Fields](../game/sim/fields.gd) fournit la même emprise, la même phase et les mêmes avertissements aux collisions et au dessin. Les bassins et lianes changent les commandes verticales. Les limites de chute s’adaptent à la hauteur locale.
- [Critter](../game/sim/critter.gd) sépare l’espèce graphique du comportement. Les neuf types de déplacement sont partagés entre les trente espèces. [Shot](../game/sim/shot.gd) représente les projectiles, les fronts d’onde et les volumes d’attaque retardés. Une zone en cours d’armement ne blesse pas le joueur.

Pour modifier un saut, commencer par les constantes de `Runner`, puis contrôler `tests/check_core.gd`, les itinéraires et les détours. Le dessin du [personnage](Sprites.md) peut changer sans modifier le corps physique.

## Gardiens

[Guardian](../game/sim/guardian.gd) démarre le combat à l’approche du point `boss`. L’arène bloque le retour, le cadrage change et la musique de combat prend le relais. Les attaques lisent les coordonnées locales de l’arène. Le sceau se déplace avec le gardien, sa hauteur change selon la phase et son rayon diminue à partir du quatrième monde.

| Monde | Vie | Attaques dans `PATTERNS` |
| --- | ---: | --- |
| Prairie | 5 | `spores`, `stomp`, `caps` |
| Jungle | 6 | `roots`, `seeds`, `pounce` |
| Désert | 7 | `roller`, `dunes`, `quicksand` |
| Cristal | 8 | `prism`, `needles`, `mirror` |
| Royaume aquatique | 9 | `ink`, `arms`, `tide` |
| Neige | 10 | `frost`, `dash`, `hail` |
| Ciel | 11 | `storm`, `breath`, `cyclone` |
| Cité mécanique | 12 | `gear`, `piston`, `beam` |
| Volcan | 13 | `magma`, `crater`, `eruption` |
| Cosmos | 16 | `vortex`, `eclipse`, `nova`, `collapse` |

Le point faible s’ouvre entre les attaques. Chaque tiers de vie perdu fait progresser la phase, vide les tirs et accorde un bref répit. Le dernier gardien combine des trajectoires tournantes avec les attaques de zone. À la fin du combat, la sortie redevient accessible. La victoire rapporte un sceau dans le journal et un bonus au score.

## Rendu, mémoire et commandes mobiles

Le projet part d’un canevas de 1 280 × 720 et l’étend selon le format de la fenêtre. [Interface](../game/ui/interface.gd) convertit la zone sûre fournie par le système en unités du canevas et ajoute une marge. Les zones de commande utilisent le même repère. Elles sont inversées en mode gaucher. La souris émulée par les contacts est désactivée pour éviter les doubles actions.

| Module | Travail effectué |
| --- | --- |
| [ArtBank](../game/services/art_bank.gd) | Charge le titre, le héros et les éléments communs, puis le panorama, les créatures et les gardiens du monde sur les fils de chargement de Godot. Les textures sortantes restent vivantes pendant le dernier dessin. |
| [Playfield](../game/visual/playfield.gd) et [CameraRig](../game/visual/camera_rig.gd) | Organisent les couches, le suivi amorti, l’anticipation horizontale et les changements immédiats de position après téléportation. |
| [Horizon](../game/visual/horizon.gd) et [Landscape](../game/visual/landscape.gd) | Superposent le panorama, les nuages ou îles, la végétation, les coupes de terrain en perspective et le premier plan. |
| [Interactions](../game/visual/interactions.gd) et [Encounter](../game/visual/encounter.gd) | Représentent les mécanismes, les bassins, les adversaires, les avertissements et les projectiles. |
| [Animator](../game/visual/animator.gd) et [Trails](../game/visual/trails.gd) | Gèrent les poses, les costumes et jusqu’à 136 particules. Les tirages visuels restent indépendants du résultat de la simulation. |
| [Depth](../game/visual/depth.gd) et [shader](../game/visual/depth.gdshader) | Modulent l’éclairage, les rayons et la lueur près d’un tir, d’une étoile ou du sceau. Cette passe est désactivée en économie. |
| [Presentation](../game/ui/presentation.gd), [HUD](../game/ui/hud.gd) et [carte](../game/ui/atlas_ui.gd) | Affichent les écrans français, les commandes contextuelles, les records et les objectifs. |

[Soundscape](../game/services/soundscape.gd) utilise deux lecteurs de musique et deux lecteurs d’ambiance pour les fondus. Douze voix réutilisables jouent les effets ponctuels. Les pistes `0.ogg` à `9.ogg` correspondent aux dix mondes, `10.ogg` aux gardiens et `11.ogg` au combat final. Les ambiances bouclent avec les musiques. Les effets ont une limite de répétition et un volume lié à la distance. La perte de focus suspend le son, relâche les contacts et met le jeu en pause.

## Profil et reprise

Le [journal](../game/services/journal.gd) utilise `user://voyage.save`. La racine contient `contents`, une chaîne JSON, et `check`, son empreinte SHA-256. Le profil de format 1 contient `levels`, `prefs`, `costume`, `deaths`, `played`, `wins` et `checkpoint`. Le contrôle détecte une écriture incomplète. Les données restent locales, sans identifiant de joueur ni compte distant.

L’écriture passe par `.new`. Après fermeture du fichier, le dernier profil valide devient `.bak` et la nouvelle génération prend le nom principal. Au chargement, le journal essaie successivement le profil principal, `.new` et `.bak`. Une notification signale la récupération. Fermer le jeu et copier les trois fichiers présents avant une intervention manuelle.

Le drapeau enregistre le niveau, la révision, l’index du drapeau, les vies, l’orbe porté, les scores de collecte, les ennemis vaincus, les mécanismes persistants, les blocs détruits et les temps. La fonction `Tour.accepts` vérifie la révision et les indices avant la reprise. Un changement de disposition des objets nécessite une nouvelle révision du niveau. L’atelier le fait automatiquement.

À l’arrivée, le journal fusionne les étoiles par masque de trois bits, conserve la relique, garde le meilleur score et les meilleurs nombres de pièces et de fragments, et retient le temps le plus court. Les déblocages utilisent ces résultats. Une seconde victoire avec les mêmes étoiles ne les compte pas deux fois.

Le score d’un passage additionne 10 points par pièce, 90 par fragment, 600 par étoile, 1 250 pour la relique, 75 par ennemi vaincu, 2 500 pour le gardien et 100 par cœur restant. Chaque tranche entière de six pas gagnés sur le temps cible ajoute un point.
