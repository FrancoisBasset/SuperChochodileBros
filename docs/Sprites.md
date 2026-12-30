# Intégrer une nouvelle planche de Chochodile

[Retour au jeu](../README.md) · [Planche actuelle](../assets/hero/chochodile.png) · [Animations](../assets/hero/animations.json) · [Lecteur d’animations](../game/visual/animator.gd)

La version 1.0.0 utilise 24 poses adaptées de la planche de référence fournie pour le projet. Le dessin du personnage, les accessoires et la physique sont séparés. Une pose peut donc changer de taille sans modifier les sauts ou la taille des passages.

## Remplacer le dessin

1. Préparer un PNG RGBA à fond transparent, sans légendes, grille ni ombre portée. Le personnage regarde vers la droite. Le jeu le retourne pour le déplacement vers la gauche. Les flammes, l’orbe, la liane, l’ombre au sol et les costumes sont dessinés par le moteur.
2. Déposer le PNG dans `assets/hero/`. Conserver le nom `chochodile.png` avec des rectangles identiques pour un remplacement direct. Si les cadres changent, conserver une marge transparente autour de chaque silhouette et définir `regions` dans `animations.json`.
3. Définir les séquences de `clips` et les correctifs de cadrage si nécessaire. Au moins une pose `idle` doit exister. Une séquence manquante ou vide utilise le repos dans le jeu, les portraits, le chargement et l’atelier.
4. Réimporter avec Godot. Sélectionner la texture dans l’éditeur, garder la transparence et activer les mipmaps pour les petites tailles. Utiliser le filtrage linéaire.
5. Contrôler au moins un mouvement dans chaque sens, les pieds à l’atterrissage, le passage bas et l’alignement de tous les accessoires dans **Collection**.

La planche actuelle mesure 1 536 × 1 024 et occupe six colonnes sur quatre lignes. Les 24 rectangles précis sont dans l’entrée `chochodile` de [regions.json](../assets/art/regions.json). Le bloc `regions` directement dans le manifeste du héros a priorité. Chaque rectangle utilise `[x, y, largeur, hauteur]`, en pixels, depuis le coin supérieur gauche du PNG. La première pose porte le numéro 0. Le script `scripts/inspect_atlas.gd` reconstruit l’ensemble des atlas à partir de grilles spécifiques aux dessins d’origine. Un remplacement du héros seul se fait dans le manifeste.

## Exemple minimal utilisable

Ce manifeste réduit emploie trois cadres du PNG fourni. Laisser le fichier complet en place pour conserver les quinze animations. Pour une nouvelle planche, adapter le chemin, les rectangles et les numéros des poses.

```json
{
  "texture": "res://assets/hero/chochodile.png",
  "atlas": "chochodile",
  "height": 82,
  "source_height": 216,
  "regions": [[47,27,177,216], [301,26,176,216], [42,524,180,219]],
  "clips": {
    "idle": {"fps": 3, "frames": [0,0,0,0,0,1,0]},
    "jump": {"fps": 8, "frames": [2], "loop": false}
  },
  "adjust": {"2": {"dx": 0, "dy": -1, "scale_y": 1.0}},
  "anchors": [[0.09,0.22], [0.06,0.21], [0.0,0.21]]
}
```

`height / source_height` donne le facteur d’affichage commun à toutes les poses. Utiliser comme `source_height` la hauteur en pixels de la pose debout. Une posture couchée un peu plus basse conserve ainsi ses proportions. Le dessin prend appui en bas au milieu du cadre. Dans `adjust`, les clés sont les indices de pose écrits en texte. `dx` déplace le dessin vers l’avant et `dy` l’abaisse, en unités du jeu. `scale_y` ajuste la hauteur, en gardant les pieds en place.

Dans `anchors`, indiquer la jonction entre la crête et le front pour chaque pose. Un point à `(u, v)` pixels depuis le coin supérieur gauche d’un cadre de taille `(w, h)` donne `[u / w - 0.5, v / h]`. Par exemple, `[0, 0.25]` place le point au centre horizontal, au quart supérieur. Le repère suit le retournement et les rotations. La valeur de repli est `[0.09, 0.22]`.

## États disponibles

| Clé | Utilisation | Cadence actuelle |
| --- | --- | --- |
| `idle` | Repos et clignement | 4 |
| `walk` | Marche | 9 |
| `run` | Course et chargement | 15 |
| `jump` | Montée | 8, arrêt sur la dernière pose |
| `fall` | Descente | 6 |
| `fire` | Lancer de flamme | 14 |
| `hurt` | Impact ou chute dans le vide | 7 |
| `win` | Victoire | 6 |
| `sleep` | Sommeil après 10,5 secondes au repos | 2 |
| `carry` | Transport d’orbe | 4 |
| `swim` | Nage | 7 |
| `climb` | Escalade | 6 |
| `slide` | Glissade | 10, arrêt sur la dernière pose |
| `dive` | Plongeon | 10 |
| `roll` | Rotation du double saut | 8 |

`fps` désigne le nombre d’images de la séquence par seconde. Répéter un indice prolonge sa durée. Les clips bouclent par défaut. La cadence avance avec le temps de simulation et reste identique en mode économie. Le moteur ajoute l’inclinaison, le rebond de course et le tour du double saut. Les images du titre et de l’icône restent des illustrations indépendantes dans `assets/art/title.png` et `assets/hero/icon.png`.

## Vérifier l’intégration

```bash
godot --headless --import
godot --headless -- --verify-installation
godot --audio-driver Dummy --resolution 1280x720 -s tests/visual.gd -- --out build/poses --touch 0:3:8 9:boss:1
```

Le contrôle vérifie que les rectangles sont dans l’image, que les indices sont valides et les cadences positives. Les deux captures permettent ensuite un contrôle visuel dans `build/poses/`. Le lecteur de la planche est commun à toutes les plateformes. Après un changement, [réexporter l’application](Compilation.md).
