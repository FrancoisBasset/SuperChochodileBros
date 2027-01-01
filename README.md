# Super Chochodile Bros

[![Tests et compilation](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml/badge.svg?branch=master)](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml)

**[Télécharger le jeu](https://github.com/FrancoisBasset/SuperChochodileBros/releases/latest)** · [Le regard en 20 secondes](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v2.1.1/SuperChochodileBros-2.1.1-Regard.mp4) · [Voir les 10 mondes en vidéo](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v2.1.1/SuperChochodileBros-2.1.1-Gameplay.mp4) · [Guide de poche](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v2.1.1/SuperChochodileBros-2.1.1-Guide.pdf) · [Commandes](#commandes) · [Mondes](#les-dix-mondes) · [Créer un niveau](docs/Atelier.md) · [Changer les sprites](docs/Sprites.md) · [Compilation](docs/Compilation.md)

![Super Chochodile Bros, écran de démarrage animé](docs/images/titre.png)

Le Gobe-pont dévore la passerelle dans ton dos. Deux choix s’offrent à toi. Tu peux foncer jusqu’à la rive ou viser une cloche, sonner la bête et profiter du répit pour chercher la troisième étoile. Plus loin, tu chevaucheras Zéphyr entre les nuages et tu feras ricocher tes flammes dans les cavernes de cristal.

**Super Chochodile Bros** est un jeu de plateforme et d’aventure en 2,5D pour un joueur. Les applications natives fonctionnent en français, en paysage et hors connexion dès l’installation.

La [version 2.1.1](docs/versions/2.1.1.md) donne à Chochodile **21 poses** tirées de sa nouvelle planche. Relâche les commandes pendant **10 secondes** et il te regarde. Son portrait près des cœurs se tourne aussi. Reprends la main et il repart aussitôt. Dans le vestiaire, le regard fonctionne aussi après une mise en veille, sans perdre ta pose ni ta tenue. Tu peux aussi le voir dans les lotus de la jungle et au départ des 24 exercices.

Choisis l’Aventure pour explorer les **52 sanctuaires**, ou **Brasier** pour jouer avec une seule vie et un compte à rebours. La carte et les records te permettent de passer de l’un à l’autre.

| Vol avec Zéphyr | Une plante gelée devient un tremplin |
| --- | --- |
| ![Vol dans les îles célestes](docs/images/zephyr.png) | ![Chochodile rebondit juste au-dessus du magma](docs/images/givre.png) |

## Installer et jouer

| Appareil | Version 2.1.1 | Installation |
| --- | --- | --- |
| Android | [APK signé](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v2.1.1/SuperChochodileBros-2.1.1-Android.apk) | Android 7+, OpenGL ES 3, ARM 32/64 bits ou x86_64. Ouvrir le fichier depuis le téléphone et confirmer l’installation. |
| Windows | [ZIP x64](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v2.1.1/SuperChochodileBros-2.1.1-Windows-x86_64.zip) | Extraire l’archive en entier et ouvrir `SuperChochodileBros.exe`. Garder le fichier `.pck` à côté. |
| Linux | [TAR.GZ x86_64](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v2.1.1/SuperChochodileBros-2.1.1-Linux-x86_64.tar.gz) | Extraire l’archive, ouvrir le dossier obtenu et lancer `./SuperChochodileBros.x86_64`. |
| iPhone et iPad | [Projet Xcode](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v2.1.1/SuperChochodileBros-2.1.1-iOS-Xcode.zip) | Sur Mac, compiler le projet inclus pour le simulateur ou le signer avec une équipe Apple pour un appareil physique. [Guide détaillé](docs/iOS.md) |

**Mise à jour Android** — Si tu joues déjà à la version 1.0.0, 1.0.1, 2.0.0 ou 2.1.0, ouvre le nouvel APK directement et choisis **Mettre à jour**. Garde l’application installée pour conserver ta sauvegarde.

Les [empreintes SHA-256](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v2.1.1/SHA256SUMS.txt) permettent de contrôler le fichier téléchargé. Sur Android, si le système le demande, autoriser temporairement l’application qui ouvre cet APK à installer des applications, puis révoquer cette autorisation. Sur Windows, l’exécutable est publié sans certificat Authenticode.

Pour commencer, choisis **Commencer → Jouer → En route !**. **Mondes** ouvre la carte des îles. **Guide → S’entraîner** propose 24 exercices avec des démonstrations au ralenti, également accessibles depuis la pause. Le jeu utilise le moteur natif Godot et se distribue par GitHub Releases. Il n’existe aucune cible navigateur, PWA ou GitHub Pages.

![Le verger suspendu en mode avion après la mise à jour sur émulateur Android 12](docs/images/android.png)

## Commandes

| Geste | Écran tactile | Clavier | Manette |
| --- | --- | --- | --- |
| Marcher et courir | Brèves pressions, puis maintenir une direction pour courir | Flèches ou Q/D ou A/D, Maj pour marcher | Stick gauche analogique ou croix |
| Sauter | Saut, maintenir pour monter plus haut | Espace | A |
| Double saut | Relâcher puis toucher de nouveau en l’air | Espace deux fois | A deux fois |
| Lancer une flamme | Feu, maintenir puis relâcher pour charger | F ou X | X ou RB |
| Glisser au sol, plonger en l’air | Bas | ↓ ou S | Bas ou LB |
| Grimper et nager | Haut et Bas | ↑/↓ ou Z/S ou W/S | Stick ou croix |
| Porter, déposer, activer, traverser | Action près de l’objet | E ou C | Y |
| Ruée ou propulsion | Direction + Action en l’air ou sous l’eau | E ou C | Y |
| Pause | Bouton en haut à droite | Échap ou P | Start |
| Guide | Depuis le menu ou la pause | Tab | Select |
| Choisir et revenir | Toucher le bouton ou la flèche de retour | Entrée ou Espace, Échap | A, B |

Sur mobile, fais glisser ton pouce de **Feu** vers **Saut**, puis reviens sur Feu sans lever le doigt. Tu peux ainsi sauter une deuxième fois en gardant la charge. Lâche à l’éclat pour tirer.

- **Prends de l’élan.** Glisse en descente, roule sur tes ennemis et saute en bout de pente. Appuie sur Bas en l’air, puis sur Saut à l’impact pour gagner de la hauteur. Sur un mur strié, saute vers le mur opposé.
- **Retourne les attaques.** Traverse un petit projectile en ruée pour le renvoyer. Glisse contre un Roulon pour le lancer au ras du sol ou plonge dessus pour le propulser en cloche. Un Pavois expose son dos après sa charge.
- **Trace ton chemin.** Attrape la carapace du Tatou pour transpercer le schiste. Avec la couronne de nacre, charge un tir puis relâche pour poser un tremplin dans le vide. La couronne de givre te permet de geler les Croquepoms pour rebondir.
- **Observe les gardiens.** Les balises latérales annoncent leurs salves. Brise la défense de chaque phase, puis vise le sceau doré lorsqu’il s’ouvre. Certains sceaux blindés exigent un tir chargé ou une parade.

Les paramètres proposent le **mode gaucher**, la visibilité des commandes, les vibrations, les secousses, les astuces, deux volumes indépendants et un **contour du héros** facultatif. Le rendu **Auto** ajuste les détails en cours de jeu. **Qualité** et **Fluide** visent 60 images par seconde sur les appareils compatibles. **Éco 30** limite l’affichage à 30 images par seconde. La physique conserve 60 pas par seconde.

| Sur une fleur ouverte au-dessus du vide | Sous le chapeau royal |
| --- | --- |
| ![Chochodile en équilibre sur les pétales face au prochain bourgeon](docs/images/prairie.png) | ![Le Seigneur Champignon en combat](docs/images/champignon.png) |

## Les dix mondes

Chaque monde propose neuf traversées puis une approche et un combat contre son gardien. La campagne contient exactement **100 niveaux**. Le bestiaire révèle trois créatures par monde et affiche le gardien quand son niveau s’ouvre.

| Monde | À découvrir | Gardien du niveau 10 |
| --- | --- | --- |
| 1 · La prairie ensoleillée | Moulins à nacelles, bourgeons à enflammer et glissades en pente | Le Seigneur Champignon |
| 2 · La jungle luxuriante | Lianes en balancier, lotus à viser et tambours ailés | Le Roi des Lianes |
| 3 · Le désert mystérieux | Roulades dans les dunes, rochers en chasse et galeries de schiste | Le Golem des Sables |
| 4 · Les cavernes de cristal | Prismes inversés à chaque saut, miroirs et flammes réfléchies | Le Gardien des Cristaux |
| 5 · Le royaume aquatique | Marées, propulsion orientable et traversée des courants | Le Kraken des Profondeurs |
| 6 · Les montagnes enneigées | Glace fissurée, stalactites tremblantes et sauts de précision | Le Titan de Glace |
| 7 · Les îles célestes | Vol avec Zéphyr, vrilles, plané et vents ascendants | Le Dragon des Nuages |
| 8 · La cité mécanique | Rails doubles, aiguillages en plein saut et presses synchronisées | Le Colosse mécanique |
| 9 · Les terres volcaniques | Montée du magma, soupapes et rebonds sur le basalte | Le Gardien du Magma |
| 10 · La dimension cosmique | Petites planètes, apesanteur et ruées en diagonale | Le Maître du Chaos |

| Carte des mondes | Combat dans le royaume aquatique |
| --- | --- |
| ![La carte et les dix îles](docs/images/worlds.png) | ![Le Kraken des Profondeurs et le sceau vulnérable](docs/images/kraken.png) |

## Deux façons de parcourir les îles

**Aventure** permet d’explorer à son rythme. Entre dans les portails violets pour libérer les reliques des sanctuaires. Il faudra parfois suivre les lucioles dans l’ordre, résoudre un circuit ou éliminer les sentinelles. Depuis la pause, fais défiler le plan des sections pour retrouver une étoile manquée.

**Brasier** donne une vie et un objectif chronométré à chaque niveau ouvert. Dès le 1-1, tu as **44 secondes** pour rejoindre l’arrivée avec une série d’au moins **quatre gestes**. Chaque blessure coûte une seconde. Une vie trouvée en ajoute deux. Les drapeaux soignent sans sauvegarder. Les 27 types d’objectifs comprennent des courses sans dégâts, des rebonds sur créatures gelées et des vols de précision. Deux niveaux consécutifs ne proposent jamais le même type d’objectif. Les deux modes ont leurs propres records.

**Pour réussir le premier Brasier**, garde le Roulon violet en vie après le drapeau. Glisse contre lui pour l’envoyer droit devant toi. Le contact, les deux adversaires et la caisse sur son chemin peuvent suffire à enchaîner les quatre gestes.

| Les dix étapes de la prairie | Le premier défi Brasier |
| --- | --- |
| ![La carte interactive de la prairie](docs/images/itineraire.png) | ![Objectif et règles du premier Brasier](docs/images/brasier.png) |

**Passage azur.** En Aventure, cherche le niveau marqué sur la carte de chaque monde. Réunis ses trois étoiles au cours de la même traversée. Une arche ailée près de l’arrivée donne accès à une série de plateformes numérotées. Pose-toi dessus dans l’ordre puis rejoins la seconde arche avant la fin du chrono. Une chute ou un coup remet le défi à zéro. Le premier raccourci relie le **1-3 au 1-7**. Les niveaux intermédiaires restent accessibles en suivant le chemin normal.

## Collection, records et sauvegarde

Chaque niveau renferme trois étoiles et une relique. Les **300 étoiles**, **100 reliques** et **10 sceaux** complètent la collection. Les **693 fragments de cristal** et les **11 576 pièces** se trouvent parfois sur des chemins différents. Toutes les 50 pièces obtenues au cours d’un niveau, Chochodile gagne une vie. Les vies cachées s’ajoutent aux trois vies de départ. Le bouclier absorbe un coup, l’aimant attire les pièces et fragments, et les bottes accélèrent la course et les tirs.

Le drapeau soigne Chochodile et enregistre le dernier point de reprise. Après une chute, les objets récupérés depuis ce drapeau sont à reprendre, à l’exception des vies déjà octroyées. **Reprendre** revient au drapeau, **Recommencer** efface cette reprise et repart du début du niveau. Le jeu garde un seul point de reprise actif et les résultats permanents de tous les niveaux terminés.

Le portail doré valide ta traversée. Les étoiles et reliques restent acquises. En Aventure, les pièces et fragments distincts s’additionnent au fil des victoires. Un halo indique ceux qui te manquent. **Statistiques** ouvre le carnet des dix mondes pour choisir directement un parcours à compléter. Le temps cible accorde un bonus en Aventure. Seul Brasier impose une limite.

**Cours contre ton fantôme.** Termine une traversée depuis le départ sans mourir. Reviens dans le même mode pour voir ta meilleure course en bleu et comparer tes temps à chaque drapeau. Les réglages permettent de masquer le fantôme et les écarts séparément.

| Costume | Condition |
| --- | --- |
| Éclaireur | 5 étoiles |
| Soleil | 16 fragments |
| Corsaire | 5 reliques |
| Boréal | 75 étoiles |
| Lunaire | 10 sceaux |
| Couronné | 300 étoiles |

Les fragments débloquent aussi les traînées **Comète** (8), **Sakura** (38), **Luciole** (97), **Électrique** (220), **Aurore** (455) et **Arc-en-ciel** (693). Les victoires dans 5, 30 et 100 Brasiers différents débloquent **Fournaise**, **Éclipse** et **Supernova**. Tu gardes tes cristaux quand tu changes de tenue ou de traînée.

![Les costumes et leurs conditions dans la collection](docs/images/collection.png)

Le profil local est enregistré sous `user://voyage.save`. Une génération de secours et une vérification d’intégrité protègent le chargement après une interruption. Sur ordinateur, le dossier est généralement `%APPDATA%/Godot/app_userdata/Super Chochodile Bros/` sous Windows ou `~/.local/share/godot/app_userdata/Super Chochodile Bros/` sous Linux. Sur mobile, il se trouve dans l’espace privé de l’application. Une désinstallation peut le supprimer. Le jeu n’utilise aucun service de synchronisation.

## Développer

Installer [Godot 4.7.2 Standard](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable) et placer son exécutable dans le chemin de recherche sous le nom `godot`. Les sources utilisent GDScript et le moteur de rendu Compatibility. Ouvrir `project.godot` et appuyer sur **F5**, ou utiliser le terminal.

```bash
git clone https://github.com/FrancoisBasset/SuperChochodileBros.git
cd SuperChochodileBros
godot --headless --import
godot --path .
```

| Besoin | Commande depuis la racine |
| --- | --- |
| Ouvrir l’atelier au premier niveau | `godot --path . -s editor/workshop.gd -- --level 0` |
| Tests logiques et campagne | `bash scripts/test.sh logic` |
| Menus, atelier, rendu et campagne continue au toucher | `bash scripts/test.sh display` |
| Vérifier les détours et les pièces | `bash scripts/test.sh coins` |
| Rejouer la campagne au clavier, à la croix puis au stick simulés | `bash scripts/test.sh devices` |
| Exécuter les suites logique, pièces et affichage en parallèle | `bash scripts/test.sh ci` |
| Tester les sprites et les dix secondes d’attente sur les 100 départs | `godot --headless -s tests/sprites.gd` |
| Reprendre les sauvegardes des versions 1.0.1, 2.0.0 et 2.1.0 | `bash scripts/test_upgrade.sh 1.0.1`, `bash scripts/test_upgrade.sh 2.0.0`, `bash scripts/test_upgrade.sh 2.1.0` |
| Exporter une cible | `bash scripts/export.sh Linux` ou `Windows`, `Android`, `iOS` |
| Signer et valider l’APK | `bash scripts/sign_android.sh` avec les [variables privées](docs/Compilation.md#signature-android) |
| Assembler les quatre paquets après signature | `python3 scripts/package.py` |

L’atelier natif édite les niveaux en JSON et lance une partie isolée. Il est fourni avec les sources et exclu des applications de jeu. Le [guide de l’atelier](docs/Atelier.md) détaille les circuits et la procédure d’intégration.

![Éditeur natif avec palette, terrain et inspecteur JSON](docs/images/atelier.png)

### Organisation du dépôt

| Dossier ou fichier | Responsabilité |
| --- | --- |
| `game/main.gd` | Menus, cycle de vie, chargement, transitions et progression |
| `game/sim/` | Pas fixe, mouvement, collisions, zones, créatures, projectiles et gardiens |
| `game/visual/` | Caméra, parallaxe, décors en relief, éclairage, animation et particules |
| `game/ui/` | Écrans français, zones tactiles, navigation et affichage en jeu |
| `game/services/` | Commandes, chargement des atlas, son, profil et contrôles d’installation |
| `game/data/` | Catalogue, validation des niveaux et données des mondes |
| `levels/` | 100 parcours JSON, index de la carte et objectifs Brasier |
| `assets/` | Modèles 3D, dessins, sprites, polices, quinze musiques, dix ambiances et vingt-quatre effets |
| `scripts/sprites/` | Découpe des 21 poses, ancrage des accessoires, portraits et icône |
| `scripts/models/` | Outils pour [reconstruire les modèles](docs/Architecture.md#reconstruire-les-modèles) |
| `editor/` | Atelier de niveaux pour ordinateur |
| `tests/` et `scripts/` | Parcours rejouables, tests, préparation des plateformes et assemblage |

Les [notes techniques](docs/Architecture.md) présentent la simulation, les collisions et la sauvegarde. Le [guide des sprites](docs/Sprites.md) explique comment modifier les poses et reconstruire les portraits. La [procédure de compilation](docs/Compilation.md) couvre les outils, l’APK, les exports de bureau, les contrôles et les mises à jour.

### Validation

Le [workflow GitHub Actions](.github/workflows/native.yml) importe les sources, teste la simulation, joue les 100 niveaux, reprend la partie depuis les 325 drapeaux et vérifie les détours. Il teste les dix sorties secrètes, les cent défis Brasier, les deux cents fantômes, la géométrie des modèles et la reprise des sauvegardes des versions 1.0.1 et 2.0.0. Il vérifie le passage du profil à la vue de face au 600e pas de simulation dans les 100 niveaux. Il contrôle aussi les collisions sur 2 125 parcours supplémentaires à commandes irrégulières. Un second parcours enchaîne les 100 niveaux depuis le menu au moyen de contacts simulés et relit les sauvegardes sur disque. Le workflow contrôle aussi l’interface sous trois formats, les changements de monde, l’éditeur et les paquets exportés. Il exécute les binaires Linux et Windows, compile le projet pour iPhone et pour simulateur, puis lance le jeu sur iPhone simulé. Une comparaison vérifie que les quatre applications embarquent les mêmes données de jeu. Le certificat Android de contrôle est éphémère. La version publique est signée à part.

Les [résultats et limites des contrôles](docs/Validation.md) distinguent les parcours automatiques, les essais d’installation et les contrôles à effectuer sur appareils physiques. Pour signaler une anomalie, indiquer dans une [issue](https://github.com/FrancoisBasset/SuperChochodileBros/issues) la version, l’appareil, le niveau, la dernière action et, si possible, une capture.

## Crédits et droits

Projet de fans indépendant de François Basset, sans affiliation officielle. Le personnage, ses illustrations et les poses du jeu ont été adaptés à partir de la planche de Chochodile fournie pour le projet. Les personnages et les marques restent la propriété de leurs titulaires. La présence d’un fichier dans ce dépôt ne confère pas d’autorisation de redistribution de ces éléments par leurs ayants droit.

Décors, éléments graphiques et illustrations créés ou adaptés avec OpenAI Images. Musiques instrumentales, ambiances et effets produits pour le jeu avec Sound, puis montés et équilibrés pour le moteur. Le clic d’interface est une version raccourcie et modifiée du son d’atterrissage.

- [Godot Engine, licence MIT](notices/Godot-LICENSE.txt) et [composants tiers du moteur](notices/Godot-COPYRIGHT.txt).
- [Fredoka](assets/fonts/Fredoka-OFL.txt) et [Nunito](assets/fonts/Nunito-OFL.txt), SIL Open Font License 1.1.

[Nouveautés de la 2.1.1](docs/versions/2.1.1.md) · [Version 2.1.0](docs/versions/2.1.0.md) · [Version 2.0.0](docs/versions/2.0.0.md) · [Notes de version 1.0.1](docs/versions/1.0.1.md) · [Version initiale 1.0.0](docs/versions/1.0.0.md)
