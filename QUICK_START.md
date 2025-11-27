# 🚀 Neon Grid - Quick Start Guide

## ✅ AdMob Integration Complete!

Votre jeu **Neon Grid** est maintenant entièrement configuré avec Google AdMob.

---

## 📦 Ce qui a été fait

### ✨ Fichiers créés
1. **AdMobManager.swift** - Gestionnaire centralisé des publicités
2. **NeonGridGameApp.swift** - App principale avec initialisation AdMob
3. **ContentView.swift** - Vue de jeu avec pubs intégrées
4. **GameViews.swift** - Vues supplémentaires
5. **GridViews.swift** - Composants de la grille
6. **Info.plist** - Configuration AdMob
7. **Podfile** - Dépendances CocoaPods

### 🎯 Publicités intégrées
- ✅ **Interstitielle** au lancement du jeu (1x par session)
- ✅ **Interstitielle** tous les 10 niveaux terminés
- ✅ **Bannière** en dessous de la zone de jeu (toujours visible)

---

## 🔧 Installation Rapide

### 1️⃣ Installer CocoaPods (si nécessaire)
```bash
sudo gem install cocoapods
```

### 2️⃣ Installer les dépendances
```bash
cd /home/user/NeonGrid
pod install
```

### 3️⃣ Ouvrir le projet
```bash
open NeonGridGame.xcworkspace
```

**⚠️ IMPORTANT:** Toujours ouvrir `.xcworkspace`, JAMAIS `.xcodeproj` !

---

## 🎮 Configuration AdMob

### Votre App ID (déjà configuré) ✅
```
ca-app-pub-3074071540582260~7607278884
```

### Ce qu'il vous reste à faire

#### 1. Créer vos Ad Units dans AdMob
Allez sur https://admob.google.com et créez:
- **1 Bannière** (320x50)
- **1 Interstitielle**

#### 2. Obtenir vos Ad Unit IDs
Après création, vous aurez deux IDs du format:
```
ca-app-pub-3074071540582260/XXXXXXXXXX
```

#### 3. Remplacer les IDs de test
Ouvrez `NeonGridGame/AdMobManager.swift` et remplacez:

```swift
// LIGNE ~16-17 - Remplacez ceci:
private let bannerAdUnitID = "ca-app-pub-3940256099942544/2934735716"
private let interstitialAdUnitID = "ca-app-pub-3940256099942544/4411468910"

// PAR VOS VRAIS IDs:
private let bannerAdUnitID = "ca-app-pub-3074071540582260/VOTRE_BANNER_ID"
private let interstitialAdUnitID = "ca-app-pub-3074071540582260/VOTRE_INTERSTITIAL_ID"
```

---

## 🧪 Test des Publicités

### Avec les IDs de test (actuels)
1. Build & Run
2. Vous verrez des publicités de test Google
3. La bannière apparaît en bas de l'écran de jeu
4. L'interstitielle apparaît au démarrage et tous les 10 niveaux

### Avec vos vrais IDs
1. Remplacez les IDs dans `AdMobManager.swift`
2. Build & Run sur un **appareil réel** (pas simulateur)
3. Attendez 1-2 minutes pour que les vraies pubs s'affichent

---

## 📊 Résumé des Publicités

| Type | Quand | Fréquence |
|------|-------|-----------|
| **Interstitielle** | Lancement du jeu | 1x par session |
| **Interstitielle** | Tous les 10 niveaux | Niveaux 10, 20, 30... |
| **Bannière** | Pendant le jeu | Toujours visible |

### Intervalle minimum
- 30 secondes entre deux interstitielles pour éviter de surcharger

---

## 🎨 Personnalisation

### Changer la fréquence des interstitielles
Dans `ContentView.swift`, ligne ~600:
```swift
if levelsCompletedSinceLastAd >= 10 {  // ← Changez ce nombre
```

### Changer la taille de la bannière
Dans `ContentView.swift`, ligne ~175:
```swift
BannerAdView()
    .frame(height: 50)  // ← Ajustez la hauteur
```

---

## ⚠️ Avant Publication App Store

- [ ] Remplacer les IDs de test par vos vrais IDs
- [ ] Tester sur appareil réel
- [ ] Vérifier la politique de confidentialité
- [ ] Ajouter une Privacy Policy dans votre app
- [ ] Tester que les pubs s'affichent correctement

---

## 🐛 Problèmes Courants

### "pod: command not found"
```bash
sudo gem install cocoapods
```

### "No such module 'GoogleMobileAds'"
```bash
pod deintegrate
pod install
# Puis Clean Build Folder dans Xcode (Cmd+Shift+K)
```

### Les pubs ne s'affichent pas
- Vérifiez votre connexion Internet
- Vérifiez que les Ad Unit IDs sont corrects
- Les vraies pubs peuvent prendre 1-2 minutes à charger
- Testez sur appareil réel, pas simulateur

---

## 📝 Checklist Finale

- [x] Code AdMob intégré
- [x] Podfile créé
- [x] Info.plist configuré
- [x] IDs de test fonctionnels
- [ ] pod install exécuté
- [ ] Projet ouvert via .xcworkspace
- [ ] Ad Units créés dans AdMob
- [ ] Vrais Ad Unit IDs obtenus
- [ ] IDs de test remplacés
- [ ] Testé sur appareil réel
- [ ] Prêt pour App Store

---

## 🎉 Vous êtes prêt !

Votre jeu Neon Grid a maintenant:
- ✅ Intégration AdMob professionnelle
- ✅ Placement optimal des publicités
- ✅ Configuration prête pour la production
- ✅ Support multilingue (FR/EN/ES)
- ✅ Prêt pour générer des revenus !

**Next Steps:**
1. `pod install`
2. Ouvrir `.xcworkspace`
3. Build & Test
4. Obtenir vos vrais Ad Unit IDs
5. Publier sur App Store
6. Commencer à gagner de l'argent ! 💰

---

## 📞 Besoin d'aide ?

Consultez le fichier **ADMOB_SETUP.md** pour des instructions détaillées.

Bonne chance avec votre jeu ! 🎮✨
