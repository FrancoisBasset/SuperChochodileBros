# Compiler et distribuer le jeu

[Retour au jeu](../README.md) · [Guide iOS](iOS.md) · [Validation](Validation.md) · [Intégration continue](../.github/workflows/native.yml)

## Outils

Les commandes ci-dessous s’exécutent depuis la racine du dépôt. La machine de compilation de référence utilise Linux x86_64, Bash, Python 3.11 ou ultérieur et Godot 4.7.2 Standard. Les scripts de distribution utilisent la bibliothèque standard. Les [outils de modélisation](Architecture.md#reconstruire-les-modèles) permettent de modifier les formes dans le dépôt. Seule la reconstruction du lettrage nécessite des paquets Python supplémentaires. Le jeu fonctionne ensuite sans ces outils.

| Besoin | Installation |
| --- | --- |
| Développer et tester | [Godot 4.7.2 Standard](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable). Placer `godot` dans le chemin de recherche ou définir `GODOT` pour les scripts. |
| Exporter | Dans Godot, ouvrir **Éditeur → Gérer les modèles d’exportation** et installer les modèles 4.7.2. Les fichiers officiels pour Linux sont aussi référencés avec leur SHA-512 dans [install_ci.sh](../scripts/install_ci.sh). |
| Produire un APK | JDK 21, Android SDK Command-line Tools, Platform Tools, plateforme Android 36 et Build Tools 36.0.0 |
| Produire une application Apple | Le projet Xcode s’exporte sous Linux. Il faut macOS, Xcode et le SDK iOS pour le compiler. |
| Tester le rendu sur Linux sans moniteur | Xvfb, xauth et un pilote OpenGL tel que Mesa |

## Lancer depuis les sources

```bash
git clone https://github.com/FrancoisBasset/SuperChochodileBros.git
cd SuperChochodileBros
godot --version
godot --headless --import
godot --path .
```

Le premier import crée les caches dans `.godot/`. Après une modification de texture, de police ou d’un script global, relancer l’import ou laisser l’éditeur le terminer. Les fichiers `.import` et `.gd.uid` font partie des sources.

```bash
bash scripts/test.sh logic
bash scripts/test.sh display
bash scripts/test.sh coins
bash scripts/test.sh devices
bash scripts/test_upgrade.sh 1.0.1
bash scripts/test_upgrade.sh 2.0.0
bash scripts/test_upgrade.sh 2.1.0
```

Le mode `devices` utilise une fenêtre pour rejouer la campagne avec un clavier, une croix directionnelle et un stick simulés. Le script de migration utilise `git archive` avec la version indiquée. Il choisit la 2.1.0 par défaut. Si le clone est superficiel, exécuter au préalable `git fetch origin tag v1.0.1 tag v2.0.0 tag v2.1.0`.

La CI exécute les groupes `logic`, `display` et `coins` en parallèle après un seul import. Le mode par défaut les exécute dans l’ordre. Sur un serveur Linux sans écran, lancer la suite avec Xvfb.

```bash
LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s '-screen 0 1920x1080x24' bash scripts/test.sh ci
bash scripts/test_upgrade.sh 1.0.1
bash scripts/test_upgrade.sh 2.0.0
bash scripts/test_upgrade.sh 2.1.0
```

## Exports de bureau

```bash
bash scripts/export.sh Linux Windows
build/linux/SuperChochodileBros.x86_64 --headless -- --verify-installation
build/linux/SuperChochodileBros.x86_64
```

Sous Windows, exécuter `SuperChochodileBros.exe` avec `SuperChochodileBros.pck` dans le même répertoire. Sous Linux, les données sont incluses dans le binaire. Les fichiers sont dans `build/linux/` et `build/windows/`. Les journaux sont dans `build/logs/`. Un export sans argument lance les quatre cibles.

## Préparer le SDK Android

Les exemples prennent les chemins habituels d’une installation Linux. Adapter `JAVA_HOME` et `ANDROID_HOME` aux répertoires locaux, puis installer les composants et accepter les licences du SDK dans le terminal.

```bash
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/build-tools/36.0.0:$PATH"
sdkmanager "platform-tools" "build-tools;36.0.0" "platforms;android-36"
sdkmanager --licenses
godot --headless --import
bash scripts/export.sh Android
```

Le script utilise une configuration Godot séparée dans `build/godot-config/` sur Linux si les chemins Android et Java sont fournis. Sur un autre système, renseigner également les chemins du JDK et du SDK dans les réglages Android de l’éditeur. Le modèle standard produit `build/android/SuperChochodileBros-unsigned.apk`. L’export utilise les bibliothèques natives arm64-v8a, armeabi-v7a et x86_64.

## Signature Android

L’application publiée porte l’identifiant `io.github.francoisbasset.superchochodilebros`. **Toute mise à jour Android doit conserver cet identifiant et sa clé de signature.** La clé privée et son mot de passe restent en dehors du dépôt, des journaux, des archives et des artefacts GitHub Actions. Conserver une sauvegarde privée indépendante de chacun des deux fichiers.

Empreinte SHA-256 du certificat public des versions 1.0.0, 1.0.1, 2.0.0, 2.1.0 et 2.1.1, à distinguer de l’empreinte du fichier APK.

```text
064a8987c95388409298358128410f8d21ea42deae49f8689c65c0093d358131
```

Pour le détenteur de cette clé, placer les deux fichiers privés dans un dossier réservé au compte de compilation. Le fichier du mot de passe contient la valeur sur une seule ligne. `apksigner` lit ce fichier directement.

```bash
export SCB_KEYSTORE="$HOME/.signatures/chochodile/distribution.p12"
export SCB_PASSWORD_FILE="$HOME/.signatures/chochodile/password.txt"
export SCB_KEY_ALIAS=chochodile
export SCB_CERT_SHA256=064a8987c95388409298358128410f8d21ea42deae49f8689c65c0093d358131
bash scripts/sign_android.sh
```

Le résultat installable est `build/android/SuperChochodileBros.apk`. Le script contrôle l’alignement sur 16 Kio avant et après signature, le certificat, les bibliothèques, les permissions et le contenu du paquet. Le script d’assemblage vérifie aussi la valeur de `SCB_CERT_SHA256` quand elle est définie.

Pour créer un APK de test local sur une machine dépourvue de la clé de distribution, lancer `bash scripts/check_ci_signature.sh` après l’export Android. Ce script génère un certificat de courte durée puis le supprime. Il écrit un APK de test au même chemin de sortie. Réserver cet essai à un émulateur ou à un appareil de test sans la version publique installée. Les certificats différents ne peuvent pas se remplacer par une mise à jour habituelle.

Pour une distribution indépendante, choisir un identifiant distinct, mettre à jour le contrôle de l’identifiant dans [check_android.py](../scripts/check_android.py) et générer sa propre clé **une seule fois**. Cet exemple refuse de réécrire des fichiers de signature existants.

```bash
(
  set -eu
  umask 077
  dir="$HOME/.signatures/chochodile-independant"
  mkdir -p "$dir"
  test ! -e "$dir/distribution.p12"
  test ! -e "$dir/password.txt"
  openssl rand -hex 32 > "$dir/password.txt"
  keytool -genkeypair -storetype PKCS12 -alias chochodile -keyalg RSA \
    -keysize 3072 -validity 12000 -keystore "$dir/distribution.p12" \
    -storepass:file "$dir/password.txt" -dname "CN=Distribution Android"
)
```

Pour cette distribution, choisir les chemins et l’empreinte du nouveau certificat avant de signer et d’assembler. Vérifier les droits de diffusion des ressources du personnage.

## Vérifier l’APK sur appareil

Connecter un appareil autorisé pour le débogage USB ou un émulateur avec OpenGL ES 3. Si plusieurs cibles sont présentes, indiquer son numéro dans `ANDROID_SERIAL`.

```bash
adb devices
apk=build/android/SuperChochodileBros.apk
apksigner verify --verbose --print-certs "$apk"
zipalign -c -P 16 4 "$apk"
aapt dump permissions "$apk"
adb install -r "$apk"
adb shell am start -n io.github.francoisbasset.superchochodilebros/com.godot.game.GodotAppLauncher
```

Contrôler le lancement en mode avion, l’orientation dans les deux sens, le changement de focus et la reprise depuis un drapeau. Si un émulateur logiciel signale une limite de variables du programme graphique avec un ancien pilote SwiftShader, choisir une image et un pilote récents prenant en charge OpenGL ES 3. Le test Android 12 utilise le moteur ANGLE avec `-gpu swangle`.

## Assembler une version

Pour distribuer les quatre paquets à partir d’une même révision, importer le projet, exécuter les tests puis utiliser les commandes ci-dessous avec la configuration Android de distribution.

```bash
bash scripts/export.sh
bash scripts/sign_android.sh
python3 scripts/package.py
(cd dist && sha256sum --check SHA256SUMS.txt)
```

[package.py](../scripts/package.py) refuse les certificats de test de la CI et le certificat Android Debug. Il vérifie les archives, le droit d’exécution Linux et le contenu de l’APK. Le répertoire `dist/` reçoit les quatre paquets et `SHA256SUMS.txt`. Le manifeste ne couvre que les paquets natifs. Le guide de poche et la vidéo de démonstration sont joints séparément. Un téléchargement individuel peut être vérifié sous Linux en utilisant `sha256sum --check --ignore-missing SHA256SUMS.txt` dans le dossier contenant l’archive et le manifeste.

L’export [iOS](iOS.md) contient le projet Xcode, le paquet Godot, la déclaration de confidentialité et les bibliothèques pour appareil et simulateur. Le paramètre de signature Apple est laissé vide. Les certificats de distribution Windows et Apple sont à gérer séparément si une publication en boutique est prévue.

### Vérifier que les quatre exports correspondent

Le [contrôle des ressources](../scripts/check_exports.py) est exécuté par la CI après la signature de test et au début de l’assemblage de la publication. Il peut aussi être lancé avec `python3 scripts/check_exports.py` après les quatre exports et la signature Android. Il compare le paquet inclus dans l’exécutable Linux, celui de Windows, celui d’iOS et les fichiers de jeu dans l’APK signé. Il vérifie l’option d’affichage de l’écran de démarrage propre à iOS et ignore les métadonnées d’initialisation du moteur Android. Si un export est resté sur une version précédente, le rapport donne les premiers chemins qui diffèrent.

Le format lu est celui de Godot 4.7.2, paquet PCK v4 avec répertoire en clair. Le nœud racine de la [scène principale](../game/main.tscn) conserve son identifiant pour stabiliser l’export. L’empreinte affichée porte sur les ressources communes triées par chemin, indépendamment des horodatages des archives. Utiliser le manifeste de publication pour vérifier les fichiers téléchargés.

## Préparer une mise à jour

1. Augmenter `config/version` dans [project.godot](../project.godot) ainsi que `version/code` pour Android, les versions Windows et les deux numéros Apple dans [export_presets.cfg](../export_presets.cfg). Le titre et les crédits lisent la version du projet. Mettre à jour les liens de téléchargement et les notes destinées aux joueurs.
2. Incrémenter `rev` pour chaque parcours dont les indices ou la géométrie ont changé. Conserver le format du profil ou prévoir sa migration.
3. Vérifier les changements depuis un profil neuf et un profil existant. Lancer les [tests](Validation.md) et contrôler les quatre sorties.
4. Pousser les sources et attendre les trois tâches de [GitHub Actions](https://github.com/FrancoisBasset/SuperChochodileBros/actions/workflows/native.yml). La CI utilise `contents: read`, un certificat Android temporaire et deux compilations Xcode sans identité de signature.
5. Avec le droit GitHub d’écriture sur le contenu, préparer une **Release** en brouillon sur la révision testée, joindre les quatre paquets et les empreintes, relire les notes et publier. Vérifier ensuite les téléchargements publics et leurs empreintes. L’installation et le jeu n’utilisent ni GitHub Pages ni navigateur.
