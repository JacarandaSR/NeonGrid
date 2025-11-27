# 🎯 Comment obtenir vos Ad Unit IDs AdMob

## 📱 Votre App ID (déjà configuré)
```
ca-app-pub-3074071540582260~7607278884
```

## 🔑 Ce dont vous avez besoin

Vous devez créer **2 Ad Units** dans votre compte AdMob :
1. **Bannière** (320x50)
2. **Interstitielle**

---

## 📋 Étapes détaillées

### 1. Connectez-vous à AdMob
🔗 https://admob.google.com

### 2. Sélectionnez ou créez votre application

#### Si l'app n'existe pas encore :
1. Cliquez sur **"Apps"** dans le menu
2. Cliquez sur **"Add App"**
3. Sélectionnez **"iOS"** comme plateforme
4. Choisissez **"Non"** pour "Is your app published on the App Store?"
5. Entrez le nom : **"Neon Grid"**
6. Vérifiez que l'App ID est : `ca-app-pub-3074071540582260~7607278884`
7. Cliquez sur **"Add"**

### 3. Créer l'Ad Unit pour la Bannière

1. Dans votre app, cliquez sur **"Ad units"**
2. Cliquez sur **"Add ad unit"**
3. Sélectionnez **"Banner"**
4. Configurez :
   - **Ad unit name** : `Neon Grid Banner`
   - **Ad unit format** : `Banner (320x50)`
5. Cliquez sur **"Create ad unit"**
6. **COPIEZ** l'Ad Unit ID qui apparaît (format: `ca-app-pub-3074071540582260/XXXXXXXXXX`)

### 4. Créer l'Ad Unit pour l'Interstitielle

1. Retournez aux **"Ad units"**
2. Cliquez sur **"Add ad unit"**
3. Sélectionnez **"Interstitial"**
4. Configurez :
   - **Ad unit name** : `Neon Grid Interstitial`
5. Cliquez sur **"Create ad unit"**
6. **COPIEZ** l'Ad Unit ID qui apparaît (format: `ca-app-pub-3074071540582260/XXXXXXXXXX`)

---

## ✏️ Remplacer les IDs de test

### Ouvrez le fichier : `NeonGridGame/AdMobManager.swift`

Cherchez les lignes **16-17** :

```swift
// REMPLACEZ CECI (IDs de test) :
private let bannerAdUnitID = "ca-app-pub-3940256099942544/2934735716"
private let interstitialAdUnitID = "ca-app-pub-3940256099942544/4411468910"

// PAR VOS VRAIS IDs :
private let bannerAdUnitID = "ca-app-pub-3074071540582260/VOTRE_BANNER_ID_ICI"
private let interstitialAdUnitID = "ca-app-pub-3074071540582260/VOTRE_INTERSTITIAL_ID_ICI"
```

### Exemple avec des IDs fictifs :
```swift
// Exemple (UTILISEZ VOS VRAIS IDs !)
private let bannerAdUnitID = "ca-app-pub-3074071540582260/1234567890"
private let interstitialAdUnitID = "ca-app-pub-3074071540582260/0987654321"
```

---

## ✅ Vérification

Après avoir remplacé les IDs :

1. **Build** le projet dans Xcode
2. **Run** sur un appareil réel (pas simulateur)
3. Lancez le jeu
4. Vous devriez voir :
   - Une pub interstitielle au démarrage
   - Une bannière en bas pendant le jeu
   - Une pub interstitielle tous les 10 niveaux

**Note :** Les vraies pubs peuvent prendre 1-2 minutes à s'afficher la première fois.

---

## 🎨 Template pour vos notes

Gardez vos IDs en sécurité :

```
=== NEON GRID - AdMob IDs ===

App ID:
ca-app-pub-3074071540582260~7607278884

Banner Ad Unit ID:
ca-app-pub-3074071540582260/___________

Interstitial Ad Unit ID:
ca-app-pub-3074071540582260/___________

Date de création : ___________
```

---

## ⚠️ Important

- **Ne partagez JAMAIS** vos Ad Unit IDs publiquement
- **Ne commitez PAS** vos vrais IDs dans un repo public
- Gardez une copie de sauvegarde de vos IDs
- Testez toujours sur appareil réel avant publication

---

## 🚀 Prochaines étapes

Après avoir configuré vos Ad Unit IDs :

1. ✅ Tester les pubs sur appareil réel
2. ✅ Vérifier que tout fonctionne
3. ✅ Préparer l'app pour l'App Store
4. ✅ Ajouter une Privacy Policy
5. ✅ Soumettre à Apple pour review
6. ✅ Publier et commencer à gagner ! 💰

---

## 📞 Besoin d'aide ?

- [Documentation AdMob iOS](https://developers.google.com/admob/ios/quick-start)
- [Centre d'aide AdMob](https://support.google.com/admob)
- Fichier `ADMOB_SETUP.md` pour plus de détails

Bonne chance ! 🎮✨
