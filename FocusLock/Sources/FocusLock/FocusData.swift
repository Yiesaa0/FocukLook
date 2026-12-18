import Foundation
import SwiftUI

struct FocusApp: Identifiable {
    let id: String
    let name: String
    let icon: String
}

let availableApps = [
    FocusApp(id: "instagram", name: "Instagram", icon: "📸"),
    FocusApp(id: "tiktok", name: "TikTok", icon: "🎵"),
    FocusApp(id: "youtube", name: "YouTube", icon: "▶️"),
    FocusApp(id: "x", name: "X", icon: "𝕏"),
    FocusApp(id: "reddit", name: "Reddit", icon: "👽"),
    FocusApp(id: "safari", name: "Safari", icon: "🧭"),
    FocusApp(id: "games", name: "Oyunlar", icon: "🎮")
]

final class FocusData: ObservableObject {
    @Published var xp: Int
    @Published var tasks: Int
    @Published var wins: Int
    @Published var streak: Int
    @Published var selectedApps: Set<String>
    @Published var lastRewardDate: String

    private let storageKey = "focuslock-native-data"

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode(SavedData.self, from: data) {
            xp = saved.xp
            tasks = saved.tasks
            wins = saved.wins
            streak = saved.streak
            selectedApps = Set(saved.selectedApps)
            lastRewardDate = saved.lastRewardDate
        } else {
            xp = 0
            tasks = 0
            wins = 0
            streak = 0
            selectedApps = []
            lastRewardDate = ""
        }
    }

    var level: Int { xp / 100 + 1 }
    var levelProgress: Double { Double(xp % 100) }
    var successRate: Double {
        guard tasks > 0 else { return 0 }
        return Double(wins) / Double(tasks) * 100
    }

    func toggleApp(_ id: String) {
        if selectedApps.contains(id) {
            selectedApps.remove(id)
        } else {
            selectedApps.insert(id)
        }
        save()
    }

    func reward(_ amount: Int) {
        xp += amount
        tasks += 1
        wins += 1

        let today = DateFormatter.localizedString(
            from: Date(),
            dateStyle: .short,
            timeStyle: .none
        )
        if lastRewardDate != today {
            streak += 1
            lastRewardDate = today
        }
        save()
    }

    func reset() {
        xp = 0
        tasks = 0
        wins = 0
        streak = 0
        selectedApps = []
        lastRewardDate = ""
        save()
    }

    private func save() {
        let saved = SavedData(
            xp: xp,
            tasks: tasks,
            wins: wins,
            streak: streak,
            selectedApps: Array(selectedApps),
            lastRewardDate: lastRewardDate
        )
        if let data = try? JSONEncoder().encode(saved) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}

private struct SavedData: Codable {
    let xp: Int
    let tasks: Int
    let wins: Int
    let streak: Int
    let selectedApps: [String]
    let lastRewardDate: String
}
