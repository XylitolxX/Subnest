import SwiftUI

@main
struct SubnestApp: App {
    @StateObject private var store = Store()
    @AppStorage("appearance") private var appearance: String = "system"
    @State private var showLaunch: Bool = true

    private var colorScheme: ColorScheme? {
        switch appearance {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .environmentObject(store)

                if showLaunch {
                    LaunchView {
                        showLaunch = false
                    }
                    .zIndex(1)
                }
            }
            .preferredColorScheme(colorScheme)
        }
    }
}
