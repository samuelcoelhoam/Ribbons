import SwiftUI
import PhotosUI

struct CustomProfilePicView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    @State private var isLoading = false
    @State private var showErrorAlert = false
    @State private var showPermissionAlert = false
    @State private var navigateNext = false
    
    @State private var showActionSheet = false
    @State private var showCamera = false
    @State private var showGallery = false
    
    private let imageSize: CGFloat = 240
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer().frame(height: 40)
                
                // Título
                VStack(spacing: 8) {
                    Text("Pick a profile picture")
                        .font(.rowdies(34, weight: .bold))
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.primaryText)
                        .accessibilityLabel("Escolha uma foto de perfil")
                        .accessibilityAddTraits(.isHeader)
                    
                    Text("Select a photo that shows who you are.")
                        .font(.archivo(14, weight: .medium))
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundColor(.terciaryText)
                        .accessibilityLabel("Selecione uma foto que mostre quem você é.")
                    
                }
                .multilineTextAlignment(.center)
                .padding(.top, 20)
                
                // Preview da imagem
                Button {
                    showActionSheet = true
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white.opacity(0.6))
                            .frame(width: imageSize, height: imageSize)
                            .overlay {
                                if let data = selectedImageData, let uiImage = UIImage(data: data) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: imageSize, height: imageSize)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                } else {
                                    Image(.galery)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 50, height: 50)
                                        .accessibilityHidden(true)
                                    
                                }
                            }
                    }
                }
                .accessibilityLabel(selectedImageData == nil ? "Selecione sua foto de perfil" : "Sua foto de perfil")
                .accessibilityHint(selectedImageData == nil ? "Abre um menu para tirar uma foto ou escolher na galeria." : "Toca para mudar a foto de perfil.")
                .confirmationDialog("Choose Photo", isPresented: $showActionSheet, titleVisibility: .visible) {
                    Button("Take Photo") {
                        authViewModel.requestCameraPermission { granted in
                            if granted {
                                showCamera = true
                            } else {
                                showPermissionAlert = true
                            }
                        }
                    }
                    .accessibilityLabel("Tirar Foto")
                    .accessibilityHint("Abre a câmera para tirar uma nova foto de perfil.")
                    
                    Button("Choose from Gallery") { showGallery = true }
                        .accessibilityLabel("Escolher da Galeria")
                        .accessibilityHint("Abre sua galeria de fotos para selecionar uma imagem.")
                    
                    Button("Cancel", role: .cancel) {}
                }
                .padding(.bottom, 40)
                
                Spacer()
                
                // Botão Next
                Button(action: {
                    guard let data = selectedImageData else { return }
                    isLoading = true
                    authViewModel.saveProfilePicAndProceed(data) { success in
                        isLoading = false
                        if success {
                            authViewModel.saveRecordStatus(status: true)
                            
                        } else {
                            showErrorAlert = true
                        }
                    }
                }) {
                    Text(isLoading ? "Saving..." : "Next")
                        .font(.archivo(18, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedImageData == nil || isLoading ? Color.gray.opacity(0.5) : Color.white)
                        .foregroundColor(selectedImageData == nil || isLoading ? Color.white : .primaryText)
                        .cornerRadius(20)
                        .padding(.horizontal, 24)
                }
                .disabled(selectedImageData == nil || isLoading)
                .padding(.bottom, 30)
                .accessibilityLabel(isLoading ? "Salvando" : "Próximo")
                .accessibilityHint(getButtonHint(hasImage: selectedImageData != nil, isLoading: isLoading))
                
            }
            .background {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
            }
            .navigationBarBackButtonHidden(true)
            .navigationDestination(isPresented: $navigateNext) {
                Text("Onboarding Complete!")
                    .font(.largeTitle)
                    .accessibilityLabel("Registro Concluído!")
                
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Unable to save your profile picture. Please try again.")
            }
            .alert("Error", isPresented: $showPermissionAlert) {
                Button("Open Settings") {
                    if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsURL)
                    }
                }
                .accessibilityLabel("Abrir Ajustes")
                
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Camera access is required to take a photo. Please enable it in Settings.")
            }
            
            // Abre a câmera
            .sheet(isPresented: $showCamera) {
                CameraPicker { image in
                    selectedImageData = image.jpegData(compressionQuality: 0.8)
                }
            }
            // Abre a galeria
            .photosPicker(isPresented: $showGallery, selection: $selectedItem, matching: .images, photoLibrary: .shared())
            .onChange(of: selectedItem) {
                Task {
                    if let data = try? await selectedItem?.loadTransferable(type: Data.self) {
                        selectedImageData = data
                    }
                }
            }
        }
    }
    func getButtonHint(hasImage: Bool, isLoading: Bool) -> String {
        if isLoading {
            return "Sua foto está sendo enviada. Aguarde..."
        } else if !hasImage {
            return "Desabilitado. Por favor, selecione uma foto para continuar."
        } else {
            return "Salva a foto de perfil e avança para a conclusão do registro."
        }
    }
}
