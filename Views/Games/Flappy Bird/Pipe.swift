import SwiftUI

struct Pipe: Identifiable {

    let id = UUID()

    var x: CGFloat

    var gapY: CGFloat

    var passed = false

    static let width: CGFloat = 48

    static let gapHeight: CGFloat = 120
}
