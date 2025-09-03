import SwiftUI
import Contacts
import MessageUI

struct AddFriendsView: View {
    @EnvironmentObject var casualViewModel: CasualViewModel
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @StateObject var addFriendsViewModel = AddFriendsViewModel()
    @State private var inviteURL: URL? = nil
    @State private var shouldNavigate = false
    
    var body: some View {
        NavigationStack {
            VStack {
                ContactList()
                    .clipShape(RoundedRectangle(cornerRadius: 50))
                
                Spacer()
                
                if let inviteURL {
                    ShareLink(
                        item: inviteURL,
                        subject: Text("Join me on Ribbons 🎀"),
                        message: Text("Let's connect! Tap the link below to join:"),
                        preview: SharePreview(
                            "Ribbons Invite",
                            image: Image(.backgroundStandard)
                        )
                    ) {
                        Label("Share with friends", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.bottom, 20)
                } else {
                    ProgressView("Generating invite...")
                        .padding(.bottom, 20)
                        .task {
                            FriendRequestService.shared.createOpenFriendRequest { token in
                                if let token,
                                   let url = URL(string: "https://ribbonsdeeplink.vercel.app/invite/\(token)") {
                                    inviteURL = url
                                }
                            }
                        }
                }
                

                Button("Continue") {
                    shouldNavigate = true
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.borderedProminent)
                .padding(.bottom, 50)
                
                Spacer()
            }
            .navigationTitle("Contacts")
            .onAppear {
                casualViewModel.finishOnboarding()
            }
            .navigationDestination(isPresented: $shouldNavigate) {
                ExploreView()
            }
        }
    }
}
