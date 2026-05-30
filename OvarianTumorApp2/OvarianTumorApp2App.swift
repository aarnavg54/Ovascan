import SwiftUI

@main
struct OvarianTumorApp2App: App {

    @StateObject private var vm = SegmentationViewModel()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView() // HomeView is now the first screen
                    .environmentObject(vm)
            }
        }
    }
}
