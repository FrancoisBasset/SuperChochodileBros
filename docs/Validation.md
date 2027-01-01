# Validation de Super Chochodile Bros 2.1.1

[Retour au jeu](../README.md) · [Exécutions GitHub Actions](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml) · [Compiler en local](Compilation.md)

Les parcours ci-dessous sont automatisés et reproductibles dans Godot 4.7.2. Ils testent la possibilité de finir les niveaux, les sauvegardes et les collectes. Il reste à mesurer la fluidité et à évaluer le confort des commandes sur des téléphones physiques.

## Résultats de la campagne

| Vérification | Résultat observé |
| --- | --- |
| [Tests logiques](../tests/check_core.gd) | 5 511 contrôles réussis. Les parcours utilisent 34 types de surface, 40 types de zone, 31 types d’objet et 17 comportements ennemis. |
| [Géométrie](../tests/geometry.gd) | 3 097 contrôles de l’orientation des triangles, de la caméra et du traitement des surfaces visibles |
| [Installation](../game/services/install_check.gd) | 4 266 contrôles réussis, avec 49 fichiers audio, 22 bibliothèques de modèles et 100 démarrages de niveaux |
| [Sprites](../tests/sprites.gd) | 839 contrôles, dont les 21 poses, les marges, le tir indépendant et le regard avec reprise du mouvement sur les 100 départs |
| [Aventure](../tests/campaign.gd) | 100 victoires sur 100 niveaux, dix gardiens battus, 300 étoiles, 100 reliques, 693 fragments et 52 vies cachées |
| Reprises du parcours | 325 drapeaux sur 325. Chaque reprise se termine par une victoire. |
| [Passages azur](../tests/azure.json) | 10 sorties sur 10 vers le niveau attendu et 35 reprises réussies sur les trajets concernés |
| [Brasier](../levels/brasier.json) | 100 objectifs atteints sur 100 dans le temps imparti, aucune vie perdue |
| [Fantômes](../tests/records.gd) | 200 relectures complètes dans les deux modes, 650 temps intermédiaires et 1 173 116 positions comparées pas à pas |
| [Détours](../tests/coins.gd) | 11 576 pièces sur 11 576 atteintes sur les chemins principaux et 2 329 détours. Chaque cache est ouverte. |
| [Collisions](../tests/collisions.gd) | 3 séries de 2 125 essais supplémentaires. Aucun échec sur 5 333 495 pas contrôlés, parcours de référence inclus. |
| [Campagne continue](../tests/traversal.gd) | 100 victoires, 122 182 événements tactiles simulés, jusqu’à quatre contacts simultanés et 325 sauvegardes relues sur disque |
| Autres commandes simulées | 100 victoires sur 100 au clavier, puis à la croix, puis au stick. Chaque passage envoie 121 842 événements en jeu et 340 contacts dans les menus. Le test du stick inclut 48 528 changements d’axe. |
| [Interface](../tests/interface.gd) | 1 529 contrôles par format en 1 280 × 720, 1 640 × 720 et 1 024 × 768 |
| [Entraînement](../tests/practice.gd) | 24 exercices rejoués au clavier, au toucher et à la manette avec 312 événements simulés et 430 contrôles |
| [Rendu](../tests/visual.gd) | 1 883 images échantillonnées dans les 100 niveaux, y compris les phases des gardiens et les changements rapides de monde |
| [Atelier](../editor/workshop.gd) | Placement, duplication, suppression, annulation et modification des métadonnées. Sur une copie isolée des sources, intégration et vérification de la copie de secours pour les 100 emplacements. |

![Carnet de voyage pendant un essai d’interface](images/carnet.png)

Le parcours tactile continu a ramassé 8 808 pièces. Le contrôle distinct des détours vérifie l’accès aux autres pièces en recommençant au départ de chaque niveau. Un détour doit mener à un appui sûr, à la nage ou à la victoire. Il peut s’arrêter avant le portail. Pour ajouter les objets au carnet en jeu, il faut ensuite finir le niveau.

Le pilote termine l’Aventure en 586 558 pas de physique, soit 2 h 42 min 56 s de simulation. Il connaît les lieux et choisit ses gestes avec précision. Ce temps ne prédit pas celui d’une première partie humaine.

## Le regard au bout de dix secondes

Dans le test [des sprites](../tests/sprites.gd), chaque départ utilise les surfaces, les ennemis et le chronomètre du niveau chargé. Le héros reste de profil pendant les 599 premiers pas. Au pas 600, sa pose devient `look` sans changer sa position ni sa direction de tir. Le pilote attend encore douze pas puis vérifie que le premier saut déclenche immédiatement une impulsion vers le haut. Les tests de commandes couvrent aussi les deux directions opposées, les appuis brefs, les boutons maintenus, la zone morte du stick, la reprise après une pause et les tirs chargés.

Dans la jungle, le pilote du 2-3 entre dans un lotus avec les commandes ordinaires. Au pas 599, Chochodile garde sa pose de saut. Au pas 600, la pose de face apparaît au même endroit. Le saut suivant le propulse dans la direction indiquée. Un test de trajectoire compare le vol obtenu à l’arc de visée.

Les 24 exercices manuels vérifient le même délai avant la première commande, au toucher, au clavier et à la manette. L’exercice reste à son point de départ. Trois exercices distribuent leur équipement pendant un premier pas de préparation. Le test d’interface attend dix secondes dans « Double saut », puis réussit le geste avec les boutons tactiles.

La 2.1.1 vérifie le vestiaire après une rotation du personnage. Relâcher le doigt, recevoir une annulation du système, passer en arrière-plan ou perdre le focus doivent tous libérer le geste. Après un geste annulé, le premier appui doit fonctionner et le délai doit repartir. Le test vérifie aussi qu’un second doigt posé sur une commande reste actif, qu’une annulation n’active aucun bouton et que la pose choisie reste disponible après le regard.

![Chochodile face au joueur, avec le costume Soleil, après dix secondes dans le vestiaire](images/vestiaire.png)

Les deux images suivantes proviennent du binaire Linux dans l’archive de distribution. Elles ont été enregistrées par le contrôle tactile, qui avance la simulation jusqu’aux deux pas à comparer. Le rendu peut tourner à une autre fréquence.

| Pas 599 à 60 Hz | Pas 600 à 60 Hz |
| --- | --- |
| ![Dernier instant de profil](images/profil.png) | ![Regard de face et portrait dans la barre de vie](images/regard.png) |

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

## Reprendre une partie des versions précédentes

Le [test de migration](../scripts/test_upgrade.sh) extrait la révision `069a0e6`, joue les 100 parcours de la première édition et écrit 325 profils avec le moteur de cette version. Il importe ensuite ces profils dans le jeu actuel et tente de terminer chaque parcours. La reprise a réussi à chacun des 325 drapeaux. Le pilote a gagné immédiatement pour 317 d’entre eux et après un décalage initial de 17 ou 49 pas pour huit d’entre eux.

Le même test avec la révision `3eafc89` de la version 2.0.0 a validé **325 reprises sur 325** sans décalage. Le pilote a joué 586 558 pas pour les sauvegardes et 998 155 pour les reprises.

Sur l’émulateur Android 12, la même installation est passée de la version 1.0.1 à la 2.0.0, puis à la 2.1.0. Les trois APK ont la même clé de signature. En mode avion, Android a accepté la mise à jour du code de version 3 au 4 en conservant la date de première installation. Le menu a retrouvé les six étoiles, les six fragments, le costume Éclaireur et le niveau 1-3, « Le verger suspendu ».

Pour la 2.1.1, le test repart aussi de la 2.1.0 (`54e490a`). Le pilote a relu 325 sauvegardes et rejoint l’arrivée depuis chacun des 325 drapeaux sans décalage. Le pilote a joué 586 558 pas pour les sauvegardes et 998 155 pour les reprises.

## Rejouer contre un fantôme de la 2.0.0

Le jeu Linux extrait de l’archive, sans option de diagnostic, a rouvert la copie d’un profil créé sur la version 2.0.0. Ce profil contenait un record de 28,28 secondes et 3 717 points au premier Brasier. La carte confirme ce record et le déblocage du 1-2. Au départ du 1-1, le fantôme a sauté sur la roue pendant que le héros attendait. Après dix secondes sur les 44 disponibles, seul le héros contrôlé s’est tourné de face. La flèche gauche et la touche Espace ont permis de repartir.

| Record de la version précédente | Relecture sur le premier moulin |
| --- | --- |
| ![Fiche du record et écho disponibles](images/record.png) | ![Le fantôme rejoint le moulin pendant que Chochodile attend](images/echo.png) |

![Chochodile de face pendant le décompte de Brasier](images/brasier-regard.png)

## Reproduire les essais

Après `godot --headless --import`, exécuter `bash scripts/test.sh` depuis la racine sur une machine disposant d’un écran ou avec [Xvfb](Compilation.md). Le lanceur interrompt la suite en cas de code de retour anormal, d’erreur moteur, de fuite signalée à la sortie ou de résultat attendu manquant. Les journaux détaillés sont dans `build/logs/`.

```bash
bash scripts/test.sh logic
bash scripts/test.sh display
bash scripts/test.sh coins
bash scripts/test.sh devices
bash scripts/test_upgrade.sh 1.0.1
bash scripts/test_upgrade.sh 2.0.0
bash scripts/test_upgrade.sh 2.1.0
godot --headless -s tests/sprites.gd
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

[Le contrôle des paquets](../scripts/check_exports.py) a retrouvé 439 ressources de jeu sur chaque plateforme, dont les 104 fichiers JSON, 68 scripts compilés, 49 sons, 22 bibliothèques 3D et 6 shaders. Il vérifie séparément le réglage de l’écran de démarrage d’iOS. Une copie isolée a reproduit le même exécutable Linux, les deux fichiers Windows, les 47 fichiers du projet Xcode et le contenu des 559 entrées de l’APK avant signature. La signature et les dates figurant dans les archives peuvent différer.

Pour la version 2.1.0, les [quatre exports issus de la compilation en ligne](https://github.com/FrancoisBasset/SuperChochodileBros/actions/runs/53119992181) ont la même empreinte de contenu que les paquets locaux. Dans les fichiers PCK Windows et iOS, les seuls écarts d’ordre concernent deux licences. Les données de ces licences sont identiques.

Sur des copies en mémoire, le contrôle a détecté la suppression d’un script, la modification de la carte, l’ajout d’une ressource étrangère et le changement des réglages iOS.

## Plateformes

| Cible | Contrôles |
| --- | --- |
| Android | Signature v2 et v3, alignement, SDK minimal 24 et cible 36, trois architectures, autorisation VIBRATE seule, ressources et campagne embarquées. Mise à jour par ADB sur émulateur Android 12 x86_64 avec ANGLE, ouverture en mode avion, déplacement, saut, tir, pause et reprise en paysage. |
| Linux | Exécution du binaire x86_64 extrait de l’archive, vérification du contenu embarqué, démarrage avec rendu OpenGL et commandes tactiles simulées en 1 024 × 768, 1 640 × 720 et 1 280 × 720 |
| Windows | La tâche Windows exécute le jeu x64 et son paquet avec `--headless -- --verify-installation`. Ce test vérifie le contenu embarqué sans fenêtre graphique. |
| iOS | La tâche macOS compile la configuration Release pour appareil arm64 et simulateur Intel, puis installe et lance l’application sur iPhone simulé. Le test envoie trois contacts, vérifie le mouvement, le saut et la flamme, puis le relâchement des contacts et la zone sûre. |

### Sur Android en mode avion

On voit la transition dans le 1-3, sans option de diagnostic. Les deux captures sont prises sur l’émulateur en 960 × 480. Le chronomètre mesure le temps de simulation et s’arrête en pause.

| Encore de profil à 0:09 | Regarde le joueur à 0:10 |
| --- | --- |
| ![Éclaireur tourné vers le verger](images/android-profil.png) | ![Chochodile avec son écharpe et son portrait de face](images/android.png) |

Les contacts sur Droite, Saut et Feu ont interrompu le regard. Le héros s’est déplacé et une flamme est apparue pendant le saut. La pause s’est ouverte à 11,46 secondes et le chronomètre a repris au retour dans le niveau. Après dix nouvelles secondes sans commande, Chochodile a repris la pose de face à son nouvel emplacement.

![Réaction à trois contacts simultanés sur l’émulateur](images/android-saut.png)

### Sur le simulateur iPhone

| Regard à 0:10 | Reprise en mouvement |
| --- | --- |
| ![Le héros et le portrait de face sur le simulateur iPhone](images/iphone-regard.png) | ![Saut et tir après trois appuis simultanés](images/iphone.png) |

Les captures viennent du [test de la 2.1.0 sur iPhone 17 Pro simulé](https://github.com/FrancoisBasset/SuperChochodileBros/actions/runs/53119992181/job/164500237972) en 2 622 × 1 206. Sur un espace logique de 1 565 × 720, la zone utilisable pour les commandes mesure environ 1 317 × 658. Le test vérifie l’indice de la pose avant et après le seuil de dix secondes. Il contrôle ensuite le saut, le déplacement, la flamme, le relâchement des contacts et la position des commandes.

Le contrôle Apple passe `SCB_VERIFY_TOUCH=1` à l’application et enregistre quatre captures (titre, profil, regard, saut avec tir) et `scb-touch-result.txt` dans son espace local. Le diagnostic utilise un profil en mémoire. Sur un ordinateur Linux avec écran, la même vérification est accessible par `SCB_VERIFY_TOUCH=1 godot --audio-driver Dummy --resolution 1565x720`.

Les [exécutions GitHub Actions](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml) conservent leurs journaux et les images du simulateur pendant sept jours. Les [paquets de publication](https://github.com/FrancoisBasset/SuperChochodileBros/releases/tag/v2.1.0) sont conservés séparément.

## Coût du rendu

[Le banc de mesure](../tests/performance.gd) avance la simulation d’un pas par image, ignore huit images d’amorçage et affiche la médiane puis le 95e centile. Le champ `eco` compare le palier Fluide à Qualité sans imposer de limite de cadence pendant la mesure. Pour tester le premier niveau et la dernière arène, lancer la commande suivante.

```bash
godot --audio-driver Dummy --resolution 1280x720 -s tests/performance.gd -- 0 99 short
```

Mesures de la 2.1.0 sous Linux en 1 280 × 720 avec le rendu logiciel llvmpipe. Chaque série couvre 30 images après l’amorçage. Le tableau donne la médiane des compteurs du moteur.

| Scène | Préréglage | Primitives | Appels de dessin |
| --- | --- | ---: | ---: |
| 1-1, départ | Qualité | 136 189 | 317 |
| 1-1, départ | Fluide | 96 952 | 253 |
| 10-10, phase finale du gardien | Qualité | 123 000 | 668 |
| 10-10, phase finale du gardien | Fluide | 117 494 | 555 |

Au départ en Qualité, les 156 237 primitives de la 2.0.0 sont passées à 136 189 dans cette version, une baisse d’environ 13 %. Les temps de calcul obtenus sur cette machine ne prédisent pas la cadence sur une puce graphique mobile.

## Limites et vérifications sur matériel

Les tests mobiles utilisent un émulateur et un simulateur. La compilation pour appareil Apple est réalisée sans certificat. La fluidité à 60 images/s, les vibrations et l’autonomie n’ont pas été mesurées sur téléphone physique. L’émulateur Android utilise `swangle` et OpenGL ES 3 sans accélération matérielle. Le service système de l’émulateur a redémarré pendant le premier transfert. Après copie et vérification de l’APK sur l’appareil virtuel, la commande de mise à jour a réussi. Le temps simulé y avance plus lentement que sur une machine capable de tenir 60 images par seconde. Après l’arrêt volontaire de l’application et la commande de fermeture, le processus hôte de l’émulateur a quitté avec une erreur de segmentation. Aucun arrêt du jeu n’a été observé pendant la partie. Les performances et la prise en charge des pilotes mobiles restent à mesurer.

Avant une soumission en boutique, prévoir des essais sur un téléphone Android d’entrée de gamme et un modèle récent, un iPhone à encoche et un iPad. Sur chaque appareil, contrôler les points suivants.

- Installer la version signée, démarrer sans réseau et parcourir une section avec saut, tir, action et direction simultanés. Vérifier les deux orientations paysage et le mode gaucher.
- Tester le verrouillage de l’écran, la perte de focus, la reprise, une interruption audio, le redémarrage depuis un drapeau et une mise à jour conservant le profil.
- Mesurer la régularité des images, les pointes de mémoire et l’autonomie avec Auto, Qualité, Fluide et Éco 30, notamment dans les combats 9-10 et 10-10.
- Tester la vibration avec le réglage activé puis désactivé, et une manette physique avec déconnexion en cours de jeu. Contrôler les volumes de la musique et des effets séparément.
- Pour toute anomalie, indiquer l’appareil, la version du système, le niveau, le dernier drapeau et la suite des gestes dans une [issue](https://github.com/FrancoisBasset/SuperChochodileBros/issues).
