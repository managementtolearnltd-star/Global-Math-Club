import SwiftUI

struct RootView: View {
    /// `-gmcStartTab <n>` on launch opens a given tab (used by the screenshot script).
    @State private var selectedTab = UserDefaults.standard.integer(forKey: "gmcStartTab")

    var body: some View {
        TabView(selection: $selectedTab) {
            GlobalMethodsView()
                .tabItem { Label("Methods", systemImage: "globe") }
                .tag(0)
            FractionsView()
                .tabItem { Label("Fractions", systemImage: "chart.bar.fill") }
                .tag(1)
            RelaysView()
                .tabItem { Label("Relays", systemImage: "flag.checkered") }
                .tag(2)
            GrownUpsOnly {
                TeacherDashboardView()
            }
            .tabItem { Label("Teacher", systemImage: "person.3.fill") }
            .tag(3)
            GrownUpsOnly {
                SettingsView()
            }
            .tabItem { Label("Settings", systemImage: "gearshape.fill") }
            .tag(4)
        }
        .tint(.gmcAmber)
        .preferredColorScheme(.dark)
    }
}
