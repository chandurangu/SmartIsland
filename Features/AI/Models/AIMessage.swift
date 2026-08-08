import Foundation

struct AIMessage: Identifiable, Hashable {

    let id = UUID()

    let role: Role

    var text: String

    let date = Date()

    enum Role {

        case user

        case assistant
    }
}
