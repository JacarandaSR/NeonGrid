//
//  AdMobManager.swift
//  NeonGrid
//
//  Google Mobile Ads (v13) + User Messaging Platform consent (GDPR) + ATT.
//

import Foundation
import UIKit
import SwiftUI
import GoogleMobileAds
import UserMessagingPlatform
import AppTrackingTransparency

final class AdMobManager: NSObject, ObservableObject {
    static let shared = AdMobManager()

    // MARK: Ad unit IDs

    // Google's sample IDs: always used in Debug builds so you never click your own ads.
    private static let testBannerID = "ca-app-pub-3940256099942544/2934735716"
    private static let testInterstitialID = "ca-app-pub-3940256099942544/4411468910"

    // Production IDs are read from Info.plist (NGBannerAdUnitID / NGInterstitialAdUnitID).
    // Until they are filled in, Release builds keep using the test IDs.
    private static func unitID(infoKey: String, fallback: String) -> String {
        #if DEBUG
        return fallback
        #else
        guard let value = Bundle.main.object(forInfoDictionaryKey: infoKey) as? String,
              value.hasPrefix("ca-app-pub-"), !value.contains("XXXX") else { return fallback }
        return value
        #endif
    }

    private let bannerAdUnitID = AdMobManager.unitID(infoKey: "NGBannerAdUnitID", fallback: testBannerID)
    private let interstitialAdUnitID = AdMobManager.unitID(infoKey: "NGInterstitialAdUnitID", fallback: testInterstitialID)

    // MARK: State

    @Published private(set) var canRequestAds = false
    @Published private(set) var privacyOptionsRequired = false

    private var interstitialAd: InterstitialAd?
    private var isLoadingInterstitial = false
    private var didStartSDK = false
    private var didGatherConsent = false
    private var lastInterstitialShow: Date?
    private let minimumInterstitialInterval: TimeInterval = 90
    private var adDismissalCompletion: (() -> Void)?

    private override init() {
        super.init()
    }

    // MARK: - Consent + start

    /// Call once the first screen is visible. Shows the GDPR form when required,
    /// then the iOS tracking prompt, then starts the SDK.
    func gatherConsentAndStart() {
        guard !didGatherConsent, !ScreenshotMode.isActive else { return }
        didGatherConsent = true

        let parameters = RequestParameters()
        ConsentInformation.shared.requestConsentInfoUpdate(with: parameters) { [weak self] error in
            guard let self = self else { return }
            if let error = error {
                self.log("Consent info error: \(error.localizedDescription)")
                self.startSDKIfAllowed()
                return
            }
            DispatchQueue.main.async {
                ConsentForm.loadAndPresentIfRequired(from: UIApplication.shared.topViewController) { formError in
                    if let formError = formError {
                        self.log("Consent form error: \(formError.localizedDescription)")
                    }
                    self.requestTrackingAuthorization {
                        self.startSDKIfAllowed()
                    }
                }
            }
        }
        // Consent from a previous launch lets ads start right away.
        startSDKIfAllowed()
    }

    private func requestTrackingAuthorization(then completion: @escaping () -> Void) {
        guard #available(iOS 14, *), ATTrackingManager.trackingAuthorizationStatus == .notDetermined else {
            completion()
            return
        }
        // The prompt only appears while the app is active; a short delay lets the consent form finish dismissing.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            ATTrackingManager.requestTrackingAuthorization { _ in
                DispatchQueue.main.async { completion() }
            }
        }
    }

    private func startSDKIfAllowed() {
        DispatchQueue.main.async {
            let info = ConsentInformation.shared
            self.canRequestAds = info.canRequestAds
            self.privacyOptionsRequired = info.privacyOptionsRequirementStatus == .required
            guard info.canRequestAds, !self.didStartSDK else { return }
            self.didStartSDK = true
            // The manager is a process-wide singleton, so a strong capture is fine.
            MobileAds.shared.start { _ in
                DispatchQueue.main.async { self.loadInterstitial() }
            }
        }
    }

    /// Lets the user change their consent choice (required by GDPR when a form was shown).
    func presentPrivacyOptions() {
        ConsentForm.presentPrivacyOptionsForm(from: UIApplication.shared.topViewController) { [weak self] error in
            if let error = error { self?.log("Privacy options error: \(error.localizedDescription)") }
            self?.startSDKIfAllowed()
        }
    }

    // MARK: - Interstitial

    func loadInterstitial() {
        guard canRequestAds, interstitialAd == nil, !isLoadingInterstitial else { return }
        isLoadingInterstitial = true
        InterstitialAd.load(with: interstitialAdUnitID, request: Request()) { [weak self] ad, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoadingInterstitial = false
                if let error = error {
                    self.log("Interstitial failed to load: \(error.localizedDescription)")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 60) { self.loadInterstitial() }
                    return
                }
                ad?.fullScreenContentDelegate = self
                self.interstitialAd = ad
            }
        }
    }

    /// Shows an interstitial if one is ready and the frequency cap allows it.
    /// `completion` always runs exactly once, after the ad closes or immediately if no ad is shown.
    func showInterstitialIfReady(completion: @escaping () -> Void) {
        if let last = lastInterstitialShow, Date().timeIntervalSince(last) < minimumInterstitialInterval {
            completion()
            return
        }
        guard let ad = interstitialAd, let presenter = UIApplication.shared.topViewController else {
            loadInterstitial()
            completion()
            return
        }
        adDismissalCompletion = completion
        lastInterstitialShow = Date()
        SoundManager.shared.pauseBackgroundMusic()
        ad.present(from: presenter)
    }

    private func finishFullScreenAd() {
        interstitialAd = nil
        let completion = adDismissalCompletion
        adDismissalCompletion = nil
        DispatchQueue.main.async { completion?() }
        loadInterstitial()
    }

    // MARK: - Banner

    func makeBannerView() -> BannerView {
        let banner = BannerView(adSize: AdSizeBanner)
        banner.adUnitID = bannerAdUnitID
        banner.rootViewController = UIApplication.shared.topViewController
        return banner
    }

    private func log(_ message: String) {
        #if DEBUG
        print("[Ads] \(message)")
        #endif
    }
}

// MARK: - FullScreenContentDelegate

extension AdMobManager: FullScreenContentDelegate {
    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        log("Interstitial failed to present: \(error.localizedDescription)")
        finishFullScreenAd()
    }

    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        finishFullScreenAd()
    }
}

// MARK: - SwiftUI banner

struct BannerAdView: View {
    @ObservedObject private var ads = AdMobManager.shared

    var body: some View {
        Group {
            if ads.canRequestAds {
                BannerRepresentable()
            } else {
                Color.clear
            }
        }
        .frame(width: 320, height: 50)
    }
}

private struct BannerRepresentable: UIViewRepresentable {
    func makeUIView(context: Context) -> BannerView {
        let banner = AdMobManager.shared.makeBannerView()
        banner.load(Request())
        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {
        if uiView.rootViewController == nil {
            uiView.rootViewController = UIApplication.shared.topViewController
        }
    }
}
