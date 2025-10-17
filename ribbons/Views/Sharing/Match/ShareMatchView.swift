import SwiftUI

struct ShareMatchView: View {
    @EnvironmentObject var userRepository: UserRepository
    var match: Match
    
    @StateObject private var viewModel = ShareMatchViewModel()
    
    @State private var style: Int = 1
<<<<<<< HEAD
    @State private var selectedSection: String = NSLocalizedString("style1_section", comment: "Title for Style 2 section")
    private let sections = [
        NSLocalizedString("style1_section", comment: "Title for Style 1 section"),
        NSLocalizedString("style2_section", comment: "Title for Style 2 section")]
    
=======
    @State private var selectedSection: String = "Style 1"
    private let sections = ["Style 1", "Style 2"]
>>>>>>> develop
    
    @State var showStars = true
    @State var showPlays = true
    @State var showRibbons = true
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    BackButton()
                        .padding(.leading, 10)
                    Spacer()
                }
                .zIndex(1)
                .padding(5)
                
                VStack(spacing: .zero) {
                    VStack(spacing: 15) {
                        // MARK: - Style Selector
                        CapsuleTab(
                            selectedSection: $selectedSection,
                            sections: sections
                        )
                        .frame(maxWidth: .infinity, maxHeight: 40)
                        
                        // MARK: - Share View
                        ZStack {
                            switch selectedSection {
                            case sections.first:
                                MatchShareStyle1(match: match, showStars: $showStars)
                            case sections.last:
                                MatchShareStyle2(match: match, showStars: $showStars, showPlays: $showPlays)
                            default:
                                EmptyView()
                            }
                        }
                        .id(style)
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 0.4), value: selectedSection)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white.opacity(0.4))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(.white, lineWidth: 1)
                        )
                        .frame(maxWidth: .infinity, minHeight: 550, maxHeight: 550)
                        
                        // MARK: - Toggle Buttons
                        ZStack {
                            switch selectedSection {
                            case sections.first:
                                Button { showStars.toggle() } label: {
                                    CircleIcon(image: Image(.ribbon))
                                }
                            case sections.last:
                                HStack(spacing: 15) {
                                    Button { showPlays.toggle() } label: {
                                        CircleIcon(image: Image(systemName: "play.fill"), size: 14)
                                            .foregroundStyle(.secondaryText.opacity(0.8))
                                    }
                                    Button { showStars.toggle() } label: {
                                        CircleIcon(image: Image(systemName: "star.fill"))
                                            .foregroundStyle(.secondaryText.opacity(0.8))
                                            .font(.archivo(12, weight: .regular))
                                    }
                                }
                            default:
                                Button { showStars.toggle() } label: {
                                    CircleIcon(image: Image(.ribbon))
                                        .padding(-10)
                                }
                            }
                        }
                        
                        // MARK: - Share Button
                        Button {
                            let currentStyle = selectedSection == "Style 1" ? 1 : 2
                            viewModel.renderImage(
                                style: currentStyle,
                                match: match,
                                showStars: $showStars,
                                showPlays: $showPlays,
                                userRepository: userRepository
                            )
                        } label: {
                            HStack(alignment: .lastTextBaseline) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.archivo(16, weight: .bold))
                                Text("Share")
                                    .font(.archivo(16, weight: .bold))
                            }
                            .foregroundStyle(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                Capsule().fill(Color.accent.opacity(0.8))
                            )
                        }
                    }
                }
                .padding(.horizontal, 40)
            }
            .navigationBarBackButtonHidden()
            .background(
                Image(.backgroundMatch)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            )
            // MARK: - ShareSheet Automático
            .sheet(isPresented: $viewModel.showShareSheet) {
                if let image = viewModel.shareableImage {
                    ShareSheet(items: [image])
                }
            }
        }
    }
}
