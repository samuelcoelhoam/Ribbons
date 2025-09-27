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
    @State var shouldShowNextButton = UserDefaults.standard.bool(forKey: "hasAddedFriends")
    @State var toast: Toast? = nil
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        
        NavigationStack {
            ZStack {
                
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    
                    if shouldShowNextButton {
                        HStack {
                            BackButton()
                                .padding(.horizontal)
                            Spacer()
                        }
                        .padding(.top, 20)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Invite your Friends")
                            .font(.rowdies(38, weight: .bold))
                            .foregroundColor(.primaryText)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            
                    }

                    ZStack {
                        ContactList(toast: $toast)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: UIScreen.main.bounds.height * 0.3, maxHeight: UIScreen.main.bounds.height * 0.3)
                            .environmentObject(addFriendsViewModel)
                    }
                    
                    Text("or")
                        .font(.archivo(20))
                        .foregroundStyle(.terciaryText)
                    
                    
                    ShareLinkButton(inviteURL: $inviteURL, user: userRepo.currentUserModel)
                        .frame(maxWidth: .infinity)
                        .accessibilityLabel("Share Link with Friends")
                        .accessibilityHint("You can send an URL invite to your friends in ther apps.")
                        .task {
                            FriendRequestService.shared.createOpenFriendRequest { token in
                                if let token,
                                   let url = URL(string: "https://ribbonsdeeplink.vercel.app/invite/\(token)") {
                                    inviteURL = url
                                }
                            }
                        }
                    
                    
                    if !shouldShowNextButton {
                        
                        NavigationLink {
                            RootTabView()
                                .onAppear {
                                    casualViewModel.completeAddFriends()
                                }
                        } label: {
                            Text("Next")
                                .font(.archivo(18, weight: .bold))
                                .background(Color.white)
                                .foregroundColor(.primaryText)
                                .cornerRadius(20)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                
                .padding(.horizontal, 35)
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
