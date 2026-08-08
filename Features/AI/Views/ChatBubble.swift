import SwiftUI

struct ChatBubble: View {

    let message: AIMessage

    var body: some View {

        HStack {

            if message.role == .assistant {

                assistantBubble

                Spacer(minLength: 60)

            } else {

                Spacer(minLength: 60)

                userBubble
            }
        }
    }

    private var assistantBubble: some View {

        VStack(
            alignment: .leading,
            spacing: 8
        ) {

            HStack(spacing: 6) {

                Image(systemName: "sparkles")
                    .font(.system(size: 11))

                Text("Smart AI")
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(.white.opacity(0.55))

            Text(message.text)
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.92))
                .textSelection(.enabled)
        }
        .padding(14)
        .background {

            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.055))
        }
    }

    private var userBubble: some View {

        Text(message.text)
            .font(.system(size: 14))
            .foregroundStyle(.white)
            .padding(14)
            .background {

                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.12))
            }
    }
}
