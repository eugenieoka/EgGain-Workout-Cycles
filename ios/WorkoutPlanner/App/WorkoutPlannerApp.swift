import SwiftUI

@main
struct WorkoutPlannerApp: App {
    @State private var container = AppContainer.live()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(container)
        }
    }
}

#Preview {
    let dataDir = Bundle.main.resourceURL!
        .appendingPathComponent("data", isDirectory: true)
        .path
    let client = try! WorkoutClient(databasePath: ":memory:", dataDir: dataDir)
    return RootView()
        .environment(AppContainer.make(client: client))
}
