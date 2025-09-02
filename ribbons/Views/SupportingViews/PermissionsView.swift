import SwiftUI

struct PermissionsView: View {
    @State private var showIntro = true
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var casualViewModel: CasualViewModel
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    
    @StateObject private var musicViewModel = MusicViewModel(userId: "")
    @StateObject private var gameViewModel = GameViewModel(userId: "")
    @StateObject private var bookViewModel = HardcoverAPIViewModel(userId: "")
    @StateObject private var youtubeViewModel = YoutubeViewModel(userId: "")

    var body: some View {
        Group {
            if showIntro {
                ConnectYourPlatformsView()
                    .transition(.move(edge: .bottom))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation { showIntro = false }
                        }
                    }
            }
            else if musicViewModel.isMusicAuthorized == .undefined {
                MusicView(musicViewModel: musicViewModel)
                    .transition(.move(edge: .bottom))
            } else if gameViewModel.isGameAuthorized == .undefined {
                GameView(gameViewModel: gameViewModel)
                    .transition(.move(edge: .trailing))
            } else if bookViewModel.isBookAuthorized == .undefined {
                BookPermissionView(bookViewModel: bookViewModel)
                    .transition(.move(edge: .trailing))
            } else if youtubeViewModel.isVideoAuthorized == .undefined {
                YoutubePermissionView(videoViewModel: youtubeViewModel)
                    .transition(.move(edge: .trailing))
            } else {
                SuccessfulConnectionView()
                    .environmentObject(authViewModel)
                    .environmentObject(casualViewModel)
                    .environmentObject(exploreViewModel)
                    .transition(.move(edge: .trailing))
            }
        }
        .animation(.easeInOut,
            value: musicViewModel.isMusicAuthorized != .undefined ||
                   gameViewModel.isGameAuthorized != .undefined ||
                   bookViewModel.isBookAuthorized != .undefined ||
                   youtubeViewModel.isVideoAuthorized != .undefined
        )

        .onAppear {
            let uid = authViewModel.userId ?? ""
            musicViewModel.updateUserId(uid)
            gameViewModel.updateUserId(uid)
            bookViewModel.updateUserId(uid)
            youtubeViewModel.updateUserId(uid)
        }
        .onReceive(NotificationCenter.default.publisher(for: .spotifyCallback)) { notification in
            if let url = notification.object as? URL {
                musicViewModel.handleCallbackURL(url)
                musicViewModel.updatePermissionStatus(.allowed)
            }
        }
    }
}
