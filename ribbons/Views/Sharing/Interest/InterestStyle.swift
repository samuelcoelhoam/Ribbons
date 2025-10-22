//
//  InterestStyle.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/10/25.
//

import SwiftUI
import CloudKit

struct InterestShareStyle: View {
    @EnvironmentObject var userRepository: UserRepository
    var interest: (MediaItem?)
    
    @Binding var showStars : Bool
    @Binding var showPlays: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.accent)
                .blur(radius: 80)
                .frame(width: 160, height: 160)
            
            VStack {
                Spacer()
                
                VStack(spacing: 30) {
                    VStack {
                        if let interest = interest {
                            GeometryReader { geometry in
                                CoverView(size: 180, item: interest)
                                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                                    .scaleEffect(geometry.size.height / 200)
                            }
                            .frame(minHeight:180, maxHeight: 200)
                        }
                        
                        if let name = interest?.displayName {
                            Text(name)
                                .font(.archivo(20, weight: .medium))
                                .foregroundStyle(.secondaryText)
                                .multilineTextAlignment(.center)
                        }
                    }
                    
                    VStack(spacing: 30) {
                        if showStars {
                            if (interest?.rate != nil) && (interest?.rate ?? 0 > 0) {
                                HStack(spacing: 2) {
                                    ForEach(0..<max(interest?.rate ?? 0, 0), id: \.self) { _ in
                                        Text("⭐️")
                                            .font(.system(size: 12))
                                            .transition(.opacity.combined(with: .scale))
                                    }
                                }
                                .padding()
                            } else {
                                Image(systemName: "star.slash")
                                    .font(.system(size: 12))
                                    .foregroundStyle(.secondaryText)
                                    .transition(.opacity.combined(with: .scale))
                                    .padding()
                                }
                            }
                        
                        
//                        if showPlays {
//                            if let interest = interest {
//                                HStack {
//                                    Image(systemName: "triangle.fill")
//                                        .rotationEffect(.degrees(90))
//                                        .font(.archivo(14, weight: .regular))
//                                        .foregroundStyle(.primaryText)
//                                        .accessibilityHidden(true)
//                                    
//                                    Text("\(interest.playCount ?? 0) plays this week")
//                                        .font(.archivo(14, weight: .regular))
//                                        .foregroundStyle(.primaryText)
//                                }
//                                .padding(10)
//                                .background(
//                                    Capsule().fill(.ourWhite.opacity(0.4))
//                                )
//                                .overlay(
//                                    Capsule().stroke(.ourWhite, lineWidth: 1)
//                                )
//                            }
//                        }
                    }
                }
                
                Spacer()
            }
            .padding(.horizontal, 40)

            VStack {
                Spacer()
                HStack(spacing: 4) {
                    Image(.ribbonsApp)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                    
                    Text("Ribbons")
                        .font(.archivo(14, weight: .bold))
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    HStack {
                        Spacer()
                        if let service = interest?.service?.iconName{
                            Image(service)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                                .padding()
                        }
                    }
                }
                .padding(.leading, 20)
                .padding(.bottom, 10)
            }
        }
    }
}
