//
//  PrivacyPolicyView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct TopRow: View {
    var text: String
    
    var body: some View {
        Text(text)
            .font(.archivo(13, weight: .semiBold))
            .foregroundStyle(.ourWhite)
            .frame(width: 120, height: 40)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .foregroundStyle(.primaryText)
            )
            .accessibilityLabel("\(text) column header")
    }
}

struct BodyRow: View {
    let items: [String]
    
    var body: some View {
        HStack(spacing: 15) {
            if let first = items.first {
                Text(first)
                    .font(.archivo(14, weight: .bold))
                    .foregroundStyle(.accent)
                    .frame(width: 120, height: 80)
                    .accessibilityLabel("Platform: \(first)")
            }
            
            Divider()
                .padding(.vertical)
                .accessibilityHidden(true)
            
            ForEach(Array(items.dropFirst().enumerated()), id: \.offset) { index, item in
                Text(item)
                    .font(.archivo(12, weight: .regular))
                    .foregroundStyle(.secondaryText)
                    .frame(width: 120, height: 80)
                    .accessibilityLabel("\(getColumnName(for: index)): \(item)")
                
                if index < items.dropFirst().count - 1 {
                    Divider()
                        .padding(.vertical)
                        .accessibilityHidden(true)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(createRowAccessibilityLabel())
    }
    
    private func getColumnName(for index: Int) -> String {
        let columnNames = ["Collected Data", "Update", "Use of Data", "Storage", "User Control"]
        return index < columnNames.count ? columnNames[index] : "Column \(index + 1)"
    }
    
    private func createRowAccessibilityLabel() -> String {
        var label = ""
        if let platform = items.first {
            label = "\(platform): "
        }
        
        let columnNames = ["Collected Data", "Update Frequency", "Use of Data", "Storage", "User Control"]
        for (index, item) in items.dropFirst().enumerated() {
            if index < columnNames.count {
                label += "\(columnNames[index]): \(item). "
            }
        }
        
        return label
    }
}

struct TopRowContainer: View {
    let items = ["Platform", "Collected Data", "Update", "Use of Data", "Storage", "User Control"]
    
    var body: some View {
        HStack(spacing: 32) {
            ForEach(items, id: \.self) { item in
                TopRow(text: item)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Data collection table headers: \(items.joined(separator: ", "))")
    }
}

struct PrivacyPolicyView: View {
    @Binding var showIntro: Bool
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading) {
                    
                    Text("Privacy Policy")
                        .font(.rowdies(28, weight: .regular))
                        .foregroundStyle(.primaryText)
                        .padding(.bottom, 5)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityLabel("Privacy Policy")
                    
                    Text("__Last updated:__ September 22, 2025")
                        .font(.archivo(12, weight: .regular))
                        .foregroundStyle(.terciaryText)
                        .padding(.bottom, 40)
                        .accessibilityLabel("Last updated: September 22, 2025")
                    
                    Text("__Ribbons respects your privacy.__ This Privacy Policy explains how we collect, use, and share information when you use our mobile app. It also details the control options you have over your data. \nOur commitment is to provide transparency and security, ensuring your information is used only for necessary purposes and within the ecosystem you authorize.")
                        .font(.archivo(16, weight: .regular))
                        .foregroundStyle(.secondaryText)
                        .padding(.bottom, 20)
                        .accessibilityLabel("Ribbons respects your privacy. This Privacy Policy explains how we collect, use, and share information when you use our mobile app. It also details the control options you have over your data. Our commitment is to provide transparency and security, ensuring your information is used only for necessary purposes and within the ecosystem you authorize.")
                    
                    TermsSectionView(title: "1.  Information We Collect", bodyText: "__We only collect limited information necessary for the functioning of Ribbons, including:__ \n\n• Account Information: when creating an account, you may provide your name, email address, profile picture, and other optional details. \n• Connected Services Information: when linking platforms like Apple Music, Steam, Hardcover, or YouTube, we may collect basic profile data (such as username, preferences, music, game, video, or reading history and subscribed channels). \n• Access Tokens: required to maintain integrations with services. Tokens are stored securely and are not shared with third parties. \n•  Content Shared in the App: when interacting with friends in Ribbons (e.g., sharing interests or sending messages), this information is only visible to your friends in the app. \n• Limited Automatic Collection: we may log basic technical information, such as device model, operating system, IP address, and usage logs, to improve performance and security.")
                    
                    TermsSectionView(title: "1.1 Data Collected, Use, and Storage", bodyText: "• Here we detail the data collected from each integration, how we use and store it, and how you can control or delete it:")
                    
                    // tabela
                    ScrollView(.horizontal) {
                        VStack(spacing: 0) {
                            TopRowContainer()
                                .padding(.bottom, 10)
                            
                            BodyRow(items: ["Apple Music", "Top artists; top albums; last played songs and albums of songs", "Once when opening the app (top artists and top albums) and every 3 hours (last played tracks)", "Share interests and match with friends", "Data stored in CloudKit", "You can delete data via App Settings"])
                                .frame(height: 80)
                            
                            BodyRow(items: ["Youtube", "Subscribed channels; liked videos", "Every 3h", "Share interests and match with friends", "Data, Access Token and Refresh Token stored in CloudKit and locally using Keychain", "You can revoke access via Google Security Settings and delete all app data"])
                            
                            BodyRow(items: ["Hardcover", "Books marked as read and I want to read", "Once a day", "Share interests and match with friends", "API key and data saved in CloudKit and locally using Keychain", "You can delete saved books and revoke the API key via App Settings"])
                            
                            BodyRow(items: ["Steam", "Recently played games", "Once a day", "Share interests and match with friends", "Profile URL and data saved in CloudKit and locally using Keychain", "Delete data via App Settings"])
                                .frame(height: 80)
                        }
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Data collection details table for integrated platforms")
                    
                    TermsSectionView(title: "2. How We Use Your Information", bodyText: "• Provide Ribbons' core features (such as interest-based matches, recommendations, and sharing with friends). \n• Facilitate integration with Apple Music, Steam, Hardcover, and YouTube. \n• Show only to your friends the data you choose to share. \n• Ensure account security and prevent misuse. \n• Improve app experience and develop new features. \n• Comply with legal requirements when necessary.")
                    
                    TermsSectionView(title: "3. Information Sharing", bodyText: "• With Friends in the App: only friends you add in Ribbons can see the interests and data you choose to share. \n• With Third Parties: we do not sell, trade, or share your data with third parties for marketing purposes. Only connected services (Apple Music, Steam, Hardcover, YouTube) have access to the data you authorize.")
                    
                    TermsSectionView(title: "4. Your Choices and Rights", bodyText: "__You can, at any time:__ \n• Revoke access to connected platforms. \n• Delete your account and all data stored in Ribbons. \n• View and manage the data you share with friends. \n• Request privacy support by contacting us.")
                    
                    TermsSectionView(title: "5. Security and Retention", bodyText: "• We use Apple CloudKit to securely store data. \n• Access tokens are not redistributed or used outside of Ribbons. \n• We retain your information only while your account is active. Once deleted, your data is permanently removed.")
                    
                    TermsSectionView(title: "6. Changes to this Policy", bodyText: "We may update this Privacy Policy at any time. The latest version will always be published in the app. Continued use after changes implies acceptance.")
                    
                    TermsSectionView(title: "7. Contact", bodyText: "For questions or complaints related to these Terms, please contact us: \nE-mail: support@ribbons.team")
                    
                }
                .padding(.horizontal, 40)
                
            }
            .scrollIndicators(.automatic)
            .safeAreaInset(edge: .bottom) {
                ZStack {
                    
                    LinearGradient(colors: [.clear, .grayLight.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                        .ignoresSafeArea()
                        .frame(height: 100)
                        .accessibilityHidden(true)
                    
                    Button {
                        showIntro = false
                    } label: {
                        Text("I am aware")
                            .font(.archivo(18, weight: .bold))
                            .foregroundStyle(.primaryText)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .background(
                        Capsule()
                            .foregroundStyle(.offWhite)
                    )
                    .overlay(
                        Capsule()
                            .stroke(.ourWhite, lineWidth: 2)
                    )
                    .padding(.horizontal, 40)
                    .accessibilityLabel("I am aware button")
                    .accessibilityHint("Double tap to acknowledge the privacy policy and continue")
                    
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Privacy Policy document")
    }
}
