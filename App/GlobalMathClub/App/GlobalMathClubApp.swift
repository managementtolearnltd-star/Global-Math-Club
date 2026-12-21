import SwiftUI

@main
struct GlobalMathClubApp: App {
    @State private var appState = AppState()
    @State private var store = StoreManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .environment(store)
                .task { await store.load() }
        }
    }
}
