import Foundation
import Combine

@MainActor
final class AIService: ObservableObject {

    static let shared = AIService()

    private var provider: AIProvider

    private init() {

        self.provider = MockAIProvider()
    }

    func send(
        messages: [AIMessage]
    ) async throws -> AIMessage {

        try await provider.send(
            messages: messages
        )
    }

    func setProvider(
        _ provider: AIProvider
    ) {

        self.provider = provider
    }
}
