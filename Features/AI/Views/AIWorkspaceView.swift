import SwiftUI
import Combine

struct AIWorkspaceView: View {

    @StateObject
    private var chat = AIChatViewModel()

    var body: some View {

        VStack(spacing: 0) {

            if chat.messages.isEmpty {

                welcomeView

            } else {

                chatView
            }

            Divider()
                .overlay(Color.white.opacity(0.08))

            promptBar
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background(Color.clear)
    }
    private var welcomeView: some View {

        VStack(spacing: 22) {

            Spacer()

            Image(systemName: "sparkles")
                .font(.system(size: 42))
                .foregroundStyle(.white.opacity(0.9))

            VStack(spacing: 8) {

                Text("Smart AI")
                    .font(.system(size: 28, weight: .bold))

                Text("Your intelligent desktop companion")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }

            suggestionButtons

            Spacer()
        }
    }
    private var suggestionButtons: some View {

        HStack(spacing: 12) {

            suggestion("Explain")

            suggestion("Code")

            suggestion("Summarize")

            suggestion("Brainstorm")
        }
    }
    private func suggestion(
        _ title: String
    ) -> some View {

        Button {

            chat.prompt = title + " "

        } label: {

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.06))
                )
        }
        .buttonStyle(.plain)
    }
    private var promptBar: some View {

        HStack(spacing: 12) {

            TextField(
                "Ask anything...",
                text: $chat.prompt,
                axis: .vertical
            )
            .textFieldStyle(.plain)

            Button {

                Task {

                    await chat.sendMessage()
                }

            } label: {

                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 26))
            }
            .buttonStyle(.plain)
        }
        .padding(18)
    }
    private var chatView: some View {

        ScrollView {

            LazyVStack(
                alignment: .leading,
                spacing: 14
            ) {

                ForEach(chat.messages) { message in

                    ChatBubble(
                        message: message
                    )
                }

                if chat.isThinking {

                    ProgressView()
                        .padding(.top, 8)
                }
            }
            .padding(18)
        }
    }
}
