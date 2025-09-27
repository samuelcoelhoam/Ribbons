import SwiftUI
import Contacts
import MessageUI

struct AddFriendsView: View {
    @EnvironmentObject var casualViewModel: CasualViewModel
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var userRepo: UserRepository
    @StateObject var addFriendsViewModel = AddFriendsViewModel()
    @State var inviteURL: URL? = nil
    @State var shouldNavigate = false
    @State var toast: Toast? = nil
    
    var body: some View {
        
        NavigationStack {
            ZStack {
                
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(alignment: .center, spacing: 12) {
                    Text("Invite your Friends")
                        .font(.rowdies(34, weight: .bold))
                        .foregroundColor(.primaryText)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 60)
                        

                    ContactList(toast: $toast)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: UIScreen.main.bounds.height * 0.3,
                               maxHeight: UIScreen.main.bounds.height * 0.3)
                        .padding(10)
                        .environmentObject(addFriendsViewModel)
                        .padding(.vertical, 30)
                    
                    Text("or")
                        .font(.archivo(20))
                        .foregroundStyle(.terciaryText)
                    
                    
                    ShareLinkButton(inviteURL: $inviteURL, user: userRepo.currentUserModel)
                        .accessibilityLabel("Share Link with Friends")
                        .accessibilityHint("You can send an URL invite to your friends in ther apps.")
                        .padding(.vertical, 30)
                        .task {
                            FriendRequestService.shared.createOpenFriendRequest { token in
                                if let token,
                                   let url = URL(string: "https://ribbonsdeeplink.vercel.app/invite/\(token)") {
                                    inviteURL = url
                                }
                            }
                        }
                    
                    NavigationLink {
                        RootTabView()
                            .onAppear {
                                casualViewModel.completeAddFriends()
                            }
                    } label: {
                        Text(UserDefaults.standard.bool(forKey: "hasAddedFriends") ? "Invite" : "Next")
                            .font(.archivo(18, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(.primaryText)
                            .cornerRadius(20)
                            .padding(.horizontal, 20)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 60)
                .onAppear() {
                    casualViewModel.finishOnboarding()
                }
                .sheet(item: $addFriendsViewModel.selectedContact) { contact in
                    if let phone = contact.phoneNumbers.first?.value.stringValue, let link = inviteURL {
                        SMSView(
                            recipients: [phone],
                            bodyText: "Join Ribbons with me!! Click the link below: \n\(link)",
                            onSend: {
                                toast = Toast(
                                    style: .success,
                                    message: "Mensagem enviada para \(contact.givenName)!",
                                    width: 260
                                )
                            }
                        )
                    }
                }
                .toastView(toast: $toast)
                .navigationBarBackButtonHidden(true)
                
            }
        }
    }
}
