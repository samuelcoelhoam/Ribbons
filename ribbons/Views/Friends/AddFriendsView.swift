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
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                
                VStack {
                    HStack {
                        BackButton()
                            .padding(.leading, 10)
                        Spacer()
                    }
                    .padding(.top, 50)
                    .padding(.horizontal)
                    .zIndex(1)
                    
                    VStack{
                        ScrollView {
                            VStack(alignment: .center, spacing: 24) {
                                Spacer(minLength: 0)
                                
                                Text("Invite your Friends")
                                    .font(.rowdies(34, weight: .bold))
                                    .foregroundColor(.primaryText)
                                    .multilineTextAlignment(.center)
                                    .padding(.top)
                                    .accessibilityAddTraits(.isHeader)
                                    .accessibilityLabel("Invite your Friends")
                                    .accessibilityHint("Main title for the add friends screen")
                                
                                ContactList(toast: $toast)
                                    .environmentObject(addFriendsViewModel)
                                    .frame(maxWidth: .infinity, minHeight: 200)
                                    .padding(.horizontal)
                                    .accessibilityElement(children: .contain)
                                    .accessibilityLabel("Contacts list")
                                    .accessibilityHint("Browse through your contacts to invite friends")
                                
                                Text("or")
                                    .font(.archivo(20))
                                    .foregroundStyle(.terciaryText)
                                    .accessibilityLabel("Or use alternative method")
                                
                                ShareLinkButton(inviteURL: $inviteURL, user: userRepo.currentUserModel)
                                    .accessibilityLabel("Share invite link with friends")
                                    .accessibilityHint("Double tap to share an URL invite to your friends through other apps")
                                    .padding(.vertical)
                                    .task {
                                        FriendRequestService.shared.createOpenFriendRequest { token in
                                            if let token,
                                               let url = URL(string: "https://ribbonsdeeplink.vercel.app/invite/\(token)") {
                                                inviteURL = url
                                            }
                                        }
                                    }
                                
                                if !casualViewModel.hasFinishedOnBoarding {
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
                                    }
                                    .padding(.horizontal)
                                    .accessibilityLabel(UserDefaults.standard.bool(forKey: "hasAddedFriends") ? "Invite friends" : "Next step")
                                    .accessibilityHint("Double tap to proceed to the next screen")
                                }
                                else {
                                    Spacer()
                                }
                                
                                Spacer(minLength: 0)
                            }
                            .frame(minHeight: UIScreen.main.bounds.height)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 40)
                        }
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("Add friends screen")
                        .onAppear {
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
                                            message: "Message sent to \(contact.givenName)!",
                                            width: 260
                                        )
                                    }
                                )
                                .accessibilityLabel("Send SMS to \(contact.givenName)")
                            }
                        }
                        .toastView(toast: $toast)
                        .navigationBarBackButtonHidden(true)
                    }
                }
            }
        }
    }
}
