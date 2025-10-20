//
//  FriendFlashCardView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/10/25.
//

import SwiftUI
import CloudKit

struct FriendFlashCardView: View {
    let userFlashes: UserFlashes
    let onImageTapped: () -> Void

    @EnvironmentObject var flashFeedViewModel: FlashFeedViewModel
    @State private var latestFlashImage: UIImage? = nil
    @State private var isLoading = false
    @State private var latestFlashName: String = "Friend"

    var body: some View {
        VStack(spacing: 10) {
            Button(action: onImageTapped) {
                Group {
                    if let image = latestFlashImage {
                        ZStack{
                            Image(
                                flashFeedViewModel.allFlashesViewed(for: userFlashes)
                                ? .viewedFlash
                                : .unviewedFlash
                            )
                            .resizable()
                            .scaledToFill()
                            .frame(width: 76, height: 76)
                            .cornerRadius(18)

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
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                    }
                }
                .scaledToFill()
                .frame(width: 76, height: 76)
                .cornerRadius(18)
                .clipped()
            }
            .buttonStyle(.plain)

            Text(latestFlashName)
                .font(.archivo(13, weight: .regular))
                .foregroundStyle(.offBlack)
                .lineLimit(1)
                .frame(width: 66)
        }
        .onAppear(perform: loadLatestFlashImage)
        .onAppear {
            let recordID = userFlashes.user.recordID
                CKContainer.default().publicCloudDatabase.fetch(withRecordID: recordID) { record, error in
                    if let record = record, let name = record["name"] as? String {
                        DispatchQueue.main.async {
                            self.latestFlashName = name
                        }
                    }
                
            }
        }
        .onChange(of: userFlashes.flashes.count) { _, _ in
            loadLatestFlashImage()
        }
    }

    private func loadLatestFlashImage() {
        guard let latestFlash = userFlashes.flashes.last else {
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
