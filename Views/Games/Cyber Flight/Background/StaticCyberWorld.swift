import SwiftUI

struct StaticCyberWorld: View, Equatable {

    static func == (
        lhs: StaticCyberWorld,
        rhs: StaticCyberWorld
    ) -> Bool {

        true
    }

    var body: some View {

        CyberWorld()
            .drawingGroup()
    }
}
