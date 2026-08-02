import SwiftUI

struct IslandRootView: View {
    
    @ObservedObject private var visibility: IslandVisibilityState
    @ObservedObject private var navigation: NavigationState
    
    @State private var showExpandedContent = false
    @State private var showTopBar = false
    @State private var showWorkspace = false
    @State private var showNavigation = false
    
    init(state: SmartIslandState) {
        self.visibility = state.visibility
        self.navigation = state.navigation
    }
    
    private var currentCornerRadius: CGFloat {
        
        switch visibility.visibility {
            
        case .hidden:
            return IslandLayout.hiddenHeight / 2
            
        case .compact:
            return IslandLayout.compactHeight / 2
            
        case .expanded:
            return 26
        }
    }
    
    var body: some View {
        
        ZStack {
            
            islandBackground
            
            switch visibility.visibility {
                
            case .hidden:
                EmptyView()
                
            case .compact:
                
                TopBarView(
                    navigation: navigation
                )
                .padding(.horizontal,20)
                
            case .expanded:
                
                if showExpandedContent {
                    
                    expandedContent
                        .transition(
                            .opacity
                                .combined(with: .scale(scale: 0.98))
                        )
                    
                }
            }
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .clipShape(islandShape)
        .overlay {
            
            islandShape
                .stroke(
                    Color.white.opacity(0.045),
                    lineWidth:0.5
                )
        }
        .onChange(of: visibility.visibility) { _, newValue in
            switch newValue {
                
            case .expanded:
                // Set these immediately so the complete rounded view
                // exists before AppKit expands the panel.
                showExpandedContent = true
                showTopBar = true
                showWorkspace = true
                showNavigation = true
                
            case .compact:
                showExpandedContent = false
                showTopBar = false
                showWorkspace = false
                showNavigation = false
                
            case .hidden:
                // Do not tear down the expanded hierarchy immediately.
                // Let the closing window animation finish first.
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(180))
                    
                    guard visibility.visibility == .hidden else {
                        return
                    }
                    
                    showExpandedContent = false
                    showTopBar = false
                    showWorkspace = false
                    showNavigation = false
                }
            }
        }
    }
    
    // MARK: - Expanded Content
    
    private var expandedContent: some View {
        
        VStack(spacing: 0) {
            
            if showTopBar {
                
                TopBarView(
                    navigation: navigation
                )
                .frame(height: IslandLayout.topBarHeight)
                .padding(.horizontal, 20)
                .transition(
                    .move(edge: .top)
                    .combined(with: .opacity)
                )
            }
            
            Rectangle()
                .fill(Color.white.opacity(0.06))
                .frame(height: 0.7)
                .padding(.horizontal, 20)
            
            ZStack(alignment: .bottomLeading) {
                
                Group {
                    if showWorkspace {
                        selectedWorkspacePage
                    }
                }
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
                .clipped()
                .transition(
                    .opacity
                        .combined(with: .move(edge: .bottom))
                )
                
                if showNavigation {
                    
                    WorkspaceNavigation(
                        navigation: navigation
                    )
                    .frame(
                        width: IslandLayout.workspaceNavigationWidth,
                        height: IslandLayout.workspaceNavigationHeight
                    )
                    .padding(
                        .leading,
                        IslandLayout.homeHorizontalPadding
                    )
                    .padding(
                        .bottom,
                        IslandLayout.homeBottomPadding
                    )
                    .transition(
                        .move(edge: .bottom)
                        .combined(with: .opacity)
                    )
                    .zIndex(100)
                }
                
                
            }
        }
        
    }
    
    // MARK: - Workspace Pages
    
    @ViewBuilder
    private var selectedWorkspacePage: some View {
        switch navigation.selectedPage {
            
        case .home:
            FirstWindowView(
                navigation: navigation
            )
            
        case .ai:
            AIWorkspaceView(
                navigation: navigation
            )
            
        case .planner:
            WorkspacePageView(
                page: .planner
            )
            
        case .dropZone:
            WorkspacePageView(
                page: .dropZone
            )
            
        case .controlDeck:
            WorkspacePageView(
                page: .controlDeck
            )
            
        case .timeline:
            WorkspacePageView(
                page: .timeline
            )
        }
    }
    
    // MARK: - Temporary Workspace Page
    
    private func workspacePlaceholder(
        page: WorkspacePage,
        description: String
    ) -> some View {
        VStack(spacing: 18) {
            
            HStack {
                Button {
                    navigation.returnHome()
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "chevron.left")
                        
                        Text("Home")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.65))
                    .padding(.horizontal, 12)
                    .frame(height: 36)
                    .background {
                        Capsule()
                            .fill(Color.white.opacity(0.06))
                    }
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
            
            Spacer()
            
            Image(systemName: page.icon)
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(.white.opacity(0.55))
            
            Text(page.title)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(.white.opacity(0.92))
            
            Text(description)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.42))
            
            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Background
    
    private var islandBackground: some View {
        ZStack {
            Color.black
            
            LinearGradient(
                colors: [
                    Color.white.opacity(0.03),
                    Color.white.opacity(0.01),
                    Color.clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
    
    private var islandShape: RoundedRectangle {
        RoundedRectangle(
            cornerRadius: currentCornerRadius,
            style: .continuous
        )
    }
private var workspaceTransition: AnyTransition {
            
            .asymmetric(
                insertion:
                        .opacity
                    .combined(with: .scale(scale: 0.985)),
                
                removal:
                        .opacity
            )
        }
    }

