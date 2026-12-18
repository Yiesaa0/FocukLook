import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var data: FocusData
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Ana sayfa", systemImage: "house.fill")
                }
                .tag(0)

            GamesView()
                .tabItem {
                    Label("Oyunlar", systemImage: "gamecontroller.fill")
                }
                .tag(1)

            AppsView()
                .tabItem {
                    Label("Uygulamalar", systemImage: "square.grid.2x2")
                }
                .tag(2)

            StatsView()
                .tabItem {
                    Label("Istatistik", systemImage: "chart.bar.fill")
                }
                .tag(3)
        }
        .tint(.purple)
    }
}

private struct HomeView: View {
    @EnvironmentObject private var data: FocusData
    @Binding var selectedTab: Int

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("BUGUN KENDIN ICIN")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        Text("Odaklanmaya hazir misin?")
                            .font(.system(size: 28, weight: .bold))
                    }

                    journeyCard
                    statsRow
                    sectionHeader("Hizli gorevler", "Tum oyunlar") {
                        selectedTab = 1
                    }
                    quickActions

                    sectionHeader("Odak listem", "Duzenle") {
                        selectedTab = 2
                    }
                    focusList
                }
                .padding(.horizontal)
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
            .navigationTitle("FocusLock")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Circle()
                        .fill(.purple.opacity(0.25))
                        .frame(width: 40, height: 40)
                        .overlay(Text("F").bold().foregroundStyle(.purple))
                }
            }
        }
    }

    private var journeyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("ODAK YOLCULUGUN")
                    .font(.caption.bold())
                    .foregroundStyle(.purple.opacity(0.9))
                Spacer()
                Text("SEVIYE \(data.level)")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(.white.opacity(0.08), in: Capsule())
            }
            Text("\(data.xp) XP")
                .font(.system(size: 34, weight: .heavy))
            Text("Her kucuk karar, daha guclu bir aliskanlik.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ProgressView(value: data.levelProgress, total: 100)
                .tint(.cyan)

            HStack {
                Text("\(Int(data.levelProgress)) / 100 XP")
                Spacer()
                Text("Sonraki seviye: \(data.level * 100) XP")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color(red: 0.18, green: 0.16, blue: 0.30), Color(red: 0.10, green: 0.11, blue: 0.18)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(.purple.opacity(0.35))
        )
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            StatCell(title: "Bugunku gorev", value: "\(data.tasks)")
            StatCell(title: "Basarili karar", value: "\(data.wins)")
            StatCell(title: "Seri", value: "\(data.streak) \u{1F525}")
        }
    }

    private func sectionHeader(_ title: String, _ action: String, _ actionHandler: @escaping () -> Void) -> some View {
        HStack {
            Text(title).font(.headline)
            Spacer()
            Button(action, action: actionHandler)
                .font(.caption.bold())
                .foregroundStyle(.purple)
        }
    }

    private var quickActions: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 11) {
            QuickAction(icon: "\u{1F9E0}", title: "Matematik", subtitle: "Hizli dusun, XP kazan") {
                selectedTab = 1
            }
            QuickAction(icon: "\u{26A1}", title: "Refleks testi", subtitle: "Dikkatini olc") {
                selectedTab = 1
            }
            QuickAction(icon: "\u{1F9E9}", title: "Hafiza", subtitle: "Deseni aklinda tut") {
                selectedTab = 1
            }
            QuickAction(icon: "\u{1F512}", title: "Uygulamalarim", subtitle: "Odak listesini duzenle") {
                selectedTab = 2
            }
        }
    }

    private var focusList: some View {
        let selected = availableApps.filter { data.selectedApps.contains($0.id) }

        return VStack {
            if selected.isEmpty {
                Text("Henuz uygulama secmedin.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            } else {
                ForEach(selected) { app in
                    HStack(spacing: 12) {
                        AppIcon(app.icon)
                        VStack(alignment: .leading) {
                            Text(app.name).font(.subheadline.bold())
                            Text("Odak listende").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Circle().fill(.green).frame(width: 8, height: 8)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
            }
        }
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.08)))
    }
}

private struct StatCell: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title3.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.08)))
    }
}

private struct QuickAction: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Text(icon)
                    .font(.title2)
                    .frame(width: 39, height: 39)
                    .background(.purple.opacity(0.18), in: RoundedRectangle(cornerRadius: 13))
                Text(title).font(.subheadline.bold())
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
            .padding(15)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 19))
            .overlay(RoundedRectangle(cornerRadius: 19).stroke(.white.opacity(0.08)))
        }
        .buttonStyle(.plain)
    }
}

private struct AppIcon: View {
    let icon: String

    init(_ icon: String) {
        self.icon = icon
    }

    var body: some View {
        Text(icon)
            .font(.title3)
            .frame(width: 38, height: 38)
            .background(Color(.secondarySystemFill), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct AppsView: View {
    @EnvironmentObject private var data: FocusData

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("KENDI KURALLARIN")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    Text("Odak listem")
                        .font(.system(size: 28, weight: .bold))
                    Text("Dikkatini dagitan uygulamalari sec. iOS surumunda Secilenler FocusLock icindeki odak listene kaydedilir.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    VStack(spacing: 0) {
                        ForEach(availableApps) { app in
                            HStack(spacing: 12) {
                                AppIcon(app.icon)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(app.name).font(.subheadline.bold())
                                    Text("Odak listene ekle").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Toggle("", isOn: Binding(
                                    get: { data.selectedApps.contains(app.id) },
                                    set: { _ in data.toggleApp(app.id) }
                                ))
                                .labelsHidden()
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 10)
                        }
                    }
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.08)))
                }
                .padding()
            }
            .navigationTitle("Odak")
        }
    }
}

private struct StatsView: View {
    @EnvironmentObject private var data: FocusData
    @State private var showingReset = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("ILERLEMEN")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    Text("Istatistikler")
                        .font(.system(size: 28, weight: .bold))

                    HStack(spacing: 10) {
                        StatCell(title: "Toplam XP", value: "\(data.xp)")
                        StatCell(title: "Tamamlanan gorev", value: "\(data.tasks)")
                        StatCell(title: "Basari orani", value: data.tasks == 0 ? "-" : "\(Int(data.successRate))%")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Bugunku hedef").font(.headline)
                        Text("Her gun en az bir mini oyun tamamla. Kucuk ama duzenli admlar, buyuk degisimlerin baslangicidir.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))

                    Button("Ilerlemeyi sifirla", role: .destructive) {
                        showingReset = true
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            }
            .navigationTitle("Istatistik")
            .confirmationDialog("Tum ilerleme silinsin mi?", isPresented: $showingReset, titleVisibility: .visible) {
                Button("Sifirla", role: .destructive) {
                    data.reset()
                }
            }
        }
    }
}
