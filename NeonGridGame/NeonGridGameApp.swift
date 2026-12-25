//
//  NeonGridGameApp.swift
//  NeonGrid
//
//  App entry point. Portrait only, dark appearance.
//

import SwiftUI
import UIKit

@main
struct NeonGridApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            NavigationView { MenuView() }
                .navigationViewStyle(.stack)
                .preferredColorScheme(.dark)
                .tint(.cyan)
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // Warm up the audio players so the first tap has no delay.
        _ = SoundManager.shared
        ScreenshotMode.prepareData()
        return true
    }

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        .portrait
    }
}
