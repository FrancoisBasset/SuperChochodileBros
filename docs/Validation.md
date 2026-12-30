# Validation de Super Chochodile Bros 1.0.0

[Retour au jeu](../README.md) · [Exécutions GitHub Actions](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml) · [Compiler en local](Compilation.md)

Les parcours ci-dessous sont automatisés et reproductibles dans le moteur. Ils mesurent l’accessibilité des niveaux, la progression et les collectes. Le ressenti au pouce, la consommation et la fluidité sur une gamme de téléphones se mesurent sur appareil.

## Résultats de la campagne

| Vérification | Résultat observé |
| --- | --- |
| [Tests logiques](../tests/check_core.gd) | 1 088 contrôles réussis, dont déplacements, collisions, mécanismes, commandes, journal et documents d’atelier |
| [Installation](../game/services/install_check.gd) | 787 contrôles réussis sur les ressources, les atlas, les 46 fichiers audio, les notices et les 100 démarrages de niveaux |
| [Parcours](../tests/campaign.gd) | 100 victoires sur 100 niveaux, dix gardiens battus, 300 étoiles, 100 reliques, 580 fragments et 52 vies cachées |
| Reprises du parcours | 325 drapeaux sur 325. Chaque reprise se termine par une victoire avec les trois étoiles et la relique. |
| [Détours](../tests/coins.gd) | 8 824 pièces sur 8 824 accessibles entre les chemins principaux et 1 843 détours |
| [Parcours continu au toucher](../tests/traversal.gd) | Du titre à l’épilogue, 100 victoires, 41 064 événements tactiles, jusqu’à quatre contacts simultanés et 325 sauvegardes relues sur disque |
| [Interface](../tests/interface.gd) | 327 contrôles par format en 1 280 × 720, 1 640 × 720 et 1 024 × 768 |
| [Rendu](../tests/visual.gd) | Contrôles dans les 100 niveaux et alternance rapide des familles de textures, y compris les phases des gardiens |
| [Atelier](../editor/workshop.gd) | Création, sélection, déplacement, annulation et copie. Intégration testée séparément sur les emplacements 0, 55 et 99 dans une copie du dépôt. |

![Carnet de voyage enregistré après le parcours continu au toucher](images/carnet.png)

Le parcours continu a ramassé 6 483 pièces sur son seul itinéraire. Le carnet additionne les meilleurs résultats par niveau. Le test des détours vérifie indépendamment chaque pièce en reprenant le trajet depuis le départ. Ce sont deux mesures différentes. Le temps de jeu affiché correspond à 397 068 pas de physique, soit 1 h 50 min 17,8 s de simulation. Le pilote choisit ses gestes avec précision. Ce temps ne prédit pas celui d’une première partie humaine.

## Reproduire les essais

Après `godot --headless --import`, exécuter `bash scripts/test.sh` depuis la racine sur une machine disposant d’un écran ou avec [Xvfb](Compilation.md). Le lanceur interrompt la suite en cas de code de retour anormal, d’erreur moteur, de fuite signalée à la sortie ou de résultat attendu manquant. Les journaux détaillés sont dans `build/logs/`.

```bash
bash scripts/test.sh logic
bash scripts/test.sh display
bash scripts/test.sh coins
godot --headless -s tests/campaign.gd -- format
godot --headless -s tests/campaign.gd -- 0 9 99 resume trace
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

- Le [pilote](../tests/pilot.gd) lit les [repères du parcours](../tests/routes.json) et émet des commandes. Il ne modifie ni les positions ni les points de vie ou les déblocages. Le test principal impose une victoire, les trois étoiles, la relique, chaque fragment, chaque vie cachée et tous les bonus de son niveau. Les reprises passent par la sérialisation JSON.
- Le test continu crée un profil privé de test, ouvre les menus par leurs zones tactiles et suit la progression normale **Suivant → Monde suivant → En route !**. Une simulation de référence fournit les appuis. La partie qui compte reçoit uniquement des événements de contact à l’entrée de l’application. Chaque pas compare le mouvement et l’état. Le test lit les sauvegardes depuis le disque, ouvre les crédits, consulte les statistiques puis équipe la couronne et vérifie le profil. Le test alterne les dispositions droitier et gaucher. Il accélère les calculs entre deux dessins.
- Chaque [détour](../tests/branches.json) commence au premier pas du niveau et rejoue les commandes de référence jusqu’à la bifurcation, puis une liste de triplets `[durée, axe, boutons]`. La pièce ne compte que si le trajet de test finit au sol, dans l’eau en vie ou par une victoire. La somme couvre les pièces accessibles sur plusieurs essais.
- Le test d’interface utilise aussi des situations préparées, notamment un dernier cœur perdu et une collection complète, pour contrôler des menus précis. La progression du test continu reste indépendante de ces situations.
- Le contrôle de rendu échantillonne les traversées et les phases de combat. Des textures chargées à la demande passent d’un monde à l’autre. Le nombre d’images de cette passe ne représente pas une mesure d’images par seconde.

## Plateformes

| Cible | Contrôles effectués |
| --- | --- |
| Android | Signature v2 et v3, alignement, SDK minimal 24 et cible 36, trois architectures, autorisation VIBRATE seule, comparaison des 100 niveaux du paquet aux sources. Installation et mise à jour par ADB sur émulateur Android 12 x86_64 avec ANGLE, ouverture en mode avion, commandes et rendu paysage. |
| Linux | Exécution du binaire x86_64 extrait de l’archive. Diagnostic du contenu, démarrage avec rendu OpenGL et commandes tactiles simulées. Essais clavier et souris en fenêtre. |
| Windows | Exécution du jeu x64 et de son paquet sur un agent Windows avec `--headless -- --verify-installation`. Ce test contrôle le contenu embarqué sans fenêtre graphique. |
| iOS | Compilation Xcode en configuration Release pour appareil arm64 et simulateur Intel, puis installation et lancement sur iPhone 17 Pro simulé. Le test envoie trois contacts à l’application, vérifie le mouvement, le saut et la flamme, puis le relâchement des contacts et la zone sûre. |

![Capture en mode avion sur émulateur Android](images/android.png)

![Capture du jeu en paysage sur le simulateur iPhone avec déplacement, saut et tir](images/iphone.png)

Le contrôle Apple passe `SCB_VERIFY_TOUCH=1` à l’application et enregistre deux captures et `scb-touch-result.txt` dans son espace local. Le diagnostic utilise un profil en mémoire. Sur un ordinateur Linux avec écran, la même vérification est accessible par `SCB_VERIFY_TOUCH=1 godot --audio-driver Dummy --resolution 1565x720`.

Les captures proviennent du jeu pendant les essais de la version 1.0.0. Les contrôles de compilation sont consultables dans [Actions](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml). Les artefacts de CI expirent. Les [paquets de publication](https://github.com/FrancoisBasset/SuperChochodileBros/releases/tag/v1.0.0) sont conservés séparément.

## Limites et vérifications sur matériel

Les tests mobiles utilisent un émulateur et un simulateur. La compilation pour appareil Apple est réalisée sans certificat. La fluidité à 60 images/s, les vibrations et l’autonomie n’ont pas été mesurées sur téléphone physique. Le pilote logiciel Android ancien testé avec `swiftshader_indirect` ne compile pas le programme graphique du moteur. L’émulateur avec `swangle` et OpenGL ES 3 fonctionne. La prise en charge effective des différents pilotes mobiles reste à mesurer.

Avant une soumission en boutique, prévoir des essais sur un téléphone Android d’entrée de gamme et un modèle récent, un iPhone à encoche et un iPad. Sur chaque appareil, contrôler les points suivants.

- Installer la version signée, démarrer sans réseau et parcourir une section avec saut, tir, action et direction simultanés. Vérifier les deux orientations paysage et le mode gaucher.
- Tester le verrouillage de l’écran, la perte de focus, la reprise, une interruption audio, le redémarrage depuis un drapeau et une mise à jour conservant le profil.
- Mesurer la régularité des images, les pointes de mémoire et l’autonomie en mode normal puis en économie, notamment dans les combats 9-10 et 10-10.
- Tester la vibration avec le réglage activé puis désactivé, et une manette physique avec déconnexion en cours de jeu. Contrôler les volumes de la musique et des effets séparément.
- Pour toute anomalie, indiquer l’appareil, la version du système, le niveau, le dernier drapeau et la suite des gestes dans une [issue](https://github.com/FrancoisBasset/SuperChochodileBros/issues).
