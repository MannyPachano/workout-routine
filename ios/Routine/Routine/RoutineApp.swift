import SwiftUI

@main
struct RoutineApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var store: Store
    @AppStorage("tab") private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            WorkoutView()
                .tabItem { Label("Workout", systemImage: "dumbbell.fill") }
                .tag(0)
            GoalsView()
                .tabItem { Label("Goals", systemImage: "checkmark.circle") }
                .tag(1)
        }
        .tint(Theme.accent)
        .onAppear { store.requestNotifications() }
    }
}
