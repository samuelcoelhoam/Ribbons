//
//  MyFlashCardView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/10/25.
//

import SwiftUI
import CloudKit

struct MyFlashCardView: View {
    let background = AnyShapeStyle(Color.ourWhite.opacity(0.9))
    
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var flashFeedViewModel: FlashFeedViewModel

    @State private var latestFlashImage: UIImage? = nil
    @State private var isLoading = false

    var onImageTapped: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .bottomTrailing) {
                Button(action: onImageTapped) {
                    Group {
                        if let image = latestFlashImage {
                            ZStack{
                                if let currentUser = userRepository.currentUser,
                                   let myFlashes = flashFeedViewModel.flashesByUser.first(where: { $0.user.recordID == currentUser.recordID }) {
                                    Image(
                                        flashFeedViewModel.allFlashesViewed(for: myFlashes)
                                        ? .viewedFlash
                                        : .unviewedFlash
                                    )
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 76, height: 76)
                                    .cornerRadius(18)
                                } else {
                                    Image(.unviewedFlash)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 76, height: 76)
                                        .cornerRadius(18)
                                }


                                RoundedRectangle(cornerRadius: 18) // maior que o da imagem
                                    .fill(Color.ourWhite)
                                    .frame(width: 71, height: 71)
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill) // mantém proporção, preenche o espaço
                                        .frame(width: 66, height: 66)
                                        .cornerRadius(18)
                                        .clipped()
                            }
                        } else if isLoading {
                            ProgressView()
                                .frame(width: 66, height: 66)
                        } else if let pic = userRepository.currentUserModel?.profilePic {
                            ZStack{
                                
                                RoundedRectangle(cornerRadius: 18) // maior que o da imagem
                                    .fill(Color.clear)
                                    .frame(width: 76, height: 76)
                                Image(uiImage: pic)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill) // mantém proporção, preenche o espaço
                                        .frame(width: 66, height: 66)
                                        .cornerRadius(18)
                                        .clipped()

                            }
                        } else {
                            ZStack{
                                
                                RoundedRectangle(cornerRadius: 18) // maior que o da imagem
                                    .fill(Color.clear)
                                    .frame(width: 76, height: 76)
                                Image(systemName: "person.crop.circle.fill")
                                    .resizable()
                                    .cornerRadius(18)
                                    .frame(width: 66, height: 66)
                            }
                        }
                    }
                    .scaledToFill()
                    .frame(width: 88, height: 88)
                    .cornerRadius(18)
                    .clipped()
                }
                .buttonStyle(.plain)

                NavigationLink {
                    PostFlash()
                        .environmentObject(flashFeedViewModel)
                        .navigationBarBackButtonHidden(true)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.accentColor)
                        .frame(width: 23, height: 23)
                        .background(Circle().fill(.thickMaterial))
                        .overlay(Circle().stroke(.ourWhite, lineWidth: 1))
                }
                .offset(x: -4, y: -4)
            }

            Text("Your Flash")
                .font(.archivo(13, weight: .regular))
                .foregroundStyle(.offBlack)
                .padding(.horizontal)
                .padding(.top, 2)
        }
        .padding(.top, -6)
        .onAppear(perform: loadLatestFlashImage)
        .onChange(of: flashFeedViewModel.flashesByUser.first(where: {
            $0.user.recordID == userRepository.currentUser?.recordID
        })?.flashes.map(\.id)) { _, _ in
            loadLatestFlashImage()
        }


    }

    private var myFlashs: [UserFlashes] {
            guard let currentUser = userRepository.currentUser else { return [] }
            return flashFeedViewModel.flashesByUser.filter {
                $0.user.recordID == currentUser.recordID
            }
        }
    
    // MARK: - Carregar imagem do último flash
    private func loadLatestFlashImage() {
        guard let currentUser = userRepository.currentUser else {
            latestFlashImage = nil
            return
        }

        guard let userFlashes = flashFeedViewModel.flashesByUser
            .first(where: { $0.user.recordID == currentUser.recordID })?.flashes,
              let latestFlash = userFlashes.last else {
            latestFlashImage = nil
            return
        }
        
        isLoading = true
        FlashImageService.shared.fetchImage(for: latestFlash.photo) { image in
            self.latestFlashImage = image
            self.isLoading = false
        }
    }
}
