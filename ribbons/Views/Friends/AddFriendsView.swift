import SwiftUI
import Contacts
import MessageUI

struct AddFriendsView: View {
    var addFriendsViewModel = AddFriendsViewModel()
    @State private var inviteURL: URL? = nil
    @State private var isPresentingShareSheet = false
    
    var body: some View {
        NavigationView {
            VStack {
                ContactList()
                    .clipShape(RoundedRectangle(cornerRadius: 50))
                
                Spacer()
                
                Button("Share with friends") {
                    addFriendsViewModel.createOpenFriendRequest { token in
                        if let token,
                           let url = URL(string: "https://ribbonsdeeplink.vercel.app/invite/\(token)") {
                            inviteURL = url
                            isPresentingShareSheet = true
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .padding(.bottom, 50)
                .sheet(isPresented: $isPresentingShareSheet) {
                    if let inviteURL {
                        ShareSheet(activityItems: [inviteURL])
                    }
                }
                .onOpenURL { url in
                    addFriendsViewModel.handleDeeplink(url: url)
                }
                
                Spacer()
            }
            .navigationTitle("Contacts")
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    var activityItems: [Any]
    var applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems,
                                 applicationActivities: applicationActivities)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
