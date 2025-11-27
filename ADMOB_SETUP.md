# 🎯 AdMob Integration Setup Guide for Neon Grid

## ✅ What Has Been Done

### Files Created/Modified:
1. **Podfile** - CocoaPods configuration with Google AdMob SDK
2. **Info.plist** - AdMob App ID and SKAdNetwork configurations
3. **AdMobManager.swift** - Centralized ad management system
4. **NeonGridGameApp.swift** - App initialization with AdMob
5. **ContentView.swift** - Game view with ad integrations
6. **GameViews.swift** - Supporting game views
7. **GridViews.swift** - Grid and cell components

### Ad Integrations:
- ✅ **Interstitial Ad** at game start (once per session)
- ✅ **Interstitial Ad** every 10 levels completed
- ✅ **Banner Ad** below game area (always visible)

---

## 📋 Installation Steps

### Step 1: Install CocoaPods (if not already installed)

```bash
# Install CocoaPods
sudo gem install cocoapods

# Verify installation
pod --version
```

### Step 2: Install Dependencies

Navigate to your project directory and run:

```bash
cd /home/user/NeonGrid
pod install
```

**IMPORTANT:** After running `pod install`, you MUST open the `.xcworkspace` file, NOT the `.xcodeproj` file:

```bash
open NeonGridGame.xcworkspace
```

### Step 3: Configure Your AdMob Account

1. **Create AdMob Account** (if you don't have one):
   - Go to https://admob.google.com
   - Sign in with your Google account
   - Complete the registration

2. **Get Your Ad Unit IDs**:
   - In AdMob dashboard, go to "Apps"
   - Add your app (if not already added)
   - Create ad units:
     - **Banner Ad Unit** (320x50)
     - **Interstitial Ad Unit**

3. **Copy Your Ad Unit IDs**

### Step 4: Update Ad Unit IDs in Code

Open `NeonGridGame/AdMobManager.swift` and replace the test IDs with your real IDs:

```swift
// REPLACE THESE WITH YOUR ACTUAL AD UNIT IDs
private let bannerAdUnitID = "ca-app-pub-3074071540582260/YOUR_BANNER_ID"
private let interstitialAdUnitID = "ca-app-pub-3074071540582260/YOUR_INTERSTITIAL_ID"
```

**Current Configuration:**
- App ID (already set in Info.plist): `ca-app-pub-3074071540582260~7607278884`
- Banner ID: **You need to create this in AdMob dashboard**
- Interstitial ID: **You need to create this in AdMob dashboard**

### Step 5: Test Ads (Optional)

The code currently uses Google's test ad IDs. To test:

1. Build and run the app
2. You should see test ads appearing:
   - Interstitial when game starts
   - Banner at bottom of game screen
   - Interstitial every 10 levels

### Step 6: Enable Real Ads

Once you have your real Ad Unit IDs:

1. Open `AdMobManager.swift`
2. Uncomment the production IDs section
3. Comment out or remove the test IDs
4. Replace with your actual IDs

```swift
// Production Configuration (UNCOMMENT AND COMPLETE)
private let bannerAdUnitID = "ca-app-pub-3074071540582260/XXXXX" // Your Banner ID
private let interstitialAdUnitID = "ca-app-pub-3074071540582260/XXXXX" // Your Interstitial ID
```

---

## 🎮 How Ads Work in Your Game

### 1. Interstitial Ad at Game Start
- Shows once when entering the game from menu
- 30-second minimum interval between ads
- Smooth transition with completion handlers

### 2. Interstitial Ad Every 10 Levels
- Automatic tracking of completed levels
- Shows after completing levels 10, 20, 30, etc.
- Resets counter after showing ad

### 3. Banner Ad
- Always visible during gameplay
- Positioned below the game grid
- 50px height, responsive width
- Black background for contrast

---

## 🔧 Customization Options

### Change Ad Frequency

In `ContentView.swift`, modify:

```swift
// Show ad every X levels (currently 10)
if levelsCompletedSinceLastAd >= 10 {  // Change this number
    levelsCompletedSinceLastAd = 0
    showInterstitialAd { ... }
}
```

### Change Banner Position

In `ContentView.swift`, find:

```swift
BannerAdView()
    .frame(height: 50)  // Adjust height
    .background(Color.black.opacity(0.3))  // Change background
    .cornerRadius(8)  // Adjust corner radius
    .padding(.horizontal, 8)  // Adjust padding
```

### Disable Ads for Testing

Set test mode in `AdMobManager.swift`:

```swift
// Keep using test IDs for development
private let bannerAdUnitID = "ca-app-pub-3940256099942544/2934735716"
private let interstitialAdUnitID = "ca-app-pub-3940256099942544/4411468910"
```

---

## 📱 Testing Checklist

- [ ] CocoaPods installed
- [ ] Dependencies installed via `pod install`
- [ ] Project opens via `.xcworkspace`
- [ ] App builds without errors
- [ ] Test interstitial shows at game start
- [ ] Test banner appears below game grid
- [ ] Real Ad Unit IDs obtained from AdMob
- [ ] Real Ad Unit IDs updated in code
- [ ] Real ads tested on device
- [ ] Ads comply with Apple App Store policies

---

## ⚠️ Important Notes

### Before App Store Submission:

1. **Replace Test IDs** with your real Ad Unit IDs
2. **Test on Real Device** (ads don't always work well in simulator)
3. **Verify Ad Compliance** with Apple's guidelines
4. **Add Privacy Policy** (required for apps with ads)
5. **Update App Store Description** to mention ads

### Privacy Considerations:

The `Info.plist` includes:
```xml
<key>NSUserTrackingUsageDescription</key>
<string>This identifier will be used to deliver personalized ads to you.</string>
```

You may want to customize this message in `Info.plist`.

### SKAdNetwork:

The `Info.plist` includes all major ad network SKAdNetwork IDs for proper attribution.

---

## 🐛 Troubleshooting

### "pod: command not found"
```bash
sudo gem install cocoapods
```

### "No such module 'GoogleMobileAds'"
```bash
pod deintegrate
pod install
# Then clean build folder in Xcode (Cmd+Shift+K)
```

### Ads Not Showing
- Check internet connection
- Verify Ad Unit IDs are correct
- Check AdMob dashboard for ad availability
- Test ads may have regional restrictions

### Build Errors
- Make sure you're opening `.xcworkspace`, not `.xcodeproj`
- Clean build folder (Cmd+Shift+K)
- Delete `DerivedData` folder

---

## 📞 Support

If you encounter issues:

1. Check [Google AdMob Documentation](https://developers.google.com/admob/ios/quick-start)
2. Check [CocoaPods Troubleshooting](https://guides.cocoapods.org/using/troubleshooting)
3. Verify your AdMob account is properly set up

---

## 🎉 You're All Set!

Your Neon Grid game now has:
- Professional ad integration
- Optimized ad placement
- Revenue generation capability
- App Store ready monetization

**Next Steps:**
1. Test thoroughly
2. Get real Ad Unit IDs
3. Submit to App Store
4. Start earning! 💰
