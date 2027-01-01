# Validation de Super Chochodile Bros 2.0.0

[Retour au jeu](../README.md) · [Exécutions GitHub Actions](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml) · [Compiler en local](Compilation.md)

Les parcours ci-dessous sont automatisés et reproductibles dans Godot 4.7.2. Ils testent la possibilité de finir les niveaux, les sauvegardes et les collectes. Il reste à mesurer la fluidité et à évaluer le confort des commandes sur des téléphones physiques.

## Résultats de la campagne

| Vérification | Résultat observé |
| --- | --- |
| [Tests logiques](../tests/check_core.gd) | 5 470 contrôles réussis. Les parcours utilisent 34 types de surface, 40 types de zone, 31 types d’objet et 17 comportements ennemis. |
| [Géométrie](../tests/geometry.gd) | 3 097 contrôles de l’orientation des triangles, de la caméra et du traitement des surfaces visibles |
| [Installation](../game/services/install_check.gd) | 4 318 contrôles réussis, avec 49 fichiers audio, 23 bibliothèques de modèles et 100 démarrages de niveaux |
| [Aventure](../tests/campaign.gd) | 100 victoires sur 100 niveaux, dix gardiens battus, 300 étoiles, 100 reliques, 693 fragments et 52 vies cachées |
| Reprises du parcours | 325 drapeaux sur 325. Chaque reprise se termine par une victoire. |
| [Passages azur](../tests/azure.json) | 10 sorties sur 10 vers le niveau attendu et 35 reprises réussies sur les trajets concernés |
| [Brasier](../levels/brasier.json) | 100 objectifs atteints sur 100 dans le temps imparti, aucune vie perdue |
| [Fantômes](../tests/records.gd) | 200 relectures complètes dans les deux modes, 650 temps intermédiaires et 1 173 116 positions comparées pas à pas |
| [Détours](../tests/coins.gd) | 11 576 pièces sur 11 576 atteintes sur les chemins principaux et 2 329 détours. Chaque cache est ouverte. |
| [Collisions](../tests/collisions.gd) | 3 séries de 2 125 essais supplémentaires. Aucun échec sur 5 333 495 pas contrôlés, parcours de référence inclus. |
| [Campagne continue](../tests/traversal.gd) | 100 victoires, 122 182 événements tactiles simulés, jusqu’à quatre contacts simultanés et 325 sauvegardes relues sur disque |
| Autres commandes simulées | 100 victoires sur 100 au clavier, puis à la croix, puis au stick. Chaque passage envoie 121 842 événements en jeu et 340 contacts dans les menus. Le test du stick inclut 48 528 changements d’axe. |
| [Interface](../tests/interface.gd) | 1 430 contrôles réussis par format en 1 280 × 720, 1 640 × 720 et 1 024 × 768 |
| [Entraînement](../tests/practice.gd) | 24 exercices rejoués au clavier, au toucher et à la manette avec 312 événements simulés et 220 contrôles |
| [Rendu](../tests/visual.gd) | 1 883 images échantillonnées dans les 100 niveaux, y compris les phases des gardiens et les changements rapides de monde |
| [Atelier](../editor/workshop.gd) | Placement, duplication, suppression, annulation et modification des métadonnées. Sur une copie isolée des sources, intégration et vérification de la copie de secours pour les 100 emplacements. |

![Carnet de voyage pendant un essai d’interface](images/carnet.png)

Le parcours tactile continu a ramassé 8 808 pièces. Le contrôle distinct des détours vérifie l’accès aux autres pièces en recommençant au départ de chaque niveau. Un détour doit mener à un appui sûr, à la nage ou à la victoire. Il peut s’arrêter avant le portail. Pour ajouter les objets au carnet en jeu, il faut ensuite finir le niveau.

Le pilote termine l’Aventure en 586 558 pas de physique, soit 2 h 42 min 56 s de simulation. Il connaît les lieux et choisit ses gestes avec précision. Ce temps ne prédit pas celui d’une première partie humaine.

## Progression de la difficulté

Le pilote tente le même trajet de collecte dans les deux modes. Dans Brasier, on mesure la marge à l’arrivée en divisant le temps restant, bonus et pénalités compris, par le temps initial. Le tableau donne la médiane des dix marges pour chaque monde. On compte les impulsions de saut et de double saut émises par le moteur, ainsi que les coups reçus sur les dix parcours.

| Monde | Types d’objectif | Sauts | Coups reçus | Marge médiane |
| --- | ---: | ---: | ---: | ---: |
| 1 · Prairie | 9 | 403 | 8 | 19,8 % |
| 2 · Jungle | 8 | 479 | 10 | 19,0 % |
| 3 · Désert | 10 | 620 | 21 | 17,9 % |
| 4 · Cristal | 9 | 678 | 18 | 18,0 % |
| 5 · Royaume aquatique | 9 | 420 | 23 | 17,9 % |
| 6 · Montagnes | 10 | 745 | 22 | 16,8 % |
| 7 · Îles célestes | 9 | 707 | 21 | 15,8 % |
| 8 · Cité mécanique | 9 | 732 | 22 | 16,2 % |
| 9 · Volcans | 10 | 750 | 29 | 15,7 % |
| 10 · Cosmos | 10 | 797 | 25 | 15,2 % |

Ces chiffres décrivent le parcours du pilote. Un joueur peut choisir un autre chemin, notamment en laissant de côté des trésors. Le contrôle des objectifs vérifie que les 27 types sont utilisés, que deux niveaux consécutifs ne proposent jamais le même et que chaque monde en propose au moins huit.

## Mettre à jour depuis la version 1.0.1

Le [test de migration](../scripts/test_upgrade.sh) extrait la révision `069a0e6`, joue les 100 parcours de la première édition et écrit 325 profils avec le moteur de cette version. Il importe ensuite ces profils dans le jeu actuel et tente de terminer chaque parcours. La reprise a réussi à chacun des 325 drapeaux. Le pilote a gagné immédiatement pour 317 d’entre eux et après un décalage initial de 17 ou 49 pas pour huit d’entre eux.

Une installation Android 1.0.1 a également reçu l’APK 2.0.0 signé avec le même certificat en mode avion. Le système a conservé la date de première installation et la partie a retrouvé ses six étoiles, ses six fragments et le niveau 1-3.

## Du premier lancement au fantôme

Un essai distinct a utilisé le jeu Linux extrait de l’archive, sans option de diagnostic, avec un profil vierge et des événements clavier et souris envoyés par le serveur d’affichage X11. La tentative a commencé sur l’écran titre. Plusieurs pauses ont permis de consulter les deux tronçons de la carte. La glissade sur le Roulon après le drapeau a contribué à l’enchaînement. Le portail a validé le premier Brasier en **28,28 s de jeu**, avec une série maximale de six gestes et 3 717 points. Le niveau 1-2 s’est déverrouillé.

Après fermeture et redémarrage, le record et l’écho étaient présents sur la carte. Pendant la deuxième tentative, Chochodile est resté immobile au départ et l’écho du premier parcours a sauté sur la roue.

| Victoire en 1 024 × 576 | Relecture après redémarrage en 1 366 × 768 |
| --- | --- |
| ![Premier Brasier remporté au clavier](images/record.png) | ![Le fantôme rejoint le moulin pendant que Chochodile attend](images/echo.png) |

## Reproduire les essais

Après `godot --headless --import`, exécuter `bash scripts/test.sh` depuis la racine sur une machine disposant d’un écran ou avec [Xvfb](Compilation.md). Le lanceur interrompt la suite en cas de code de retour anormal, d’erreur moteur, de fuite signalée à la sortie ou de résultat attendu manquant. Les journaux détaillés sont dans `build/logs/`.

```bash
bash scripts/test.sh logic
bash scripts/test.sh display
bash scripts/test.sh coins
bash scripts/test.sh devices
bash scripts/test_upgrade.sh
godot --headless -s tests/collisions.gd -- 292045
godot --headless -s tests/collisions.gd -- 148225
godot --headless -s tests/campaign.gd -- format
godot --headless -s tests/campaign.gd -- 0 9 99 resume trace
godot --headless -s tests/campaign.gd -- 2 azure resume
godot --headless -s tests/campaign.gd -- 0 9 99 blaze
godot --headless -s tests/campaign.gd -- blaze pace
godot --headless -s tests/coins.gd -- 99
```

Pour enregistrer des images pendant une passe graphique, choisir des dossiers locaux hors des ressources du jeu.

```bash
godot --audio-driver Dummy --resolution 1280x720 -s tests/interface.gd -- build/interface
godot --audio-driver Dummy --resolution 960x540 -s tests/traversal.gd -- build/campagne
godot --audio-driver Dummy --resolution 1280x720 -s tests/visual.gd -- --out build/scenes --touch 0:3:8 49:boss:0 99:boss:2
```

La syntaxe du dernier sélecteur est `identifiant:repère:pas` pour un point de la route ou `identifiant:boss:phase` pour le combat. Les identifiants des niveaux et des phases commencent à 0.

### Méthode de contrôle

- Le [pilote](../tests/pilot.gd) lit les [repères du parcours](../tests/routes.json) et émet des commandes. Il ne modifie ni les positions ni les points de vie ou les déblocages. Le test principal impose une victoire, les trois étoiles, la relique, chaque fragment, chaque vie cachée ainsi que les aimants, bottes et boucliers placés comme objets. Les reprises passent par la sérialisation JSON.
- Chaque série de collisions utilise cinq essais à chacun des 100 départs et des 325 drapeaux. Le test modifie la direction et les boutons tous les 1 à 38 pas pendant 570 pas au maximum. Il vérifie les limites, la position des pieds sur le support et les intersections avec les solides avec une marge de 0,15 unité. La suite standard fixe la graine à `112354`. Les deux autres graines et la commande `devices` permettent de reproduire les essais complémentaires.
- Le test continu crée un profil privé de test, ouvre les menus par leurs zones tactiles et suit la progression normale **Suivant → Monde suivant → En route !**. Une simulation de référence fournit les appuis. Par défaut, la partie mesurée reçoit uniquement des contacts tactiles à l’entrée de l’application. Avec `devices`, le test recommence trois fois en changeant les commandes pendant les niveaux. Chaque pas compare le mouvement et l’état. Le test lit les sauvegardes depuis le disque, ouvre les crédits, consulte les statistiques puis équipe la couronne et vérifie le profil. Le test alterne les dispositions droitier et gaucher. Il accélère les calculs entre deux dessins.
- Chaque [détour](../tests/branches.json) commence au premier pas du niveau et rejoue les commandes de référence jusqu’à la bifurcation, puis une liste de triplets `[durée, axe, boutons]`. La pièce ne compte que si le trajet de test finit au sol, dans l’eau en vie ou par une victoire. La somme couvre les pièces accessibles sur plusieurs essais.
- Le test d’interface utilise aussi des situations préparées, notamment un dernier cœur perdu et une collection complète, pour contrôler des menus précis. La progression du test continu reste indépendante de ces situations.
- Le contrôle de rendu échantillonne les traversées et les phases de combat. Des textures chargées à la demande passent d’un monde à l’autre. Cette passe contrôle le dessin. Les temps de rendu sont mesurés séparément.

## Comparer les exports

[Le contrôle des paquets](../scripts/check_exports.py) a retrouvé 440 ressources de jeu sur chaque plateforme, dont les 104 fichiers JSON, 69 scripts compilés, 49 sons, 23 bibliothèques 3D et 6 shaders. Il vérifie séparément le réglage de l’écran de démarrage d’iOS. Une copie isolée a reproduit le même exécutable Linux, les deux fichiers Windows, les 47 fichiers du projet Xcode et le contenu des 560 entrées de l’APK avant signature. La signature et les dates figurant dans les archives peuvent différer.

Sur des copies en mémoire, le contrôle a détecté la suppression d’un script, la modification de la carte, l’ajout d’une ressource étrangère et le changement des réglages iOS.

## Plateformes

| Cible | Contrôles |
| --- | --- |
| Android | Signature v2 et v3, alignement, SDK minimal 24 et cible 36, trois architectures, autorisation VIBRATE seule, ressources et campagne embarquées. Mise à jour par ADB sur émulateur Android 12 x86_64 avec ANGLE, ouverture en mode avion, déplacement, saut, tir, pause et reprise en paysage. |
| Linux | Exécution du binaire x86_64 extrait de l’archive, vérification du contenu embarqué, démarrage avec rendu OpenGL et commandes tactiles simulées en 1 565 × 720 |
| Windows | La tâche Windows exécute le jeu x64 et son paquet avec `--headless -- --verify-installation`. Ce test vérifie le contenu embarqué sans fenêtre graphique. |
| iOS | La tâche macOS compile la configuration Release pour appareil arm64 et simulateur Intel, puis installe et lance l’application sur iPhone simulé. Le test envoie trois contacts, vérifie le mouvement, le saut et la flamme, puis le relâchement des contacts et la zone sûre. |

![Le niveau 1-3 en mode avion sur émulateur Android 12](images/android.png)

![Le départ en paysage sur le simulateur iPhone avec déplacement, saut et tir](images/iphone.png)

La [compilation de la campagne 2.0.0](https://github.com/FrancoisBasset/SuperChochodileBros/actions/runs/53097425028) a validé les quatre exports. La capture ci-dessus provient du simulateur iPhone 17 Pro en 2 622 × 1 206. Sur un espace logique de 1 565 × 720, la zone utilisable pour les commandes mesure environ 1 317 × 658. Les tests de variété et de comparaison des ressources ont été ajoutés après cette compilation.

Le contrôle Apple passe `SCB_VERIFY_TOUCH=1` à l’application et enregistre deux captures et `scb-touch-result.txt` dans son espace local. Le diagnostic utilise un profil en mémoire. Sur un ordinateur Linux avec écran, la même vérification est accessible par `SCB_VERIFY_TOUCH=1 godot --audio-driver Dummy --resolution 1565x720`.

Les [exécutions GitHub Actions](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml) conservent leurs journaux et les images du simulateur pendant sept jours. Les [paquets de publication](https://github.com/FrancoisBasset/SuperChochodileBros/releases/tag/v2.0.0) sont conservés séparément.

## Coût du rendu

[Le banc de mesure](../tests/performance.gd) avance la simulation d’un pas par image, ignore huit images d’amorçage et affiche la médiane puis le 95e centile. Le champ `eco` compare le palier Fluide à Qualité sans imposer de limite de cadence pendant la mesure. Pour tester le premier niveau et la dernière arène, lancer la commande suivante.

```bash
godot --audio-driver Dummy --resolution 1280x720 -s tests/performance.gd -- 0 99 short
```

Sur 30 images du départ en Qualité à 1 280 × 720 sous Linux, le nombre médian de primitives dessinées est passé de 278 770 à 156 237 après optimisation des modèles de la 2.0, soit environ 44 % de moins. Ces essais utilisent le rendu logiciel llvmpipe. Les temps de calcul obtenus sur cette machine ne prédisent pas la cadence sur une puce graphique mobile.

## Limites et vérifications sur matériel

Les tests mobiles utilisent un émulateur et un simulateur. La compilation pour appareil Apple est réalisée sans certificat. La fluidité à 60 images/s, les vibrations et l’autonomie n’ont pas été mesurées sur téléphone physique. L’émulateur Android utilise `swangle` et OpenGL ES 3 sans accélération matérielle. L’interface système a demandé d’attendre au lancement. Le moteur a recompilé un shader en cache. Après l’arrêt volontaire de l’application et la commande de fermeture, le processus hôte de l’émulateur a quitté avec une erreur de segmentation. Aucun arrêt du jeu n’a été observé pendant la partie. Les performances et la prise en charge des pilotes mobiles restent à mesurer.

Avant une soumission en boutique, prévoir des essais sur un téléphone Android d’entrée de gamme et un modèle récent, un iPhone à encoche et un iPad. Sur chaque appareil, contrôler les points suivants.

- Installer la version signée, démarrer sans réseau et parcourir une section avec saut, tir, action et direction simultanés. Vérifier les deux orientations paysage et le mode gaucher.
- Tester le verrouillage de l’écran, la perte de focus, la reprise, une interruption audio, le redémarrage depuis un drapeau et une mise à jour conservant le profil.
- Mesurer la régularité des images, les pointes de mémoire et l’autonomie avec Auto, Qualité, Fluide et Éco 30, notamment dans les combats 9-10 et 10-10.
- Tester la vibration avec le réglage activé puis désactivé, et une manette physique avec déconnexion en cours de jeu. Contrôler les volumes de la musique et des effets séparément.
- Pour toute anomalie, indiquer l’appareil, la version du système, le niveau, le dernier drapeau et la suite des gestes dans une [issue](https://github.com/FrancoisBasset/SuperChochodileBros/issues).
