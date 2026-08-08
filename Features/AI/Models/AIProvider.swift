import Foundation

protocol AIProvider {

    var name: String { get }

    func send(
        messages: [AIMessage]
    ) async throws -> AIMessage
}
