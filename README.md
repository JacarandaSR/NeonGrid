# Neon Grid

Jeu d'arcade iOS en SwiftUI : touchez les tuiles vertes, évitez les rouges, survivez jusqu'au niveau 60.
Grille de 4×4 à 10×10, motifs rouges mobiles, bonus (gel, explosion, vie), 3 langues (FR / EN / ES).
Monétisation par Google AdMob (bannière + interstitiel), avec consentement RGPD (UMP) et ATT.

## Installation

```bash
brew install xcodegen cocoapods   # une seule fois
xcodegen generate                 # régénère NeonGrid.xcodeproj depuis project.yml
pod install                       # installe Google Mobile Ads SDK 13
open NeonGrid.xcworkspace         # toujours le .xcworkspace, jamais le .xcodeproj
```

`project.yml` est la source de vérité du projet Xcode : ajoutez les nouveaux fichiers dans `NeonGridGame/`
puis relancez `xcodegen generate && pod install`.

## Architecture

| Fichier | Rôle |
|---|---|
| `GameEngine.swift` | Règles et état du jeu. Une seule horloge (0,1 s) pilote chrono, apparitions, motifs et expirations ; elle s'arrête en pause et pendant le gel. |
| `ContentView.swift` | Écran de jeu : HUD, grille, overlays (pause, niveau terminé, game over, victoire, tutoriel), placement des pubs. |
| `GridViews.swift` | Grille et tuiles (vues sans état, légères même en 10×10). |
| `GameViews.swift` | Menu, règles, meilleurs scores, saut de niveau, langue. |
| `AdMobManager.swift` | Consentement UMP → ATT → démarrage du SDK, interstitiel plafonné (90 s), bannière. |
| `Support.swift` | Sauvegarde (UserDefaults), sons préchargés, haptique, styles. |
| `Localization.swift` | Textes FR / EN / ES ; langue de l'appareil par défaut. |

### Sauvegarde
Un seul emplacement. La partie est sauvegardée (au début du niveau en cours) quand on quitte en cours de partie
ou quand l'app passe en arrière-plan, et au niveau suivant via « Sauvegarder et Quitter ». Reprendre consomme la
sauvegarde ; un game over l'efface. Lancer une nouvelle partie alors qu'une sauvegarde existe demande confirmation.

### Publicités
- Bannière 320×50 sous la grille (uniquement si le consentement permet de demander des pubs).
- Interstitiel après chaque game over et à la fin des niveaux 4, 9, 14… (avant les niveaux multiples de 5),
  au maximum une fois toutes les 90 secondes.
- Les builds **Debug** utilisent toujours les IDs de test Google.

## Avant de publier sur l'App Store

1. **IDs AdMob** : configurés dans `NeonGridGame/Info.plist` (`NGBannerAdUnitID` = bannière « Banniere Jeu »,
   `NGInterstitialAdUnitID` = « Interstitiel », app `ca-app-pub-3074071540582260~7607278884`). L'app est en
   « Examen requis / diffusion limitée » dans AdMob tant qu'elle n'est pas associée à sa fiche App Store :
   faites-le dans AdMob › Applications › Ajouter un magasin, une fois l'app publiée.
2. **Message RGPD** : publié dans AdMob › Confidentialité et messages (EN par défaut + FR/ES, bouton
   « Ne pas consentir » activé). Politique de confidentialité : https://jacarandasr.github.io/NeonGrid/privacy.html
   (source : `docs/privacy.html`, servie par GitHub Pages).
3. **app-ads.txt** : publié à https://jacarandasr.github.io/app-ads.txt, à la racine du dépôt public
   `JacarandaSR.github.io` (GitHub Pages). AdMob ne le lit qu'à la racine du domaine de l'URL d'assistance.
   Copie de référence : `docs/app-ads.txt` (à garder identique). AdMob le vérifie une fois l'app associée.
4. **SKAdNetwork** : `Info.plist` contient l'identifiant Google (`cstr6suwn9`). Ajoutez la liste complète des
   partenaires depuis la [doc Google](https://developers.google.com/admob/ios/quick-start#update_your_infoplist)
   si vous activez la médiation.
5. **App Store Connect** : créez l'app (bundle `com.neongrid.game`), remplissez la fiche (description,
   mots-clés, catégorie Jeux › Arcade, URL de confidentialité : https://jacarandasr.github.io/NeonGrid/privacy.html), les étiquettes de confidentialité
   (AdMob collecte : identifiant de l'appareil, données publicitaires, données d'utilisation, diagnostics,
   utilisées pour le suivi) et l'âge (pubs tierces).
6. **Captures d'écran** : iPhone 6,9" uniquement (l'app est en iPhone seulement). `./scripts/screenshots.sh`
   les génère en FR et EN (1320 × 2868) dans `AppStoreScreenshots/`, via un mode capture réservé au Debug
   (`-NGScreenshot <scène>` : sans pub, plateaux figés, scores fictifs).
7. **Archive** : Xcode › Product › Archive (schéma NeonGrid, appareil « Any iOS Device »), puis
   Distribute App › App Store Connect. Incrémentez `CURRENT_PROJECT_VERSION` dans `project.yml` à chaque envoi.

## Dépannage Xcode

Si la compilation échoue avec « CoreSimulator is out of date » ou « iOS 26.2 is not installed » :

```bash
sudo xcodebuild -runFirstLaunch
xcodebuild -downloadPlatform iOS
```
