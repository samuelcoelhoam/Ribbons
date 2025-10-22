
//
//  FlashViewer.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/10/25.
//

import SwiftUI
import CloudKit

struct FlashViewer: View {
    @ObservedObject var viewModel: FlashFeedViewModel
    @Environment(\.dismiss) var dismiss
    @State private var currentImage: UIImage? = nil
    @State private var isLoading = false
    @State private var timer: Timer? = nil
    @State private var progress: Double = 0.0
    @EnvironmentObject var userRepository: UserRepository
    let background2 = AnyShapeStyle(Color.black.opacity(0.3))
    private let flashDuration: TimeInterval = 15.0
    
    @State private var isPaused = false
    
    @State private var showingDeleteConfirmation = false
    @State private var isDeleting = false

    
    var currentFlash: Flash? {
        guard !viewModel.flashesByUser.isEmpty else { return nil }
        return viewModel.flashesByUser[viewModel.currentUserIndex].flashes[viewModel.currentFlashIndex]
    }
    
    var body: some View {
        ZStack {
            // Imagem principal
            if let image = currentImage {
                GeometryReader { geometry in
                    ZStack {
                        Color.black.ignoresSafeArea() // fundo preto, cobre tudo
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.width,
                                   height: geometry.size.height)
                            .clipped()
                    }
                }
                if !isPaused {
                    VStack {
                        // Linhas de progresso
                        HStack(spacing: 4) {
                            ForEach(0..<viewModel.flashesByUser[viewModel.currentUserIndex].flashes.count, id: \.self) { index in
                                ProgressView(value: progressValue(for: index))
                                    .progressViewStyle(LinearProgressViewStyle(tint: .ourWhite))
                                    .frame(height: 3)
                                    .background(Color.ourWhite.opacity(0.3))
                                    .cornerRadius(2)
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        HStack (alignment: .top) {
                            HStack {
                                if let flash = currentFlash {
                                    if let owner = userRepository.friends.first(where: { $0.recordID == flash.user.recordID }),
                                       let pic = owner.profilePic {
                                        // Foto do dono do flash (amigo)
                                        Image(uiImage: pic)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: 36, height: 36)
                                            .cornerRadius(110)
                                            .clipped()
                                    } else if flash.user.recordID == userRepository.currentUser?.recordID,
                                              let pic = userRepository.currentUserModel?.profilePic {
                                        // Caso o flash seja do próprio usuário
                                        Image(uiImage: pic)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: 36, height: 36)
                                            .cornerRadius(110)
                                            .clipped()
                                    } else {
                                        // Caso não tenha foto carregada
                                        Image(systemName: "person.crop.circle.fill")
                                            .resizable()
                                            .foregroundColor(.ourWhite.opacity(0.6))
                                            .frame(width: 36, height: 36)
                                    }
                                }
                                VStack (alignment: .leading) {
                                    Text(userName(for: currentFlash?.user))
                                        .font(.archivo(14, weight: .bold))
                                        .foregroundColor(.cyanDark)
                                    if let flash = currentFlash {
                                        
                                        Text(flash.timeAgo)
                                            .font(.archivo(12, weight: .regular))
                                            .foregroundColor(.grayLight)
                                    }
                                }
                            }
                            .padding()
                            .background(RoundedRectangle(cornerRadius: 20)
                                .fill(Color.black.opacity(0.3))
                                .overlay(RoundedRectangle(cornerRadius: 20)
                                    .fill(background2)
                                    .stroke(.ourWhite.opacity(1), lineWidth: 1)
                                )
                            )
                            .cornerRadius(20, corners: .allCorners)
                            Spacer()
                            
                            
                            HStack(spacing: 8) {
                                if let flash = currentFlash,
                                   flash.user.recordID == userRepository.currentUser?.recordID {
                                    Button {
                                        pauseProgress()
                                        showingDeleteConfirmation = true
                                    } label: {
                                        CamCircleIcon(image: Image("trashFlash"), size: 21, frameSize: 32)
                                    }
                                }
                                
                                Button {
                                    dismiss()
                                } label: {
                                    CamCircleIcon(image: Image(.dismissPost), size: 15, frameSize: 32)
                                }
                            }

                        }
                        .padding(.horizontal, 20)
                        
                        Spacer()
                    }
                    .frame(width: UIScreen.main.bounds.width)
                    .padding(.top, 10)
                }
            } else if isLoading {
                ProgressView()
                    .progressViewStyle(.circular)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(
                        Image(.backgroundStandard)
                            .resizable()
                            .ignoresSafeArea()
                            .scaledToFill()
                        
                    )
            } else {
                Color.black.ignoresSafeArea()
            }
        }
        .onAppear {
            guard let currentUser = userRepository.currentUser else { return }

            // Localiza o índice do dono passado (amigo ou você)
            guard let userIndex = viewModel.flashesByUser.firstIndex(where: { $0.user.recordID == currentFlash?.user.recordID }) else {
                dismiss()
                return
            }

            // Obtém o grupo de flashes desse usuário
            let userFlashes = viewModel.flashesByUser[userIndex]

            // Procura o primeiro flash NÃO visto pelo currentUser
            if let flashIndex = userFlashes.flashes.firstIndex(where: { flash in
                !flash.viewedBy.contains(where: { $0.recordID == currentUser.recordID })
            }) {
                // Achou um flash não visto → começa nele
                viewModel.currentUserIndex = userIndex
                viewModel.currentFlashIndex = flashIndex
            } else {
                viewModel.currentUserIndex = userIndex
                viewModel.currentFlashIndex = 0
            }

            viewModel.updateViewedStatus(for: currentFlash)
            loadImage()
            startProgress()
        }

        .onDisappear {
            stopTimer()
        }
        .onChange(of: currentFlash?.id) { _, _ in
            loadImage()
            restartProgress()
            viewModel.updateViewedStatus(for: currentFlash)
        }
        .confirmationDialog(
            "This photo will be removed from your update and will no longer be visible to you or your friends.",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Flash", role: .destructive) {
                deleteCurrentFlash()
                viewModel.nextFlash()
            }
            Button("Cancel", role: .cancel) {
                startProgress(from: progress)
            }
        }
        .onChange(of: showingDeleteConfirmation) { _, isPresented in
            // Quando o diálogo for fechado sem ação (tocando fora, por exemplo)
            if !isPresented && isPaused {
                resumeProgress()
            }
        }
        .gesture(
            SpatialTapGesture()
                .onEnded { value in
                    guard !isPaused else { return }

                    let screenWidth = UIScreen.main.bounds.width
                    let tapX = value.location.x
                    
                    guard let flash = currentFlash else { return }
                              let isCurrentUser = flash.user.recordID == userRepository.currentUser?.recordID
                              let isLastFlashOfUser = viewModel.currentFlashIndex == viewModel.flashesByUser[viewModel.currentUserIndex].flashes.count - 1
                              
                    withAnimation {
                        if tapX < screenWidth / 2 {
                            viewModel.previousFlash()
                            handleFlashTransition(backward: true)
                        } else {
                            if isCurrentUser && isLastFlashOfUser {
                                                    dismiss()
                            } else {
                                viewModel.nextFlash()
                                handleFlashTransition()
                            }
                        }
                    }
                }
        )
    }
    
    private func deleteCurrentFlash() {
        guard let flash = currentFlash else { return }
        isDeleting = true

        // Primeiro, apaga a foto associada, se houver
        let photoRef = flash.photo
        CloudKitService.shared.delete(recordID: photoRef.recordID) { result in
            switch result {
            case .success:
                print("Foto apagada do CloudKit")
            case .failure(let error):
                print("Erro ao apagar foto: \(error.localizedDescription)")
            }
        }

        // Agora apaga o próprio Flash
        CloudKitService.shared.delete(recordID: flash.id) { result in
            DispatchQueue.main.async {
                isDeleting = false
                switch result {
                case .success:
                    print("Flash deletado com sucesso")
                    viewModel.removeFlash(flash)
                    dismiss()
                case .failure(let error):
                    print("Erro ao deletar flash: \(error.localizedDescription)")
                }
            }
        }
    }

    
    // MARK: - Timer e Progresso
    
    private func startProgress(from currentProgress: Double = 0.0) {
        stopTimer()
        progress = currentProgress
        let step = 0.02 / flashDuration // ~50 updates por segundo

        timer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            guard !isPaused else { return } // evita continuar se estiver pausado
            withAnimation(.linear(duration: 0.02)) {
                progress += step
                if progress >= 1.0 {
                    progress = 1.0
                    timer?.invalidate()
                    guard let flash = currentFlash else { return }
                    let isCurrentUser = flash.user.recordID == userRepository.currentUser?.recordID
                    let isLastFlashOfUser = viewModel.currentFlashIndex == viewModel.flashesByUser[viewModel.currentUserIndex].flashes.count - 1

                    withAnimation {
                        if isCurrentUser && isLastFlashOfUser {
                            dismiss()
                        } else {
                            viewModel.nextFlash()
                            handleFlashTransition()
                        }
                    }
                }
            }
        }
    }
    
    private func restartProgress() {
        startProgress()
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    // MARK: - Auxiliares
    
    private func progressValue(for index: Int) -> Double {
        if index < viewModel.currentFlashIndex {
            return 1.0
        } else if index == viewModel.currentFlashIndex {
            return progress
        } else {
            return 0.0
        }
    }
    
    private func userName(for ref: CKRecord.Reference?) -> String {
        guard let ref = ref else { return "Usuário" }
        return viewModel.userRepository.friends.first(where: { $0.recordID == ref.recordID })?.name ??
        (ref.recordID == viewModel.userRepository.currentUser?.recordID ? "Você" : "Amigo")
    }
    
    private func loadImage() {
        guard let flash = currentFlash else { return }
        isLoading = true
        FlashImageService.shared.fetchImage(for: flash.photo) { image in
            withAnimation {
                self.currentImage = image
                self.isLoading = false
            }
        }
    }
    
    private func handleFlashTransition() {
        if viewModel.currentUserIndex >= viewModel.flashesByUser.count {
            dismiss() // terminou tudo
        } else if( viewModel.currentUserIndex == 0 && viewModel.currentFlashIndex == 0) {
            dismiss()
        } else {
            restartProgress()
        }
    }
    
    private func handleFlashTransition(backward: Bool = false) {
        guard let currentFlash = currentFlash else {
            dismiss()
            return
        }

        let isCurrentUser = currentFlash.user.recordID == viewModel.userRepository.currentUser?.recordID

        if backward {
            restartProgress()
            return
        }

        
        if viewModel.currentUserIndex >= viewModel.flashesByUser.count {
            dismiss() // terminou tudo
        } else if( viewModel.currentUserIndex == 0 && viewModel.currentFlashIndex == 0) {
            dismiss()
        } else {
            restartProgress()
        }
        // Se for do próprio usuário e acabou os flashes dele, fecha
        if isCurrentUser && viewModel.currentFlashIndex == viewModel.flashesByUser[viewModel.currentUserIndex].flashes.count - 1 {
            dismiss()
            return
        }

        // Caso geral: se acabou os flashes de um amigo, vai pro próximo
        if viewModel.currentUserIndex >= viewModel.flashesByUser.count {
            dismiss()
        } else {
            restartProgress()
        }
    }

    private func pauseProgress() {
        isPaused = true
        print("pausou")
        timer?.invalidate()
    }

    private func resumeProgress() {
        isPaused = false
        startProgress(from: self.progress)
    }
}
