import SwiftUI
import UIKit

struct VibeDeck: Identifiable {
    let id: String
    let title: String
    let emoji: String
    let isProOnly: Bool
    let prompts: [String]
}

struct ContentView: View {
    @ObservedObject var store: StoreManager
    @AppStorage("vibecheck_mood") private var todayMood: String = "Vibing"
    @State private var selectedDeckID: String = "daily"
    @State private var cardIndex: Int = 0
    @State private var showPaywall = false

    private let decks: [VibeDeck] = [
        VibeDeck(id: "daily", title: "Daily Check-In", emoji: "✨", isProOnly: false, prompts: [
            "What drained your energy today vs what gave you energy?",
            "Rate your stress from 1 to 10—what would drop it by 2 points?",
            "One small win today you haven't celebrated yet?",
            "What's something you're overthinking right now?",
            "If tomorrow was a free day, what's the first thing we'd do?"
        ]),
        VibeDeck(id: "deep", title: "Deep Talks", emoji: "🌙", isProOnly: true, prompts: [
            "What belief about yourself did you outgrow this year?",
            "When do you feel most understood by me?",
            "What's a fear you rarely say out loud?",
            "What memory of us still makes you smile randomly?"
        ]),
        VibeDeck(id: "spicy", title: "Date Night", emoji: "🔥", isProOnly: true, prompts: [
            "What's something bold you've wanted to try together?",
            "Describe our ideal weekend with zero phones.",
            "What instantly puts you in a good mood around me?",
            "Give a 10-second unfiltered compliment right now."
        ]),
        VibeDeck(id: "chaos", title: "Party Chaos", emoji: "⚡️", isProOnly: true, prompts: [
            "Show the last photo in your camera roll or take a dare.",
            "Who in this room would survive longest in a zombie apocalypse?",
            "Read your last sent text out loud with zero context.",
            "Everyone votes: who is most likely to text their ex?"
        ])
    ]

    private var currentDeck: VibeDeck {
        decks.first(where: { $0.id == selectedDeckID }) ?? decks[0]
    }

    private var currentPrompt: String {
        let list = currentDeck.prompts
        guard !list.isEmpty else { return "" }
        return list[cardIndex % list.count]
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Deck Picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(decks) { deck in
                            Button {
                                if deck.isProOnly && !store.isPro {
                                    showPaywall = true
                                } else {
                                    selectedDeckID = deck.id
                                    cardIndex = 0
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Text(deck.emoji)
                                    Text(deck.title)
                                        .font(.subheadline.bold())
                                    if deck.isProOnly && !store.isPro {
                                        Image(systemName: "lock.fill")
                                            .font(.caption2)
                                    }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(selectedDeckID == deck.id ? Color.purple : Color(.secondarySystemBackground), in: Capsule())
                                .foregroundStyle(.white)
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // Vibe Card
                ZStack {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(
                                colors: [Color.purple.opacity(0.85), Color.indigo.opacity(0.9)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: .purple.opacity(0.35), radius: 20, y: 10)

                    VStack(spacing: 18) {
                        Text(currentDeck.emoji)
                            .font(.system(size: 48))
                        Text(currentDeck.title.uppercased())
                            .font(.caption.bold())
                            .tracking(2)
                            .foregroundStyle(.white.opacity(0.75))
                        Text(currentPrompt)
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 24)
                        Text("Card \((cardIndex % currentDeck.prompts.count) + 1) of \(currentDeck.prompts.count)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    .padding()
                }
                .frame(height: 360)
                .padding(.horizontal)
                .onTapGesture {
                    nextCard()
                }

                Button {
                    nextCard()
                } label: {
                    Label("Next Card", systemImage: "arrow.right.circle.fill")
                        .font(.headline.bold())
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple, in: RoundedRectangle(cornerRadius: 16))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal)

                // Quick Mood Log
                HStack {
                    Text("Today's Vibe:")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    ForEach(["Chill", "Vibing", "Hype", "Tired"], id: \.self) { mood in
                        Button(mood) {
                            todayMood = mood
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(todayMood == mood ? Color.purple.opacity(0.3) : Color(.secondarySystemBackground), in: Capsule())
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top)
            .navigationTitle("VibeCheck")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showPaywall = true
                    } label: {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(.yellow)
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(store: store)
            }
        }
    }

    private func nextCard() {
        cardIndex += 1
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}
