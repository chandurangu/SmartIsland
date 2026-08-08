import Foundation

struct MockAIProvider: AIProvider {

    var name: String {

        "Mock"
    }

    func send(
        messages: [AIMessage]
    ) async throws -> AIMessage {

        try await Task.sleep(
            for: .seconds(1)
        )

        let prompt = messages.last?.text ?? ""

        return AIMessage(
            role: .assistant,
            text: """
Mock AI Response

You said:

\(prompt)

This is a temporary response from MockAIProvider.

Later this provider will be replaced by OpenAI or Ollama without changing any UI.
"""
        )
    }
}
