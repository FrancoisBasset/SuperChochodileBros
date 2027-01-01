# Les sprites de Chochodile

[Retour au jeu](../README.md) · [Planche de jeu](../assets/hero/chochodile.png) · [Animations](../assets/hero/animations.json) · [Lecteur](../game/visual/animator.gd)

Pour voir le regard, commence le niveau 1-1 et relâche les commandes. À **0:10**, Chochodile se tourne vers toi. Le portrait à côté des cœurs suit le mouvement. Chochodile reste de face jusqu’à la prochaine action. Pour essayer les poses sans lancer de niveau, ouvre **Collection → Costumes**, fais glisser le personnage ou touche la flèche ronde. Après dix secondes au repos, Chochodile te regarde, même si tu avais choisi la course ou le sommeil. La pose choisie reste mémorisée dans le vestiaire. Si le système interrompt un geste, tu peux reprendre au même angle ou toucher un bouton dès ton retour.

| Dernier pas avant le regard | Dix secondes sans action |
| --- | --- |
| ![Chochodile de profil dans la prairie](images/profil.png) | ![Chochodile regarde le joueur au même endroit](images/regard.png) |

Tu peux aussi attendre dans un lotus du niveau 2-3. La flèche de visée tourne toujours pendant le regard. Un appui sur **Saut** te propulse dans la direction indiquée. Dans les 24 exercices du guide, le regard avant la première commande ne consomme aucun temps d’essai.

## Planche livrée

La [planche transparente](../scripts/sprites/source/poses.png) est une adaptation de l’image fournie pour le projet. Un détourage assisté avec OpenAI Images a retiré le fond gris. De petits détails peuvent différer de l’image envoyée. Le jeu n’embarque que les éléments découpés. Le répertoire de travail est exclu des imports par `.gdignore`.

Le [script de découpe](../scripts/sprites/pack.gd) place les **21 poses** dans l’ordre de lecture, puis la flamme dans une case supplémentaire. Il retire le support de la liane, la barre et la flamme de la silhouette pour les animer séparément. Chaque cellule de 224 × 256 pixels possède une marge transparente. La texture finale mesure 1 344 × 1 024 pixels, répartis en six colonnes et quatre lignes. Les deux dernières cellules sont vides.

![Les 21 poses et le projectile sur fond transparent](../assets/hero/chochodile.png)

| Indices | Séquences | Usage |
| --- | --- | --- |
| 0, 1 | `idle`, `idle_left` | Profils droit et gauche au repos |
| 2, 0, 3, 0 | `walk` | Marche à 10 images/s |
| 4 puis 3, 0, 2, 0 | `run` | Bond de départ, puis foulée à 15 images/s |
| 5, 12 | `slide`, `dive` | Glissade puis position basse. Le plongeon incline la pose 12. |
| 6 | `carry`, `charge` | Transport et préparation du tir |
| 7, 8, 9 | `jump`, `glide`, `fall` | Montée, vol et chute |
| 10 | `roll`, `sleep` | Rotation ou sommeil dans la vitrine |
| 11 | `land` | Réception à l’arrêt |
| 13 | `swim`, `dash` | Nage et ruée |
| 14, 15 | `climb`, `swing` | Escalade et balancement |
| 16, 21 | `fire`, `flame` | Souffle et projectile indépendant |
| 17, 5, 18 | `hurt`, `defeat` | Dégâts et défaite |
| 19 | `win` | Victoire |
| 20 | `look` | Regard de face |

## Remplacer la planche

1. Prépare une image PNG RGBA. Conserve les zones transparentes autour des poses et le filtrage linéaire avec mipmaps. Le moteur dessine l’ombre au sol.
2. Pour un remplacement aux mêmes dimensions et avec les mêmes cadrages, copie l’image finale dans `assets/hero/chochodile.png`. Si tu pars d’une feuille non découpée, adapte la taille source, les rectangles `CUTS`, les découpes spéciales et les repères `PINS` dans le script de découpe.
3. Renseigne [animations.json](../assets/hero/animations.json). Les rectangles `regions` utilisent `[x, y, largeur, hauteur]` en pixels depuis le coin supérieur gauche. Le premier cadre porte le numéro 0. Le script de découpe recalcule automatiquement les rectangles et les points d’ancrage pour sa feuille source.
4. Adapte les séquences de `clips`. Une séquence manquante ou vide utilise `idle`. Pour garder le regard, fournis une pose de face dans `look`. Le moteur choisit une séquence suffixée par `_left` quand elle existe et que Chochodile est tourné à gauche.
5. Contrôle les pieds, les deux directions, les accessoires et le tir. Régénère les portraits, l’icône et l’écran de chargement. Vérifie le résultat sur le titre, en niveau et dans la collection.

### Exemple réduit

Voici un manifeste à trois poses pour tester une autre illustration. Les rectangles reprennent ceux de la planche actuelle. Garde le manifeste complet pour jouer avec toutes les animations.

```json
{
  "texture": "res://assets/hero/chochodile.png",
  "atlas": "chochodile",
  "height": 82,
  "source_height": 229,
  "clips": {
    "idle": {"frames": [0]},
    "idle_left": {"frames": [1]},
    "look": {"frames": [2]}
  },
  "adjust": {
    "1": {"facing": -1},
    "2": {"facing": 0}
  },
  "regions": [[25,11,174,233], [252,14,167,227], [467,781,185,229]],
  "anchors": [[0.155,0.258], [-0.141,0.26], [0.003,0.231]]
}
```

| Clé | Signification |
| --- | --- |
| `height`, `source_height` | Hauteur de référence à l’écran et dans le dessin. Toutes les poses gardent la même échelle, même accroupies. |
| `frames`, `fps`, `loop` | Suite d’indices, cadence et répétition. Avec `loop: false`, la dernière image reste affichée. |
| `intro` | Suite facultative jouée une fois au début du clip. Répéter un indice prolonge sa durée. |
| `adjust` | Correction par indice. `dx` et `dy` déplacent la pose. `scale` et `scale_y` règlent la taille. |
| `facing` | 1 pour un dessin orienté à droite, −1 pour la gauche, 0 pour une pose de face qui ne se retourne jamais. |
| `anchors` | Position du départ de la houppe par rapport au milieu du bord supérieur du cadre, en fractions de sa largeur et de sa hauteur. |

Le [lecteur](../game/visual/animator.gd) applique à la pose la lumière du décor, l’inclinaison des pentes et un léger mouvement de respiration. Le profil de face et les corrections graphiques ne changent ni la visée, ni les collisions. Le réglage **Contour du héros** renforce la lisibilité sur fond sombre.

## Reconstruire et contrôler

Avec Godot 4.7.2 Standard, depuis la racine du projet, exécute les commandes utiles parmi les suivantes.

```bash
# Seulement pour reconstruire l’atlas à partir de la feuille de travail.
godot --headless -s scripts/sprites/pack.gd
godot --headless --import

# Seulement si les formes des trois équipements temporaires ont changé.
godot --audio-driver Dummy -s scripts/sprites/headwear.gd
godot --headless --import

# Après une modification de la planche ou des costumes.
godot --audio-driver Dummy -s scripts/sprites/portraits.gd -- build/poses
godot --headless --import
godot --headless -- --verify-installation
godot --headless -s tests/sprites.gd
godot --audio-driver Dummy --resolution 1280x720 -s tests/interface.gd -- build/galerie
```

Les commandes avec `--audio-driver Dummy` nécessitent un affichage réel ou virtuel. Sous Linux, on peut les précéder de `xvfb-run -a`. Le [générateur de portraits](../scripts/sprites/portraits.gd) écrit les 14 médaillons dans `assets/art/portraits.png`, l’icône dans `assets/hero/icon.png`, l’image de démarrage dans `assets/art/title.png` et, si un dossier est indiqué, la grille de contrôle `looks.png`.

Le [test des sprites](../tests/sprites.gd) vérifie la feuille distribuée avec cette version, la séparation des cadres, le regard au pas 600 et le premier saut après l’attente dans les 100 niveaux. En cas de changement volontaire du nombre ou de l’ordre des poses, mets aussi à jour les indices attendus dans les tests des sprites et de l’interface.
