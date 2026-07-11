import SwiftUI

struct AIWorkspaceView: View {

    @ObservedObject var navigation: NavigationState

    @State private var prompt = ""
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(spacing: 14) {

            header

            conversationArea

            searchBar
        }
        .padding(.horizontal, IslandLayout.homeHorizontalPadding)
        .padding(.top, IslandLayout.homeTopPadding)
        .padding(.bottom, IslandLayout.workspaceReservedHeight)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            focusSearchIfNeeded()
        }
        .onChange(of: navigation.shouldFocusAISearch) { _, _ in
            focusSearchIfNeeded()
        }
    }

    private var header: some View {
        HStack(spacing: 12) {

            ZStack {
                RoundedRectangle(
                    cornerRadius: 12,
                    style: .continuous
                )
                .fill(SmartIslandTheme.ai.opacity(0.14))

                Image(systemName: "sparkles")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(SmartIslandTheme.ai)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 3) {
                Text("AI Chat")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.92))

                Text("Ask, search, or run a command")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.38))
            }

            Spacer()
        }
    }

    private var conversationArea: some View {
        VStack(spacing: 10) {
            Spacer()

            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 28))
                .foregroundStyle(SmartIslandTheme.ai.opacity(0.65))

            Text("Start a new conversation")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.6))

            Text("Ask SmartIsland anything")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.32))

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(
                cornerRadius: 22,
                style: .continuous
            )
            .fill(Color.white.opacity(0.032))
        }
        .overlay {
            RoundedRectangle(
                cornerRadius: 22,
                style: .continuous
            )
            .stroke(
                Color.white.opacity(0.065),
                lineWidth: 0.7
            )
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {

            Image(systemName: "magnifyingglass")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(SmartIslandTheme.ai)

            TextField(
                "Ask SmartIsland…",
                text: $prompt
            )
            .textFieldStyle(.plain)
            .font(.system(size: 12))
            .foregroundStyle(.white)
            .focused($isSearchFocused)
            .onSubmit {
                submitPrompt()
            }

            Button {
                submitPrompt()
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(
                        prompt.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                        ? Color.white.opacity(0.24)
                        : Color.white
                    )
                    .frame(width: 30, height: 30)
                    .background {
                        Circle()
                            .fill(
                                prompt.trimmingCharacters(
                                    in: .whitespacesAndNewlines
                                ).isEmpty
                                ? Color.white.opacity(0.05)
                                : SmartIslandTheme.ai.opacity(0.35)
                            )
                    }
            }
            .buttonStyle(.plain)
            .disabled(
                prompt.trimmingCharacters(
                    in: .whitespacesAndNewlines
                ).isEmpty
            )
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background {
            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .fill(Color.white.opacity(0.045))
        }
        .overlay {
            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .stroke(
                isSearchFocused
                ? SmartIslandTheme.ai.opacity(0.45)
                : Color.white.opacity(0.07),
                lineWidth: 0.8
            )
        }
    }

    private func focusSearchIfNeeded() {
        guard navigation.shouldFocusAISearch else {
            return
        }

        DispatchQueue.main.async {
            isSearchFocused = true
            navigation.consumeAISearchFocus()
        }
    }

    private func submitPrompt() {
        let cleanedPrompt = prompt.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanedPrompt.isEmpty else {
            return
        }

        print("AI PROMPT:", cleanedPrompt)
        prompt = ""
    }
}
