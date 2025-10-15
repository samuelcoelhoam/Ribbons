//
//  MediaCardExpanded.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 29/09/25.
//

import SwiftUI
import CloudKit

struct MediaCardExpanded: View {
    @State var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    
    var body: some View {
        ZStack {
            VStack(alignment: .center) {
                NavigationLink {
                     ProfileView(user: item.owner, profileViewModel: ProfileViewModel())
                 } label: {
                     UserCapsule(item: item)
                 }
                 .padding(5)
    
                 NoteView(item: item)
                
                //Cover okay?
                CoverView(size: 180, item: item)
                    .padding(35)
                
                //Text
                VStack(alignment: .center, spacing: 18) {
                    
                    //Text
                    if let displayName = item.displayName, let subtitle = item.details {
                        
                        Text(displayName)
                            .foregroundStyle(.secondaryText)
                            .font(.archivo(24, weight: .semiBold))
                            .foregroundColor(.primary)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.center)
                            .padding(.bottom, -7)
                        
                        
                        Text(subtitle.joined(separator: ", "))
                            .font(.archivo(16, weight: .medium))
                            .foregroundStyle(.secondaryText)
                            .lineLimit(nil)
                            .multilineTextAlignment(.center)
                    }
                    
                    //Playcount
                    HStack {
                        Image(systemName: "triangle.fill")
                            .rotationEffect(.degrees(90))
                            .font(.archivo(14, weight: .regular))
                            .foregroundStyle(.primaryText)
                            .accessibilityHidden(true)
                        
                        Text("\(item.playCount ?? 0) plays this week")
                            .font(.archivo(14, weight: .regular))
                            .foregroundStyle(.primaryText)
                        
                        if let service = item.service {
                            Image("\(service.iconName)")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 18, height: 18)
                                .onTapGesture {
                                    if let link = item.link {
                                        if let url = URL(string: link) {
                                            UIApplication.shared.open(url)
                                        }
                                    }
                                }
                                .accessibilityLabel("\(service.displayName) icon")
                                .accessibilityHint("Touch to go.")
                        }
                    }
                    .padding(.bottom, -15)
                    
                    //Rate -> feito
                    
                    RateView(item: $item)
                    .padding(.vertical, 50)
                }
                .padding(.top, -15)
                
                //Share Button
                
                NavigationLink {
                    //abrir p/ compartilhamento
                } label: {
                    HStack(alignment: .lastTextBaseline) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.archivo(16, weight: .bold))
                            .baselineOffset(0)
                        
                        Text("Share")
                            .font(.archivo(16, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        Capsule()
                            .fill(Color.accent.opacity(0.8))
                    )
                }

            }
            .padding(.horizontal, 30)
            
            ForEach(exploreViewModel.rains) { rain in
                    Text(rain.emoji)
                        .font(.largeTitle)
                        .position(rain.origin)
                        .offset(rain.offset)
                        .opacity(rain.opacity)
                }
        }
    }
}
