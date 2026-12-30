# Super Chochodile Bros

[![Tests et compilation](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml/badge.svg?branch=master)](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml)

**[Télécharger le jeu](https://github.com/FrancoisBasset/SuperChochodileBros/releases/latest)** · [Voir les 10 mondes en vidéo](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v1.0.0/SuperChochodileBros-1.0.0-Gameplay.mp4) · [Commandes](#commandes) · [Mondes](#les-dix-mondes) · [Créer un niveau](docs/Atelier.md) · [Changer les sprites](docs/Sprites.md) · [Compilation](docs/Compilation.md)

![Super Chochodile Bros, écran de démarrage animé](docs/images/titre.png)

Une pluie d’étoiles a brisé la constellation des Brasiers. Chochodile part en quête des dix sceaux qui lui rendront son éclat. Dans la prairie, les pièces dessinent la courbe d’un saut. Plus loin, il faudra transporter un orbe à travers la jungle, se laisser porter par les vents et guetter la brève ouverture d’un sceau sous les attaques d’un gardien.

Jeu de plateforme et d’aventure **natif**, en français, pour un joueur en mode paysage. Les niveaux, les décors, les musiques et les effets sont fournis avec l’application. La campagne et la sauvegarde fonctionnent hors connexion dès l’installation.

## Installer et jouer

| Appareil | Version 1.0.1 | Installation |
| --- | --- | --- |
| Android | [APK signé](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v1.0.1/SuperChochodileBros-1.0.1-Android.apk) | Android 7+, OpenGL ES 3, ARM 32/64 bits ou x86_64. Ouvrir le fichier depuis le téléphone et confirmer l’installation. |
| Windows | [ZIP x64](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v1.0.1/SuperChochodileBros-1.0.1-Windows-x86_64.zip) | Extraire l’archive en entier et ouvrir `SuperChochodileBros.exe`. Garder le fichier `.pck` à côté. |
| Linux | [TAR.GZ x86_64](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v1.0.1/SuperChochodileBros-1.0.1-Linux-x86_64.tar.gz) | Extraire l’archive, ouvrir le dossier obtenu et lancer `./SuperChochodileBros.x86_64`. |
| iPhone et iPad | [Projet Xcode](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v1.0.1/SuperChochodileBros-1.0.1-iOS-Xcode.zip) | Sur Mac, compiler le projet inclus pour le simulateur ou le signer avec une équipe Apple pour un appareil physique. [Guide détaillé](docs/iOS.md) |

**Mise à jour Android** — Si la version 1.0.0 est déjà installée, ouvre le nouvel APK directement et choisis **Mettre à jour**. Garde l’application installée pour conserver ta sauvegarde.

Les [empreintes SHA-256](https://github.com/FrancoisBasset/SuperChochodileBros/releases/download/v1.0.1/SHA256SUMS.txt) permettent de contrôler le fichier téléchargé. Sur Android, si le système le demande, autoriser temporairement l’application qui ouvre cet APK à installer des applications, puis révoquer cette autorisation. Sur Windows, l’exécutable est publié sans certificat Authenticode.

Lance **Commencer → Jouer → En route !** pour entrer dans la prairie. **Mondes** affiche l’itinéraire et donne accès aux niveaux déjà ouverts. **Guide** présente les gestes, les pièges et les mécanismes. Le jeu utilise le moteur natif Godot et se distribue par GitHub Releases. Il n’existe aucune cible navigateur, PWA ou GitHub Pages.

![Le départ sur Android en mode avion avec les boutons tactiles et l’affichage des objets](docs/images/android.png)

## Commandes

| Geste | Écran tactile | Clavier | Manette |
| --- | --- | --- | --- |
| Marcher et courir | Brèves pressions, puis maintenir une direction pour courir | Flèches ou Q/D ou A/D, Maj pour marcher | Stick gauche analogique ou croix |
| Sauter | Saut, maintenir pour monter plus haut | Espace | A |
| Double saut | Relâcher puis toucher de nouveau en l’air | Espace deux fois | A deux fois |
| Lancer une flamme | Feu, maintenir pour tirer en continu | F ou X | X ou RB |
| Glisser au sol, plonger en l’air | Bas | ↓ ou S | Bas ou LB |
| Grimper et nager | Haut et Bas | ↑/↓ ou Z/S ou W/S | Stick ou croix |
| Porter, déposer, activer, traverser | Action près de l’objet | E ou C | Y |
| Pause | Bouton en haut à droite | Échap ou P | Start |
| Guide | Depuis le menu ou la pause | Tab | Select |
| Choisir et revenir | Toucher le bouton ou la flèche de retour | Entrée ou Espace, Échap | A, B |

Les directions et les boutons se combinent avec plusieurs doigts. Les paramètres proposent un **mode gaucher**, la visibilité des commandes, les vibrations, les secousses, les astuces, un volume musical et un volume des effets et ambiances. Le mode **Économie** limite le rendu à 30 images par seconde et réduit les effets. Le mode normal vise 60 images par seconde. La simulation utilise 60 pas par seconde dans les deux cas.

- Atterris sur les créatures sans épines pour rebondir. Utilise le plongeon contre les ennemis cuirassés et les caisses.
- Tire sur les vasques, glisse contre les gongs et plonge sur les dalles. Les interrupteurs lumineux alimentent certains ponts pour une durée limitée.
- Les brumes brillantes et les portails violets signalent un détour. Rejoins le socle correspondant si tu transportes un orbe.
- Un gardien change deux fois de phase. Surveille les avertissements au sol et vise le sceau doré quand il s’ouvre. Une flamme inflige un point de dégâts, une attaque plongeante réussie en inflige deux.

| Premier double saut | Sous le chapeau royal |
| --- | --- |
| ![Saut et flammes dans la prairie](docs/images/prairie.png) | ![Le Seigneur Champignon en combat](docs/images/champignon.png) |

## Les dix mondes

Chaque monde propose neuf traversées puis une approche et un combat contre son gardien. La campagne contient exactement **100 niveaux**. Le bestiaire révèle trois créatures par monde et affiche le gardien quand son niveau s’ouvre.

| Monde | À découvrir | Gardien du niveau 10 |
| --- | --- | --- |
| 1 · La prairie ensoleillée | Premiers rebonds, passages bas et ponts à alimenter | Le Seigneur Champignon |
| 2 · La jungle luxuriante | Lianes, bassins, radeaux et fleurs à ressort | Le Roi des Lianes |
| 3 · Le désert mystérieux | Sable instable, rafales et tempêtes | Le Golem des Sables |
| 4 · Les cavernes de cristal | Sols intermittents, prismes, rayons et runes | Le Gardien des Cristaux |
| 5 · Le royaume aquatique | Nage, courants et plongées entre les coraux | Le Kraken des Profondeurs |
| 6 · Les montagnes enneigées | Patinage, gel, blocs à faire fondre et geysers | Le Titan de Glace |
| 7 · Les îles célestes | Nuages fragiles, ascensions dans le vent et orages | Le Dragon des Nuages |
| 8 · La cité mécanique | Convoyeurs, scies, pistons, vapeur et circuits | Le Colosse mécanique |
| 9 · Les terres volcaniques | Éruptions, lave et averses de roches | Le Gardien du Magma |
| 10 · La dimension cosmique | Gravité réduite, portails et trajectoires en spirale | Le Maître du Chaos |

| Carte des mondes | Combat dans le royaume aquatique |
| --- | --- |
| ![La carte et les dix îles](docs/images/worlds.png) | ![Le Kraken des Profondeurs et le sceau vulnérable](docs/images/kraken.png) |

## Collection, records et sauvegarde

Chaque niveau renferme trois étoiles et une relique. Les **300 étoiles**, **100 reliques** et **10 sceaux** complètent la collection. Les 580 fragments de cristal et les 8 824 pièces se trouvent parfois sur des chemins différents. Toutes les 50 pièces obtenues au cours d’un niveau, Chochodile gagne une vie. Les vies cachées s’ajoutent aux trois vies de départ. Le bouclier absorbe un coup, l’aimant attire les pièces et fragments, et les bottes accélèrent la course et les tirs.

Le drapeau soigne Chochodile et enregistre le dernier point de reprise. Après une chute, les objets récupérés depuis ce drapeau sont à reprendre, à l’exception des vies déjà octroyées. **Reprendre** revient au drapeau, **Recommencer** efface cette reprise et repart du début du niveau. Le jeu garde un seul point de reprise actif et les résultats permanents de tous les niveaux terminés.

Le portail doré valide la traversée. Les étoiles et reliques restent acquises au fil des victoires. Le jeu conserve séparément le meilleur temps, le meilleur score et les meilleurs nombres de pièces et de fragments par niveau. Tu peux rejouer tout niveau terminé depuis la carte. Le temps cible accorde un bonus et ne met jamais fin à une partie.

| Costume | Condition |
| --- | --- |
| Éclaireur | 5 étoiles |
| Soleil | 16 fragments |
| Corsaire | 5 reliques |
| Boréal | 75 étoiles |
| Lunaire | 10 sceaux |
| Couronné | 300 étoiles |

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
| Exécuter la suite de la CI avec un écran disponible | `bash scripts/test.sh` |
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
| `levels/` | 100 fichiers JSON indépendants et un index léger pour la carte |
| `assets/` | Dessins, sprites, polices, douze musiques, dix ambiances et vingt-quatre effets |
| `editor/` | Atelier de niveaux pour ordinateur |
| `tests/` et `scripts/` | Parcours rejouables, tests, préparation des plateformes et assemblage |

Les [notes techniques](docs/Architecture.md) présentent la simulation, les collisions et la sauvegarde. Le [guide des sprites](docs/Sprites.md) explique comment remplacer les 24 poses actuelles. La [procédure de compilation](docs/Compilation.md) couvre les outils, l’APK, les exports de bureau, les contrôles et les mises à jour.

### Validation

Le [workflow GitHub Actions](.github/workflows/native.yml) importe les sources, teste la simulation, joue les 100 niveaux, reprend la partie depuis les 325 drapeaux et vérifie les détours. Il contrôle aussi les collisions sur 2 125 parcours supplémentaires à commandes irrégulières. Un second parcours enchaîne les 100 niveaux depuis le menu au moyen de contacts simulés et relit les sauvegardes sur disque. Le workflow contrôle aussi l’interface sous trois formats, les changements de monde, l’éditeur et les paquets exportés. Il exécute les binaires Linux et Windows, compile le projet pour iPhone et pour simulateur, puis lance le jeu sur iPhone simulé. Le certificat Android de contrôle est éphémère. La version publique est signée à part.

Les [résultats et limites des contrôles](docs/Validation.md) distinguent les parcours automatiques, les essais d’installation et les contrôles à effectuer sur appareils physiques. Pour signaler une anomalie, indiquer dans une [issue](https://github.com/FrancoisBasset/SuperChochodileBros/issues) la version, l’appareil, le niveau, la dernière action et, si possible, une capture.

## Crédits et droits

Projet de fans indépendant de François Basset, sans affiliation officielle. Le personnage, ses illustrations et les poses du jeu ont été adaptés à partir de la planche de Chochodile fournie pour le projet. Les personnages et les marques restent la propriété de leurs titulaires. La présence d’un fichier dans ce dépôt ne confère pas d’autorisation de redistribution de ces éléments par leurs ayants droit.

Décors, éléments graphiques et illustrations créés ou adaptés avec OpenAI Images. Musiques instrumentales, ambiances et effets produits pour le jeu avec Sound, puis montés et équilibrés pour le moteur. Le clic d’interface est une version raccourcie et modifiée du son d’atterrissage.

- [Godot Engine, licence MIT](notices/Godot-LICENSE.txt) et [composants tiers du moteur](notices/Godot-COPYRIGHT.txt).
- [Fredoka](assets/fonts/Fredoka-OFL.txt) et [Nunito](assets/fonts/Nunito-OFL.txt), SIL Open Font License 1.1.

[Notes de version 1.0.1](docs/versions/1.0.1.md) · [Version initiale 1.0.0](docs/versions/1.0.0.md)
