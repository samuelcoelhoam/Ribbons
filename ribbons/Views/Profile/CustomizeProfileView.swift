//
//  CustomizeProfileView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/09/25.
//

import SwiftUI
import CloudKit
import PhotosUI

struct CustomizeProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var userRepository: UserRepository
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    @State private var isLoading = false
    @State private var showErrorAlert = false
    @State private var showPermissionAlert = false
    @State private var navigateNext = false
    
    @State private var showActionSheet = false
    @State private var showCamera = false
    @State private var showGallery = false
    
    @State var toast: Toast? = nil
    
    let user: User
    
    @State private var name: String
    @State private var isModified = false
    
    init(user: User) {
        self.user = user
        if let name = user.name {
            _name = State(initialValue: name)
        } else {
            _name = State(initialValue: "")
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 0) {
                    // Top Bar
                    HStack {
                        BackButton()
                            .accessibilityLabel("Back button")
                            .accessibilityHint("Double tap to go back")
                        Spacer()
                    }
                    .padding(.horizontal)
                    .overlay {
                        Text("Profile")
                            .font(.archivo(16, weight: .semiBold))
                            .foregroundStyle(.secondaryText)
                            .padding(.trailing, 10)
                    }
                    .padding(.top, 8)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Profile customization screen")
                    
                    Spacer(minLength: 150)
                    
                    VStack(spacing: 24) {
                        // Foto centralizada
                        ZStack(alignment: .bottomTrailing) {
                            if let data = selectedImageData, let image = UIImage(data: data) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 150, height: 150)
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                    .accessibilityLabel("Selected profile picture")
                            } else if let profilePic = user.profilePic {
                                Image(uiImage: profilePic)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 150, height: 150)
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                    .accessibilityLabel("Current profile picture")
                            } else {
                                Image(systemName: "person.crop.square.fill")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 150, height: 150)
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                    .foregroundStyle(.accent.opacity(0.5))
                                    .accessibilityLabel("Default profile picture")
                            }
                            
                            Button {
                                showActionSheet = true
                                print("editar foto")
                            } label: {
                                CircleIcon(image: Image(systemName: "pencil"), background: Color.ourWhite.opacity(0.8))
                                    .foregroundStyle(.primaryText)
                            }
                            .padding(-10)
                            .accessibilityLabel("Edit profile picture")
                            .accessibilityHint("Double tap to change your profile picture")
                        }
                        .frame(maxWidth: .infinity)
                        

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Name")
                                .font(.archivo(14, weight: .medium))
                                .foregroundStyle(.secondaryText)
                                .accessibilityAddTraits(.isStaticText)
                            
                            TextField("", text: $name)
                                .font(.archivo(16, weight: .medium))
                                .foregroundStyle(.terciaryText)
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .foregroundStyle(.ourWhite)
                                )
                                .accessibilityLabel("Name field")
                                .accessibilityHint("Enter your name")
                                .accessibilityValue(name.isEmpty ? "Empty" : name)
                                .onChange(of: name) {oldValue, newValue in
                                    isModified = (newValue != user.name)
                                }
                        }
                        .padding(.horizontal, 45)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("Name input section")
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.top, 20)
                    
                    VStack {
                        Button {
                            isLoading = true
                            
                            // Salvar nome
                            authViewModel.saveNameAndProceed(name) { success in
                                if !success {
                                    showErrorAlert = true
                                } else {
                                    toast = Toast(style: .success, message: "Your profile was updated!")
                                    authViewModel.saveRecordStatus(status: true)
                                    userRepository.refreshCurrentUser { _ in }
                                }
                                
                                // Salvar foto se tiver
                                if let data = selectedImageData {
                                    authViewModel.saveProfilePicAndProceed(data) { success in
                                        isLoading = false
                                        if success {
                                            authViewModel.saveRecordStatus(status: true)
                                            userRepository.refreshCurrentUser { _ in }
                                        } else {
                                            showErrorAlert = true
                                        }
                                    }
                                } else {
                                    isLoading = false
                                }
                            }
                            
                            isModified = false
                            
                        } label: {
                            Text("Save")
                                .font(.archivo(18, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(isModified ? Color.ourWhite : Color.gray.opacity(0.3))
                                .foregroundColor(isModified ? Color.primaryText : Color.ourWhite)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(!isModified)
                        .padding(.horizontal, 45)
                        .padding(.bottom, 20)
                        .accessibilityLabel("Save profile changes")
                        .accessibilityHint(isModified ? "Double tap to save your profile changes" : "Save button disabled until changes are made")
                        .accessibilityAddTraits(.isButton)
                        .accessibilityRemoveTraits(!isModified ? .isButton : [])
                    }
                }
                .background(
                    Image(.backgroundStandard)
                        .resizable()
                        .ignoresSafeArea()
                        .scaledToFill()
                        .accessibilityHidden(true)
                )
                
                .sheet(isPresented: $showCamera) {
                    CameraPicker { image in
                        selectedImageData = image.jpegData(compressionQuality: 0.8)
                    }
                    .accessibilityLabel("Camera picker")
                }
                // Abre a galeria
                .photosPicker(isPresented: $showGallery, selection: $selectedItem, matching: .images, photoLibrary: .shared())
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
                    .accessibilityLabel("Take photo with camera")
                    Button("Choose from Gallery") { showGallery = true }
                        .accessibilityLabel("Choose photo from gallery")
                    Button("Cancel", role: .cancel) {}
                        .accessibilityLabel("Cancel photo selection")
                }
                .accessibilityLabel("Photo selection options")
                .alert("Error", isPresented: $showErrorAlert) {
                    Button("OK", role: .cancel) {}
                        .accessibilityLabel("OK")
                } message: {
                    Text("Unable to save your profile picture. Please try again.")
                }
                .accessibilityLabel("Profile save error")
                .alert("Error", isPresented: $showPermissionAlert) {
                    Button("Open Settings") {
                        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(settingsURL)
                        }
                    }
                    .accessibilityLabel("Open settings to enable camera access")
                    Button("Cancel", role: .cancel) {}
                    .accessibilityLabel("Cancel and stay in app")
                } message: {
                    Text("Camera access is required to take a photo. Please enable it in Settings.")
                }
                .accessibilityLabel("Camera permission required")
                .padding(.bottom, 40)
                .onChange(of: selectedItem) {
                    Task {
                        if let data = try? await selectedItem?.loadTransferable(type: Data.self) {
                            selectedImageData = data
                            isModified = true
                        }
                    }
                }
            }
            .navigationBarBackButtonHidden()
            .modifier(ToastModifier(toast: $toast))
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Profile customization screen")
        }
    }
}

#Preview {
    CustomizeProfileView(user: User(
        userId: CKRecord.ID().recordName,
        email: "test@example.com",
        name: "Sabrina",
        profilePic: UIImage(named: "music-ShortNSweet"),
        interests: []
    ))
}


#Preview {
    CustomizeProfileView(user: User(
        userId: CKRecord.ID().recordName,
        email: "test@example.com",
        name: "Sabrina",
        profilePic: UIImage(systemName: "person.crop.circle")!,
        interests: []
    ))
}
