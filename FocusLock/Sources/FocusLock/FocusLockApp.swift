import SwiftUI

@main
struct FocusLockApp: App {
    @StateObject private var data = FocusData()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(data)
                .preferredColorScheme(.dark)
        }
    }
}
