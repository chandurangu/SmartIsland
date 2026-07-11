import SwiftUI

struct MacPageDots<Item>: View
where Item: Identifiable & Equatable {

    let items: [Item]
    let selectedItem: Item

    let selectItem: (Item) -> Void
    let closeItem: (Item) -> Void
    let canClose: (Item) -> Bool

    @State private var hoveredItemID: Item.ID?

    var body: some View {
        HStack(spacing: 7) {
            ForEach(items) { item in
                dot(for: item)
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 18)
    }

    private func dot(for item: Item) -> some View {
        let isSelected = selectedItem == item
        let isHovered = hoveredItemID == item.id

        return Button {
            selectItem(item)
        } label: {
            Capsule(style: .continuous)
                .fill(
                    isSelected
                    ? Color.white.opacity(0.86)
                    : Color.white.opacity(
                        isHovered ? 0.42 : 0.20
                    )
                )
                .frame(
                    width: isSelected ? 18 : 5,
                    height: 5
                )
                .contentShape(
                    Rectangle()
                        .inset(by: -5)
                )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.14)) {
                hoveredItemID = hovering ? item.id : nil
            }
        }
        .contextMenu {
            if canClose(item) {
                Button("Close Slide") {
                    closeItem(item)
                }
            }
        }
        .animation(
            .spring(
                response: 0.28,
                dampingFraction: 0.84
            ),
            value: isSelected
        )
    }
}
