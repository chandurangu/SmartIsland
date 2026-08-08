import Foundation
import Combine

@MainActor
final class AIChatViewModel: ObservableObject {

    @Published
    var messages: [AIMessage] = []

    @Published
    var prompt = ""

    @Published
    var isThinking = false

    private let service = AIService.shared

    func sendMessage() async {

        let text = prompt.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !text.isEmpty else {
            return
        }

        let userMessage = AIMessage(
            role: .user,
            text: text
        )

        messages.append(userMessage)

        prompt = ""

        isThinking = true

        do {

            let reply = try await service.send(
                messages: messages
            )

            messages.append(reply)

        } catch {

            messages.append(
                AIMessage(
                    role: .assistant,
                    text: "Something went wrong."
                )
            )
        }

        isThinking = false
    }
}
