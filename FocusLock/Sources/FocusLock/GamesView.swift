import SwiftUI

struct GamesView: View {
    @EnvironmentObject private var data: FocusData
    @State private var game: Game = .menu

    enum Game {
        case menu, math, reflex, memory
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("ZIHNINI CALISTIR")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    Text("Mini oyunlar")
                        .font(.system(size: 28, weight: .bold))

                    switch game {
                    case .menu:
                        gameMenu
                    case .math:
                        MathGame(onBack: { game = .menu })
                    case .reflex:
                        ReflexGame(onBack: { game = .menu })
                    case .memory:
                        MemoryGame(onBack: { game = .menu })
                    }
                }
                .padding()
            }
            .navigationTitle("Oyunlar")
        }
    }

    private var gameMenu: some View {
        VStack(spacing: 10) {
            GameRow(icon: "\u{1F9E0}", title: "Matematik", detail: "3 soruyu dogru cevapla . 20 XP") {
                game = .math
            }
            GameRow(icon: "\u{26A1}", title: "Refleks testi", detail: "Hedefe zamaninda dokun . 15 XP") {
                game = .reflex
            }
            GameRow(icon: "\u{1F9E9}", title: "Hafiza", detail: "Renk dizisini hatirla . 15 XP") {
                game = .memory
            }
        }
    }
}

private struct GameRow: View {
    let icon: String
    let title: String
    let detail: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(icon)
                .font(.title2)
                .frame(width: 39, height: 39)
                .background(.purple.opacity(0.18), in: RoundedRectangle(cornerRadius: 13))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.subheadline.bold())
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button("Oyna", action: action).buttonStyle(.bordered)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.08)))
    }
}

private struct MathGame: View {
    @EnvironmentObject private var data: FocusData
    let onBack: () -> Void

    @State private var number = 1
    @State private var first = 5
    @State private var second = 3
    @State private var options: [Int] = []
    @State private var message = ""
    @State private var completed = false
    @State private var rewardClaimed = false

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Button("Geri", action: onBack)
                Spacer()
                Text("SORU \(number)/3").font(.caption.bold()).foregroundStyle(.secondary)
            }

            if completed {
                Text("Harika! \u{1F389}")
                    .font(.title.bold())
                Text("3 soruyu tamamladin.")
                    .foregroundStyle(.secondary)
                if rewardClaimed {
                    Text("20 XP kazanildi").foregroundStyle(.cyan)
                } else {
                    Button("20 XP kazan") {
                        data.reward(20)
                        rewardClaimed = true
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                Text("\(first) + \(second) = ?")
                    .font(.system(size: 35, weight: .heavy))

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 9) {
                    ForEach(options, id: \.self) { option in
                        Button("\(option)") {
                            if option == first + second {
                                if number == 3 {
                                    completed = true
                                } else {
                                    number += 1
                                    generateQuestion()
                                }
                                message = ""
                            } else {
                                message = "Tekrar dene \u{1F642}"
                            }
                        }
                        .font(.headline)
                        .frame(height: 52)
                        .background(Color(.secondarySystemFill), in: RoundedRectangle(cornerRadius: 13))
                    }
                }
                Text(message).foregroundStyle(.cyan).frame(height: 22)
            }
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.08)))
        .onAppear(perform: generateQuestion)
    }

    private func generateQuestion() {
        first = Int.random(in: 3...14)
        second = Int.random(in: 2...13)
        let answer = first + second
        options = ([answer, answer + 2, answer - 1, answer + 3]).shuffled()
    }
}

private struct ReflexGame: View {
    @EnvironmentObject private var data: FocusData
    let onBack: () -> Void

    @State private var started = false
    @State private var targetVisible = false
    @State private var startTime = Date()
    @State private var reaction = ""
    @State private var rewardClaimed = false

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Button("Geri", action: onBack)
                Spacer()
            }
            Text("Refleks testi").font(.title2.bold())
            Text("Hazir oldugunda basla. Hedef gordugunde olabildigince hizli dokun.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if targetVisible {
                Button("DOKUN!") {
                    let milliseconds = Int(Date().timeIntervalSince(startTime) * 1000)
                    reaction = "Tepki suren: \(milliseconds) ms"
                    targetVisible = false
                    started = false
                }
                .font(.title2.bold())
                .frame(maxWidth: .infinity)
                .frame(height: 90)
                .background(.green, in: RoundedRectangle(cornerRadius: 16))
            } else {
                Button(started ? "Bekle..." : (reaction.isEmpty ? "Basla" : "Tekrar dene")) {
                    if started { return }
                    reaction = "Bekle..."
                    started = true
                    targetVisible = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(Int.random(in: 1000...3500))) {
                        startTime = Date()
                        targetVisible = true
                        reaction = ""
                        started = false
                    }
                }
                .disabled(started)
                .frame(maxWidth: .infinity)
                .buttonStyle(.borderedProminent)
            }

            Text(reaction).foregroundStyle(.cyan).frame(height: 22)

            if !reaction.isEmpty && reaction != "Bekle..." && !targetVisible {
                if rewardClaimed {
                    Text("15 XP kazanildi").foregroundStyle(.cyan)
                } else {
                    Button("15 XP kazan") {
                        data.reward(15)
                        rewardClaimed = true
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.08)))
    }
}

private struct MemoryGame: View {
    @EnvironmentObject private var data: FocusData
    let onBack: () -> Void

    private let colors = ["\u{1F7EA}", "\u{1F7E2}", "\u{1F7E1}", "\u{1F535}"]
    @State private var sequence: [String] = []
    @State private var input: [String] = []
    @State private var visible = false
    @State private var acceptingInput = false
    @State private var message = ""
    @State private var rewardClaimed = false

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Button("Geri", action: onBack)
                Spacer()
            }
            Text("Hafiza testi").font(.title2.bold())
            Text("Deseni aklinda tut")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(visible ? sequence.joined(separator: " ") : "")
                .font(.system(size: 28))
                .frame(height: 42)

            if !acceptingInput && sequence.isEmpty {
                Button("Goster") {
                    startRound()
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.borderedProminent)
            }

            if acceptingInput {
                Text("Simdi ayni sirayla sec.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 9) {
                    ForEach(colors, id: \.self) { color in
                        Button(color) {
                            pick(color)
                        }
                        .font(.title)
                        .frame(height: 52)
                        .background(Color(.secondarySystemFill), in: RoundedRectangle(cornerRadius: 13))
                    }
                }
            }

            if !message.isEmpty {
                Text(message).foregroundStyle(.cyan)
            }

            if message == "Dogru sıra!" {
                if rewardClaimed {
                    Text("15 XP kazanildi").foregroundStyle(.cyan)
                } else {
                    Button("15 XP kazan") {
                        data.reward(15)
                        rewardClaimed = true
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.08)))
    }

    private func startRound() {
        sequence = (0..<4).map { _ in colors.randomElement()! }
        input = []
        message = ""
        rewardClaimed = false
        acceptingInput = false
        visible = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            visible = false
            acceptingInput = true
        }
    }

    private func pick(_ color: String) {
        input.append(color)
        if color != sequence[input.count - 1] {
            message = "Olmadi, tekrar deneyebilirsin."
            input = []
            return
        }
        if input.count == sequence.count {
            acceptingInput = false
            message = "Dogru sıra!"
        }
    }
}
