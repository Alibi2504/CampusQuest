import SwiftUI

@main
struct CampusQuestApp: App {
    private let snapshot: DashboardSnapshot

    init() {
        self.snapshot = CampusQuestRunner.runAllOnce()
    }

    var body: some Scene {
        WindowGroup {
            ContentView(snapshot: snapshot)
        }
    }
}
