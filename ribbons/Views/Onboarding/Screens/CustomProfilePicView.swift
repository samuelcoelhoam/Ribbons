//
//  CustomProfilePicView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/08/25.
//

import SwiftUI
import PhotosUI

struct CustomProfilePicView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    @State private var isLoading = false
    @State private var showErrorAlert = false
    @State private var showPermissionAlert = false
    @State private var navigateNext = false
    
    // Controle de escolha de imagem
    @State private var showActionSheet = false
    @State private var showCamera = false
    @State private var showGallery = false
    
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                
                Text("Choose a profile picture")
                    .font(.title)
                    .bold()
                    .padding(.bottom, 20)
                
                // Preview da imagem selecionada
                if let data = selectedImageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 200, height: 200)
                        .clipShape(Circle())
                        .shadow(radius: 5)
                        .padding(.bottom, 20)
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .overlay(Text("No Image").foregroundColor(.gray))
                        .padding(.bottom, 20)
                }
                
                // Botão para escolher imagem (câmera ou galeria)
                Button {
                    showActionSheet = true
                } label: {
                    Text("Choose Photo")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                }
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
                    Button("Choose from Gallery") { showGallery = true }
                    Button("Cancel", role: .cancel) {}
                }
                
                Spacer()
                
                // Botão Next
                Button(action: {
                    isLoading = true
                    authViewModel.saveProfilePicAndProceed(selectedImageData!) { success in
                        isLoading = false
                        if success {
                            authViewModel.hasUserRecord = true
                        } else {
                            showErrorAlert = true
                        }
                    }
                }) {
                    Text(isLoading ? "Saving..." : "Next")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedImageData == nil || isLoading ? Color.gray.opacity(0.5) : Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                }
                .disabled(selectedImageData == nil || isLoading)
                .padding(.bottom, 20)
            }
            .navigationBarBackButtonHidden(true)
            .navigationDestination(isPresented: $navigateNext) {
                Text("Onboarding Complete!")
                    .font(.largeTitle)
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
}

#Preview {
    CustomProfilePicView(authViewModel: AuthViewModel())
}

// MARK: - Wrapper para câmera
struct CameraPicker: UIViewControllerRepresentable {
    @Environment(\.dismiss) var dismiss
    var onImagePicked: (UIImage) -> Void
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.onImagePicked(image)
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
