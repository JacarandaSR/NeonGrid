//
//  AdMobManager.swift
//  NeonGridGame
//
//  AdMob Integration Manager
//  Handles Interstitial and Banner Ads
//

import Foundation
import GoogleMobileAds
import UIKit
import SwiftUI

// MARK: - AdMob Manager

class AdMobManager: NSObject, ObservableObject {
    static let shared = AdMobManager()

    // IMPORTANT: Replace with your actual Ad Unit IDs from AdMob dashboard
    // These are test IDs - MUST be replaced before production
    private let bannerAdUnitID = "ca-app-pub-3940256099942544/2934735716" // Test Banner ID
    private let interstitialAdUnitID = "ca-app-pub-3940256099942544/4411468910" // Test Interstitial ID

    // Production IDs (à remplacer par vos véritables IDs)
    // private let bannerAdUnitID = "ca-app-pub-3074071540582260/XXXXX" // Your Banner ID
    // private let interstitialAdUnitID = "ca-app-pub-3074071540582260/XXXXX" // Your Interstitial ID

    @Published var interstitialAd: GADInterstitialAd?
    @Published var isInterstitialReady = false

    private var lastInterstitialShow: Date?
    private let minimumInterstitialInterval: TimeInterval = 30 // 30 seconds minimum between ads

    private override init() {
        super.init()
    }

    // MARK: - Initialize AdMob

    func initializeAdMob() {
        GADMobileAds.sharedInstance().start { status in
            print("✅ AdMob initialized successfully")
            print("Adapter statuses: \(status.adapterStatusesByClassName)")

            // Preload first interstitial
            self.loadInterstitial()
        }
    }

    // MARK: - Interstitial Ads

    func loadInterstitial() {
        let request = GADRequest()

        GADInterstitialAd.load(
            withAdUnitID: interstitialAdUnitID,
            request: request
        ) { [weak self] ad, error in
            if let error = error {
                print("❌ Failed to load interstitial ad: \(error.localizedDescription)")
                self?.isInterstitialReady = false

                // Retry after 30 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 30) {
                    self?.loadInterstitial()
                }
                return
            }

            print("✅ Interstitial ad loaded successfully")
            self?.interstitialAd = ad
            self?.isInterstitialReady = true
            self?.interstitialAd?.fullScreenContentDelegate = self
        }
    }

    func showInterstitial(from viewController: UIViewController?, completion: (() -> Void)? = nil) {
        // Check if enough time has passed since last ad
        if let lastShow = lastInterstitialShow,
           Date().timeIntervalSince(lastShow) < minimumInterstitialInterval {
            print("⚠️ Interstitial ad shown too recently, skipping")
            completion?()
            return
        }

        guard let interstitial = interstitialAd,
              isInterstitialReady else {
            print("⚠️ Interstitial ad not ready")
            completion?()
            loadInterstitial() // Reload for next time
            return
        }

        guard let rootViewController = viewController ?? UIApplication.shared.windows.first?.rootViewController else {
            print("❌ No view controller available to show ad")
            completion?()
            return
        }

        lastInterstitialShow = Date()
        interstitial.present(fromRootViewController: rootViewController)

        // Completion will be called in delegate method
        if completion != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                completion?()
            }
        }
    }

    // MARK: - Banner Ads

    func createBannerView() -> GADBannerView {
        let bannerView = GADBannerView(adSize: GADAdSizeBanner)
        bannerView.adUnitID = bannerAdUnitID

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            bannerView.rootViewController = rootViewController
        }

        let request = GADRequest()
        bannerView.load(request)

        return bannerView
    }
}

// MARK: - GADFullScreenContentDelegate

extension AdMobManager: GADFullScreenContentDelegate {
    func adDidRecordImpression(_ ad: GADFullScreenPresentingAd) {
        print("📊 Ad recorded impression")
    }

    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("❌ Ad failed to present: \(error.localizedDescription)")
        isInterstitialReady = false
        loadInterstitial() // Reload
    }

    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("📺 Ad will present")
    }

    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("👋 Ad dismissed")
        isInterstitialReady = false
        loadInterstitial() // Reload for next time
    }
}

// MARK: - Banner View Representable for SwiftUI

struct BannerAdView: UIViewRepresentable {
    func makeUIView(context: Context) -> GADBannerView {
        let bannerView = AdMobManager.shared.createBannerView()
        return bannerView
    }

    func updateUIView(_ uiView: GADBannerView, context: Context) {
        // No updates needed
    }
}

// MARK: - Helper Extension

extension UIApplication {
    var currentKeyWindow: UIWindow? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }

    var rootViewController: UIViewController? {
        currentKeyWindow?.rootViewController
    }
}
