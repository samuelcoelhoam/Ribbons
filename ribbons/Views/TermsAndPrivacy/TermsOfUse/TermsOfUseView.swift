//
//  TermsOfUseView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct TermsSectionView: View {
    let title: String
    let bodyText: LocalizedStringKey
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.archivo(16, weight: .bold))
                .foregroundStyle(.secondaryText)
                .padding(.top, 10)
                .accessibilityAddTraits(.isHeader)
            
            Text(bodyText)
                .font(.archivo(16, weight: .regular))
                .foregroundStyle(.secondaryText)
                .multilineTextAlignment(.leading)
                .padding(.vertical, 10)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(bodyText)")
    }
}

struct TermsOfUseView: View {
    @Binding var showPrivacyPolicy: Bool
    @State private var hasScrolled = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading) {
                    
                    Text("Terms of Use")
                        .font(.rowdies(28, weight: .regular))
                        .foregroundStyle(.primaryText)
                        .padding(.bottom, 5)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityLabel("Terms of Use")
                    
                    Text("__Last updated:__ September 12, 2025")
                        .font(.archivo(12, weight: .regular))
                        .foregroundStyle(.terciaryText)
                        .padding(.bottom, 10)
                        .accessibilityLabel("Last updated: September 12, 2025")
                    
                    HStack(spacing: 0) {
                        Text("Welcome to")
                            .font(.archivo(20, weight: .bold))
                            .foregroundStyle(.secondaryText)
                        
                        Text(" Ribbons")
                            .font(.archivo(20, weight: .bold))
                            .foregroundStyle(.accent)
                        
                        Text("!")
                            .font(.archivo(20, weight: .bold))
                            .foregroundStyle(.secondaryText)
                    }
                    .padding(.bottom, 10)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Welcome to Ribbons!")
                    
                    Text("By using our app, you agree to these Terms of Use. __PLEASE READ THEM CAREFULLY.__ ")
                        .font(.archivo(16, weight: .regular))
                        .foregroundStyle(.secondaryText)
                        .padding(.bottom, 20)
                        .accessibilityLabel("By using our app, you agree to these Terms of Use. Please read them carefully.")
                    
                    TermsSectionView(title: "1. About Ribbons", bodyText: "Ribbons is an application designed to make it easier to share interests with friends and create connections based on common tastes. To do so, it integrates information from different services, such as Apple Music, Steam, Hardcover, and YouTube.")
                    
                    TermsSectionView(title: "2. Acceptance and Changes to the Terms", bodyText: "• By using Ribbons, you accept these Terms.\n• **We may modify these Terms at any time**. Updates will be published within the app. Continued use after changes implies acceptance.")
                    
                    TermsSectionView(title: "3. Use of the App", bodyText: "• You must use Ribbons for personal, non-commercial purposes.\n•It is prohibited to use the app for illegal, offensive purposes, or in ways that violate third-party rights.\n•Ribbons relies on API keys and access tokens that you authorize directly with each platform.")
                    
                    TermsSectionView(title: "4. User Account and Registration", bodyText: "• You must register to use the app.\n• You agree to provide accurate, current, and complete information.")
                    
                    TermsSectionView(title: "5. Third-Party Integrations and Usage", bodyText: "• Ribbons integrates with Apple Music, Steam, Hardcover, and YouTube. \n• By using these integrations, you are also subject to the Terms of Service and Privacy Policies of these platforms.")
                    
                    HStack {
                        Capsule()
                            .frame(width: 5, height: 100)
                            .foregroundStyle(.accent)
                            .accessibilityHidden(true)
                        
                        Text("__Specifically for YouTube: Our app uses YouTube API services.__ By using it, you are also subject to the YouTube Terms of Service and the Google Privacy Policy.")
                            .font(.archivo(16, weight: .regular))
                            .foregroundStyle(.secondaryText)
                            .padding(20)
                            .multilineTextAlignment(.leading)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .foregroundStyle(.accent.opacity(0.2))
                                    
                            )
                            
                    }
                    .padding(.vertical, 10)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Important note: Specifically for YouTube: Our app uses YouTube API services. By using it, you are also subject to the YouTube Terms of Service and the Google Privacy Policy.")
                    
                    TermsSectionView(title: "6. Data Collection, Use, and Storage", bodyText: "• Ribbons collects limited data from integrated platforms, necessary to provide features such as interest sharing, recommendations, and friend comparisons. \n• All data is securely stored via CloudKit and __is not sold or shared for commercial purposes.__ \n• Collected data is only visible to your friends within the app, never to external third parties. \n• You may revoke access, delete your stored data, and manage permissions on integrated platforms at any time. \n• API keys or access tokens authorized by you are not redistributed or shared with third parties.")
                    
                    TermsSectionView(title: "7. User Rights and Responsibilities", bodyText: "__You have a right to:__ \n• Revoke Ribbons' access to integrated platforms at any time; \n• Delete all your data stored in the app; \n• View what data is stored about you; \n• Request support or clarification regarding privacy. \n \n __You are responsible for:__ \n• Keeping your login credentials secure; \n• Not violating third-party rights when sharing your data; \n• Using the app in compliance with applicable law.")
                    
                    TermsSectionView(title: "8. Security and Privacy", bodyText: "• We use CloudKit to ensure secure storage.\n• We do not sell or share your data for commercial purposes.")
                    
                    TermsSectionView(title: "9. Intellectual Property", bodyText: "• Ribbons, including its software, design, features, and other components, are our property or licensed to us.\n• You may not copy, modify, distribute, or create derivative works of the app or service, except as expressly permitted by us.")
                    
                    TermsSectionView(title: "10. Limitation of Liability", bodyText: "• We do not guarantee that the service will be error-free, continuous, secure, or uninterrupted. \n• __YOU WILL NOT RESOLVE ANY CLAIMS AGAINST US THROUGH A JURY TRIAL OR IN A COURT OF LAW.__")
                    
                    TermsSectionView(title: "11. Termination", bodyText: "• We may suspend or terminate your account or access to the service if you violate these Terms. \n• You may discontinue use of the app at any time.")

                    TermsSectionView(title: "12. Contact", bodyText: "For questions or complaints related to these Terms, please contact us: \nE-mail: support@ribbons.team")
                    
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
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            showPrivacyPolicy = true
                        }
                        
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
                    .accessibilityHint("Double tap to acknowledge the terms and continue to privacy policy")
                    
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Terms of Use document")
    }
}
