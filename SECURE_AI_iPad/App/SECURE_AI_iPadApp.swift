import SwiftUI

@main
struct SECURE_AI_iPadApp: App {
    @StateObject private var browserStore = EmbeddedBrowserStore()
    @StateObject private var automation = AutomationController()
    @StateObject private var licenseService = LicenseService()

    var body: some Scene {
        WindowGroup {
            MainWorkspaceView()
                .environmentObject(browserStore)
                .environmentObject(automation)
                .environmentObject(licenseService)
                .preferredColorScheme(.dark)
        }
    }
}
