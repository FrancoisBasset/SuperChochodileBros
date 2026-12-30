# Jouer sur iPhone et iPad

Le dossier iOS contient le projet Xcode, le paquet de jeu `SuperChochodileBros.pck`, le moteur et ses bibliothèques pour simulateur et appareil. Tout est déjà exporté. Il reste à compiler et, sur appareil physique, à signer.

## Lancer sur simulateur

1. Sur un Mac, installe Xcode et un environnement de simulation iOS depuis **Xcode → Settings → Components**.
2. Décompresse intégralement l’archive iOS. Garde le projet et les fichiers voisins dans le même dossier.
3. Ouvre `SuperChochodileBros.xcodeproj`. Choisis le schéma **SuperChochodileBros** puis un iPhone ou un iPad **Simulator** disponible. Dans **Product → Scheme → Edit Scheme → Run**, sélectionne **Release**.
4. Lance avec **⌘R**. Fais pivoter le simulateur si nécessaire. Commence la partie en touchant **Commencer**, **Jouer** puis **En route !**.

La configuration d’export cible arm64 pour l’appareil. Sur un Mac Intel, une compilation en ligne de commande permet de sélectionner explicitement le simulateur x86_64. Depuis le répertoire contenant le projet, avec l’application Xcode choisie dans les réglages des outils en ligne de commande, utilise les commandes suivantes.

```bash
xcodebuild -project SuperChochodileBros.xcodeproj \
  -scheme SuperChochodileBros -configuration Release \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath ./DerivedData ARCHS="$(uname -m)" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
xcrun simctl list devices available
```

Démarre un seul simulateur iOS dans Xcode, attends l’écran d’accueil, puis exécute ces deux commandes.

```bash
xcrun simctl install booted ./DerivedData/Build/Products/Release-iphonesimulator/SuperChochodileBros.app
xcrun simctl launch booted io.github.francoisbasset.superchochodilebros
```

## Installer sur un appareil personnel

- Le projet vise iOS 14 ou ultérieur, les appareils arm64 et les deux orientations paysage. La version d’Xcode et son SDK doivent aussi prendre en charge l’appareil.
- Ouvre **Xcode → Settings → Accounts**, ajoute ton compte Apple et sélectionne l’équipe dans **Signing & Capabilities** de la cible. Active la gestion automatique des certificats.
- L’identifiant proposé est `io.github.francoisbasset.superchochodilebros`. S’il est déjà utilisé par une autre équipe, choisis un identifiant unique dans ton propre domaine. Les sauvegardes sont liées au conteneur de l’application.
- Connecte l’appareil, confirme la relation de confiance et active le mode développeur si iOS le demande. Sélectionne l’appareil et lance **⌘R** avec la configuration **Release**.
- Avec une équipe personnelle gratuite, la signature expire périodiquement. Apple impose des conditions distinctes pour TestFlight et l’App Store.

## Réexporter depuis le dépôt

Ouvre le dépôt dans Godot 4.7.2 avec les modèles d’export de cette version. Lance `bash scripts/export.sh iOS` depuis la racine. L’export produit `build/ios/` et conserve un éventuel export précédent dans `build/ios-previous-…/project`. Le script corrige le champ d’équipe vide, vérifie les bibliothèques et les orientations, définit la langue française et retire les descriptions vides de caméra, de microphone et de photothèque.

Pour vérifier la compilation pour appareil sans signature depuis le dossier exporté, utilise cette commande.

```bash
xcodebuild -project SuperChochodileBros.xcodeproj \
  -scheme SuperChochodileBros -configuration Release \
  -sdk iphoneos -destination 'generic/platform=iOS' \
  -derivedDataPath ./DerivedData \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
```

La sortie compilée sans identité Apple ne s’installe pas sur un téléphone. Pour créer une archive de distribution, configure l’équipe Apple Developer, le numéro de version et le profil, sélectionne **Any iOS Device** puis **Product → Archive**. La validation App Store Connect, le dossier de confidentialité et les droits de diffusion des illustrations du personnage restent à vérifier avant toute soumission en boutique. Aucune identité de signature Apple n’est incluse dans le dépôt.
