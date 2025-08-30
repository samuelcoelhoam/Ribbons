import SwiftUI
import Contacts
import MessageUI

struct AddFriendsView: View {
    @StateObject var addFriendsViewModel = AddFriendsViewModel()
    @State private var inviteURL: URL? = nil
    @State private var isPresentingShareSheet = false
    @State private var IsReceveingInvite = false
    
    var body: some View {
        NavigationStack {
            VStack {
                ContactList()
                    .clipShape(RoundedRectangle(cornerRadius: 50))
                
                Spacer()
                
                Button("Share with friends") {
                    FriendRequestService.shared.createOpenFriendRequest { token in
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
                .navigationDestination(isPresented: $IsReceveingInvite, destination: {
                    
                    if let url = inviteURL {
                        AcceptFriendView(addFriendsViewModel: addFriendsViewModel, url: url)
                    } else {
                        ProgressView()
                    }
                })
                .onOpenURL { url in
                    self.inviteURL = url
                    DispatchQueue.main.async {
                        IsReceveingInvite = true
                    }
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
