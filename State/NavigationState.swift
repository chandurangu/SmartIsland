import SwiftUI
import Combine

// MARK: - Complete Window Pages

enum WorkspacePage: String, CaseIterable, Identifiable {

    case home
    case ai
    case planner
    case dropZone
    case controlDeck
    case timeline

    var id: String {
        rawValue
    }

    var title: String {
        switch self {

        case .home:
            return "Home"

        case .ai:
            return "AI"

        case .planner:
            return "Planner"

        case .dropZone:
            return "DropZone"

        case .controlDeck:
            return "Control Deck"

        case .timeline:
            return "Timeline"
        }
    }

    var icon: String {
        switch self {

        case .home:
            return "house.fill"

        case .ai:
            return "sparkles"
        case .planner:
            return "calendar.badge.clock"

        case .dropZone:
            return "tray.and.arrow.down.fill"

        case .controlDeck:
            return "slider.horizontal.3"

        case .timeline:
            return "clock.arrow.circlepath"
        }
    }
}

// MARK: - Home Page Tools

enum HomeTool: String, CaseIterable, Identifiable {

    case media
    case webcam
    case calculator
    case pomodoro
    case games
    case meeting
    case coder

    var id: String {
        rawValue
    }

    var title: String {
        switch self {

        case .media:
            return "Media"

        case .webcam:
            return "Webcam"

        case .calculator:
            return "Calculator"

        case .pomodoro:
            return "Pomodoro"

        case .games:
            return "Games"

        case .meeting:
            return "Meeting"

        case .coder:
            return "Coder Mode"
        }
    }

    var icon: String {
        switch self {

        case .media:
            return "music.note"

        case .webcam:
            return "video.fill"

        case .calculator:
            return "plus.forwardslash.minus"

        case .pomodoro:
            return "timer"

        case .games:
            return "gamecontroller.fill"

        case .meeting:
            return "person.2.fill"

        case .coder:
            return "chevron.left.forwardslash.chevron.right"
        }
    }
}

// MARK: - Navigation State

import SwiftUI
import Combine

final class NavigationState: ObservableObject {

    // MARK: - Whole Window Pages

    @Published private(set) var openWorkspacePages: [WorkspacePage] = [
        .home
    ]

    @Published var selectedPage: WorkspacePage = .home

    @Published private(set) var workspaceDirection: Int = 1

    // MARK: - Media Card Slides

    @Published private(set) var openHomeTools: [HomeTool] = [
        .media
    ]

    @Published var selectedHomeTool: HomeTool = .media

    @Published private(set) var homeToolDirection: Int = 1
    
    @Published var shouldFocusAISearch = false

    // MARK: - Open / Toggle Media Tool

    func openHomeTool(_ tool: HomeTool) {

        // Media is permanent.
        if tool == .media {
            selectHomeTool(.media)
            return
        }

        // Tool already exists.
        if openHomeTools.contains(tool) {

            // Pressing the currently visible tool closes it.
            if selectedHomeTool == tool {
                closeHomeTool(tool)
            } else {
                selectHomeTool(tool)
            }

            return
        }

        // Open a new temporary tool.
        openHomeTools.append(tool)
        homeToolDirection = 1
        selectedHomeTool = tool
    }

    // MARK: - Select Media Tool

    func selectHomeTool(_ tool: HomeTool) {

        guard openHomeTools.contains(tool) else {
            return
        }

        let oldIndex =
            openHomeTools.firstIndex(
                of: selectedHomeTool
            ) ?? 0

        let newIndex =
            openHomeTools.firstIndex(
                of: tool
            ) ?? 0

        homeToolDirection =
            newIndex >= oldIndex ? 1 : -1

        selectedHomeTool = tool
    }

    // MARK: - Close Media Tool

    func closeHomeTool(_ tool: HomeTool) {

        // Media cannot be removed.
        guard tool != .media else {
            return
        }

        guard let closingIndex =
                openHomeTools.firstIndex(of: tool)
        else {
            return
        }

        let wasSelected =
            selectedHomeTool == tool

        openHomeTools.remove(at: closingIndex)

        guard wasSelected else {
            return
        }

        let replacementIndex =
            min(
                closingIndex,
                openHomeTools.count - 1
            )

        homeToolDirection = -1
        selectedHomeTool =
            openHomeTools[replacementIndex]
    }

    // MARK: - Open / Toggle Workspace Page

    func openPage(_ page: WorkspacePage) {

        // Home is permanent.
        if page == .home {
            selectPage(.home)
            return
        }

        // Page already exists.
        if openWorkspacePages.contains(page) {

            // Pressing the currently visible page closes it.
            if selectedPage == page {
                closePage(page)
            } else {
                selectPage(page)
            }

            return
        }

        // Open a new temporary workspace page.
        openWorkspacePages.append(page)
        workspaceDirection = 1
        selectedPage = page
    }

    // MARK: - Select Workspace Page

    func selectPage(_ page: WorkspacePage) {

        guard openWorkspacePages.contains(page) else {
            return
        }

        let oldIndex =
            openWorkspacePages.firstIndex(
                of: selectedPage
            ) ?? 0

        let newIndex =
            openWorkspacePages.firstIndex(
                of: page
            ) ?? 0

        workspaceDirection =
            newIndex >= oldIndex ? 1 : -1

        selectedPage = page
    }

    // MARK: - Close Workspace Page

    func closePage(_ page: WorkspacePage) {

        // Home cannot be removed.
        guard page != .home else {
            return
        }

        guard let closingIndex =
                openWorkspacePages.firstIndex(of: page)
        else {
            return
        }

        let wasSelected =
            selectedPage == page

        openWorkspacePages.remove(at: closingIndex)

        guard wasSelected else {
            return
        }

        let replacementIndex =
            min(
                closingIndex,
                openWorkspacePages.count - 1
            )

        workspaceDirection = -1
        selectedPage =
            openWorkspacePages[replacementIndex]
    }

    // MARK: - Home

    func returnHome() {
        selectPage(.home)
    }
    func openAIFromTopBar() {
        openPage(.ai)
        shouldFocusAISearch = true
    }
    func consumeAISearchFocus() {
        shouldFocusAISearch = false
    }
}
