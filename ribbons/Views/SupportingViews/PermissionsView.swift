import SwiftUI

struct PermissionsView: View {
    @State private var showIntro = true
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var casualViewModel: CasualViewModel
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    
    @StateObject private var musicViewModel = MusicViewModel()
    @StateObject private var gameViewModel = GameViewModel()
    @StateObject private var bookViewModel = HardcoverAPIViewModel()
    @StateObject private var youtubeViewModel = YoutubeViewModel()
    
    var body: some View {
        ZStack {
            currentStepView()
                .transition(.slideAndFade)
        }
        .animation(.easeInOut(duration: 0.35), value: stepKey())
        .onAppear {
            updateUserIds()
        }
        .onReceive(NotificationCenter.default.publisher(for: .spotifyCallback)) { notification in
            if notification.object is URL {
                musicViewModel.updatePermissionStatus(.allowed)
            }
        }
    }
    
    // MARK: - Fluxo
    
    @ViewBuilder
    private func currentStepView() -> some View {
        if showIntro {
            ConnectYourPlatformsView(showIntro: $showIntro)
        } else if musicViewModel.isMusicAuthorized == .undefined {
            MusicView(musicViewModel: musicViewModel)
        } else if youtubeViewModel.isVideoAuthorized == .undefined {
            YoutubePermissionView(videoViewModel: youtubeViewModel)
        } else if bookViewModel.isBookAuthorized == .undefined {
            BookPermissionView(bookViewModel: bookViewModel)
        } else if gameViewModel.isGameAuthorized == .undefined {
            GameView(gameViewModel: gameViewModel)
        } else {
            SuccessfulConnectionView()
                .environmentObject(authViewModel)
                .environmentObject(casualViewModel)
                .environmentObject(exploreViewModel)
                .onAppear {
                    casualViewModel.allowPermissions()
                }
        }
    }
    private func stepKey() -> String {
        if showIntro { return "intro" }
        if musicViewModel.isMusicAuthorized == .undefined { return "music" }
        if youtubeViewModel.isVideoAuthorized == .undefined { return "youtube" }
        if bookViewModel.isBookAuthorized == .undefined { return "book" }
        if gameViewModel.isGameAuthorized == .undefined { return "game" }
        return "success"
    }
    
    private func updateUserIds() {
        let uid = authViewModel.userId ?? ""
        musicViewModel.updateUserId(uid)
        gameViewModel.updateUserId(uid)
        bookViewModel.updateUserId(uid)
        youtubeViewModel.updateUserId(uid)
    }
}

