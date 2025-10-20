//
//  VideoPlayerManager.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 16/10/25.
//


import SwiftUI
import AVKit

// MARK: - Video Player Manager
class VideoPlayerManager: ObservableObject {
    let player: AVPlayer
    @Published var isPlaying = false
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    @Published var isTrimming = false
    @Published var trimStart: Double = 0
    @Published var trimEnd: Double = 0
    @Published var thumbnails: [UIImage] = []
    
    private var timeObserver: Any?
    private var thumbnailGenerator: AVAssetImageGenerator?
    
    var formattedDuration: String {
        formatTime(duration)
    }
    
    var formattedCurrentTime: String {
        formatTime(currentTime)
    }
    
    init(videoURL: URL? = nil) {
        if let url = videoURL {
            self.player = AVPlayer(url: url)
            setupPlayer()
            generateThumbnails()
        } else {
            self.player = AVPlayer()
        }
    }
    
    deinit {
        if let observer = timeObserver {
            player.removeTimeObserver(observer)
        }
    }
    
    private func setupPlayer() {
        // Observar tempo atual
        timeObserver = player.addPeriodicTimeObserver(forInterval: CMTime(seconds: 0.1, preferredTimescale: 600), queue: .main) { [weak self] time in
            guard let self = self else { return }
            self.currentTime = time.seconds
        }
        
        // Obter duração do vídeo
        player.currentItem?.asset.loadValuesAsynchronously(forKeys: ["duration"]) { [weak self] in
            DispatchQueue.main.async {
                if let duration = self?.player.currentItem?.duration {
                    let seconds = CMTimeGetSeconds(duration)
                    self?.duration = seconds.isNaN ? 0 : seconds
                    self?.trimEnd = self?.duration ?? 0
                }
            }
        }
    }
    
    func playPause() {
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
        isPlaying.toggle()
    }
    
    func seek(to time: Double) {
        let targetTime = CMTime(seconds: time, preferredTimescale: 600)
        player.seek(to: targetTime, toleranceBefore: .zero, toleranceAfter: .zero)
    }
    
    func generateThumbnails() {
        guard let asset = player.currentItem?.asset else { return }
        
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = .zero
        generator.maximumSize = CGSize(width: 100, height: 60)
        
        self.thumbnailGenerator = generator
        
        let duration = asset.duration.seconds
        guard duration > 0 else { return }
        
        let numberOfThumbnails = 10
        let interval = duration / Double(numberOfThumbnails)
        
        var times: [NSValue] = []
        for i in 0..<numberOfThumbnails {
            let time = CMTime(seconds: Double(i) * interval, preferredTimescale: 600)
            times.append(NSValue(time: time))
        }
        
        thumbnails = [] // Reset thumbnails
        
        generator.generateCGImagesAsynchronously(forTimes: times) { [weak self] requestedTime, cgImage, actualTime, result, error in
            guard let self = self, let cgImage = cgImage, result == .succeeded else { return }
            
            DispatchQueue.main.async {
                let uiImage = UIImage(cgImage: cgImage)
                self.thumbnails.append(uiImage)
            }
        }
    }
    
    private func formatTime(_ time: Double) -> String {
        guard !time.isNaN && !time.isInfinite else { return "00:00" }
        
        let totalSeconds = Int(time)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Custom Video Player View
struct CustomVideoPlayerView: View {
    @ObservedObject var playerManager: VideoPlayerManager
    
    var body: some View {
        ZStack {
            VideoPlayer(player: playerManager.player)
                .disabled(true)
                .overlay(
                    // Overlay para capturar toques
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            playerManager.playPause()
                        }
                )
            
            // Botão de play customizado
            if !playerManager.isPlaying {
                Button {
                    playerManager.playPause()
                } label: {
                    Image(systemName: "play.circle.fill")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.ourWhite)
                        .opacity(0.8)
                }
            }
        }
    }
}

// MARK: - Video Timeline View
struct VideoTimelineView: View {
    @ObservedObject var playerManager: VideoPlayerManager
    @State private var timelineWidth: CGFloat = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Barra de progresso com thumbnails
            ZStack(alignment: .leading) {
                // Background da timeline
                Rectangle()
                    .fill(Color.ourWhite.opacity(0.2))
                    .frame(height: 50)
                    .cornerRadius(8)
                
                // Thumbnails
                if !playerManager.thumbnails.isEmpty {
                    HStack(spacing: 0) {
                        ForEach(Array(playerManager.thumbnails.enumerated()), id: \.offset) { index, thumbnail in
                            Image(uiImage: thumbnail)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: timelineWidth / CGFloat(playerManager.thumbnails.count), height: 50)
                                .clipped()
                        }
                    }
                    .cornerRadius(8)
                }
                
                // Progresso atual
                Rectangle()
                    .fill(Color.ourWhite.opacity(0.6))
                    .frame(width: progressWidth, height: 50)
                    .cornerRadius(8)
                
                // Indicador de tempo atual
                Circle()
                    .fill(Color.ourWhite)
                    .frame(width: 16, height: 16)
                    .shadow(radius: 2)
                    .offset(x: progressWidth - 8)
            }
            .frame(height: 50)
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .onAppear {
                            timelineWidth = geometry.size.width
                        }
                        .onChange(of: geometry.size.width) { newWidth in
                            timelineWidth = newWidth
                        }
                }
            )
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let percentage = min(max(0, value.location.x / timelineWidth), 1)
                        let newTime = percentage * playerManager.duration
                        playerManager.seek(to: newTime)
                    }
            )
            
            // Tempo atual e total
            HStack {
                Text(playerManager.formattedCurrentTime)
                    .foregroundColor(.ourWhite)
                    .font(.system(size: 12, weight: .medium))
                
                Spacer()
                
                Text(playerManager.formattedDuration)
                    .foregroundColor(.ourWhite)
                    .font(.system(size: 12, weight: .medium))
            }
        }
    }
    
    private var progressWidth: CGFloat {
        guard playerManager.duration > 0 else { return 0 }
        let progress = playerManager.currentTime / playerManager.duration
        return CGFloat(progress) * timelineWidth
    }
}

// MARK: - Video Trim View
struct VideoTrimView: View {
    @ObservedObject var playerManager: VideoPlayerManager
    @Environment(\.dismiss) private var dismiss
    @State private var timelineWidth: CGFloat = 0
    @State private var isDraggingStart = false
    @State private var isDraggingEnd = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Preview do vídeo durante o recorte
                CustomVideoPlayerView(playerManager: playerManager)
                    .frame(height: 200)
                    .cornerRadius(12)
                    .padding(.horizontal)
                
                Text("Arraste as alças para recortar o vídeo")
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                
                // Timeline de recorte
                ZStack(alignment: .leading) {
                    // Background da timeline
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 60)
                        .cornerRadius(8)
                    
                    // Thumbnails
                    if !playerManager.thumbnails.isEmpty {
                        HStack(spacing: 0) {
                            ForEach(Array(playerManager.thumbnails.enumerated()), id: \.offset) { index, thumbnail in
                                Image(uiImage: thumbnail)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: timelineWidth / CGFloat(playerManager.thumbnails.count), height: 60)
                                    .clipped()
                            }
                        }
                        .cornerRadius(8)
                    }
                    
                    // Área selecionada
                    Rectangle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: trimSelectionWidth)
                        .offset(x: trimSelectionOffset)
                        .cornerRadius(6)
                    
                    // Alça de início
                    trimHandle(isStart: true)
                        .offset(x: trimStartHandleOffset)
                        .gesture(
                            DragGesture()
                                .onChanged { _ in isDraggingStart = true }
                                .onChanged { value in
                                    updateTrimStart(value: value)
                                }
                                .onEnded { _ in isDraggingStart = false }
                        )
                    
                    // Alça de fim
                    trimHandle(isStart: false)
                        .offset(x: trimEndHandleOffset)
                        .gesture(
                            DragGesture()
                                .onChanged { _ in isDraggingEnd = true }
                                .onChanged { value in
                                    updateTrimEnd(value: value)
                                }
                                .onEnded { _ in isDraggingEnd = false }
                        )
                }
                .frame(height: 60)
                .padding(.horizontal)
                .background(
                    GeometryReader { geometry in
                        Color.clear
                            .onAppear {
                                timelineWidth = geometry.size.width
                            }
                            .onChange(of: geometry.size.width) { newWidth in
                                timelineWidth = newWidth
                            }
                    }
                )
                
                // Informações de tempo
                VStack(spacing: 16) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("INÍCIO")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(formatTime(playerManager.trimStart))
                                .font(.system(.body, design: .monospaced))
                                .fontWeight(.medium)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            Text("FIM")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(formatTime(playerManager.trimEnd))
                                .font(.system(.body, design: .monospaced))
                                .fontWeight(.medium)
                        }
                    }
                    
                    Divider()
                    
                    HStack {
                        Text("Duração do recorte:")
                            .foregroundColor(.secondary)
                        Text(formatTime(playerManager.trimEnd - playerManager.trimStart))
                            .font(.system(.body, design: .monospaced))
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                Button {
                    applyTrim()
                    dismiss()
                } label: {
                    Text("Aplicar Recorte")
                        .font(.headline)
                        .foregroundColor(.ourWhite)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Recortar Vídeo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                // Inicializar valores de trim se necessário
                if playerManager.trimEnd == 0 {
                    playerManager.trimEnd = playerManager.duration
                }
            }
        }
    }
    
    private func trimHandle(isStart: Bool) -> some View {
        ZStack {
            Rectangle()
                .fill(Color.blue)
                .frame(width: 4, height: 70)
            
            Circle()
                .fill(Color.blue)
                .frame(width: 24, height: 24)
                .overlay(
                    Image(systemName: isStart ? "line.horizontal.3" : "line.horizontal.3")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.ourWhite)
                )
                .offset(y: isStart ? -35 : 35)
        }
    }
    
    private var trimSelectionWidth: CGFloat {
        let totalDuration = playerManager.duration
        guard totalDuration > 0 else { return 0 }
        let trimDuration = playerManager.trimEnd - playerManager.trimStart
        return CGFloat(trimDuration / totalDuration) * timelineWidth
    }
    
    private var trimSelectionOffset: CGFloat {
        let totalDuration = playerManager.duration
        guard totalDuration > 0 else { return 0 }
        return CGFloat(playerManager.trimStart / totalDuration) * timelineWidth
    }
    
    private var trimStartHandleOffset: CGFloat {
        let totalDuration = playerManager.duration
        guard totalDuration > 0 else { return 0 }
        return CGFloat(playerManager.trimStart / totalDuration) * timelineWidth - 2
    }
    
    private var trimEndHandleOffset: CGFloat {
        let totalDuration = playerManager.duration
        guard totalDuration > 0 else { return 0 }
        return CGFloat(playerManager.trimEnd / totalDuration) * timelineWidth - 2
    }
    
    private func updateTrimStart(value: DragGesture.Value) {
        let totalDuration = playerManager.duration
        guard totalDuration > 0 else { return }
        
        let newPosition = value.location.x
        let percentage = max(0, min(newPosition / timelineWidth, 1))
        let newTime = percentage * totalDuration
        
        // Garantir que o início não passe do fim (mínimo 0.1 segundos de diferença)
        playerManager.trimStart = min(newTime, playerManager.trimEnd - 0.1)
        
        // Buscar para o tempo atual durante o arraste
        if !isDraggingEnd {
            playerManager.seek(to: playerManager.trimStart)
        }
    }
    
    private func updateTrimEnd(value: DragGesture.Value) {
        let totalDuration = playerManager.duration
        guard totalDuration > 0 else { return }
        
        let newPosition = value.location.x
        let percentage = max(0, min(newPosition / timelineWidth, 1))
        let newTime = percentage * totalDuration
        
        // Garantir que o fim não passe do início (mínimo 0.1 segundos de diferença)
        playerManager.trimEnd = max(newTime, playerManager.trimStart + 0.1)
        
        // Buscar para o tempo atual durante o arraste
        if !isDraggingStart {
            playerManager.seek(to: playerManager.trimEnd)
        }
    }
    
    private func formatTime(_ time: Double) -> String {
        guard !time.isNaN && !time.isInfinite else { return "00:00" }
        
        let totalSeconds = Int(time)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    private func applyTrim() {
        // Aqui você implementaria a lógica para exportar o vídeo recortado
        // usando AVAssetExportSession
        print("Aplicando recorte: \(playerManager.trimStart)s - \(playerManager.trimEnd)s")
        
        // Por enquanto, apenas busca para o início do recorte
        playerManager.seek(to: playerManager.trimStart)
    }
}
