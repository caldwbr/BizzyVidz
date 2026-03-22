import SwiftUI
import CoreMedia
import UniformTypeIdentifiers

struct MainEditorView: View {
    @Binding var document: BizzyVidzDocument
    @State private var selectedClipID: UUID?
    @State private var isWindowVisible = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Viewer area
            Rectangle()
                .fill(Color.black)
                .overlay(
                    VStack {
                        Text("Video Viewer")
                            .foregroundColor(.gray)
                            .font(.title2)
                        Text("Project: \(document.project.name)")
                            .foregroundColor(.gray)
                            .font(.caption)
                        if document.project.timeline.videoTracks.first?.clips.isEmpty == false {
                            Text("\(document.project.timeline.videoTracks.first?.clips.count ?? 0) clip(s) loaded")
                                .foregroundColor(.green)
                                .font(.caption)
                        }
                    }
                    .multilineTextAlignment(.center)
                )
                .frame(height: 300)
                .padding()
            
            Divider()
            
            // Timeline area
            VStack(alignment: .leading, spacing: 8) {
                Text("Timeline")
                    .font(.headline)
                    .padding(.horizontal)
                
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        let clips = document.project.timeline.videoTracks.first?.clips ?? []
                        if clips.isEmpty {
                            Text("No clips. Click + to add video/audio")
                                .foregroundColor(.gray)
                                .padding()
                        } else {
                            ForEach(clips, id: \.id) { clip in
                                ClipThumbnail(clip: clip)
                                    .onTapGesture {
                                        selectedClipID = clip.id
                                        print("Selected clip: \(clip.sourceURL.lastPathComponent)")
                                    }
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4)
                                            .stroke(selectedClipID == clip.id ? Color.yellow : Color.clear, lineWidth: 2)
                                    )
                            }
                        }
                    }
                    .padding()
                }
                .frame(height: 120)
                .background(Color(white: 0.15))
                .cornerRadius(8)
            }
            .padding()
            
            Divider()
            
            // Transform controls
            if let selectedClip = document.project.timeline.videoTracks.first?.clips.first(where: { $0.id == selectedClipID }) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Transform Controls")
                        .font(.headline)
                    
                    TransformControlsView(clip: selectedClip) { newTransform in
                        if let trackIndex = document.project.timeline.videoTracks.firstIndex(where: { $0.index == 0 }),
                           let clipIndex = document.project.timeline.videoTracks[trackIndex].clips.firstIndex(where: { $0.id == selectedClip.id }) {
                            document.project.timeline.videoTracks[trackIndex].clips[clipIndex].transform = newTransform
                            print("Updated transform: pos=\(newTransform.position), scale=\(newTransform.scale)")
                        }
                    }
                }
                .padding()
                .background(Color(white: 0.2))
                .cornerRadius(8)
                .padding()
            }
        }
        .frame(minWidth: 800, minHeight: 600)
        .onAppear {
            print("✅ MainEditorView appeared")
            print("   Document: \(document.project.name)")
            print("   Clips: \(document.project.timeline.videoTracks.first?.clips.count ?? 0)")
            isWindowVisible = true
        }
        .toolbar {
            ToolbarItemGroup {
                Button(action: addClip) {
                    Label("Add Clip", systemImage: "plus")
                }
                Button(action: exportVideo) {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
            }
        }
    }
    
    private func addClip() {
        let panel = NSOpenPanel()
        panel.title = "Import Media"
        panel.message = "Select a video or audio file"
        panel.allowedContentTypes = [.video, .audio, .movie, .mpeg4Movie]
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        
        panel.begin { response in
            if response == .OK, let url = panel.url {
                // Start accessing security-scoped resource
                let didStartAccessing = url.startAccessingSecurityScopedResource()
                
                DispatchQueue.main.async {
                    let clip = Clip(
                        sourceURL: url,
                        startTime: CMTime(seconds: self.document.project.timeline.duration.seconds, preferredTimescale: 50000),
                        duration: CMTime(seconds: 5, preferredTimescale: 50000),
                        sourceStartTime: .zero,
                        sourceDuration: CMTime(seconds: 5, preferredTimescale: 50000)
                    )
                    self.document.project.timeline.addVideoClip(clip)
                    print("✅ Added clip: \(url.lastPathComponent)")
                    
                    if didStartAccessing {
                        url.stopAccessingSecurityScopedResource()
                    }
                }
            }
        }
    }
    
    private func exportVideo() {
        print("Export triggered")
        NotificationCenter.default.post(name: .exportVideo, object: nil)
    }
}

struct ClipThumbnail: View {
    let clip: Clip
    
    var body: some View {
        VStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.blue)
                .frame(width: 100, height: 70)
                .overlay(
                    VStack(spacing: 2) {
                        Image(systemName: "video")
                            .foregroundColor(.white)
                        Text(clip.sourceURL.lastPathComponent.prefix(12))
                            .font(.caption2)
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                )
            
            Text(String(format: "%.1fs", clip.duration.seconds))
                .font(.caption2)
                .foregroundColor(.white)
        }
        .frame(width: 100)
    }
}

struct TransformControlsView: View {
    let clip: Clip
    let updateTransform: (VideoTransform) -> Void
    
    @State private var positionX: Double
    @State private var positionY: Double
    @State private var scale: Double
    @State private var rotation: Double
    
    init(clip: Clip, updateTransform: @escaping (VideoTransform) -> Void) {
        self.clip = clip
        self.updateTransform = updateTransform
        _positionX = State(initialValue: Double(clip.transform.position.x))
        _positionY = State(initialValue: Double(clip.transform.position.y))
        _scale = State(initialValue: Double(clip.transform.scale))
        _rotation = State(initialValue: clip.transform.rotation.degrees)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Position X:")
                    .frame(width: 80, alignment: .leading)
                Slider(value: $positionX, in: -1...1, step: 0.01)
                Text(String(format: "%.2f", positionX))
                    .frame(width: 40)
                    .monospaced()
            }
            
            HStack {
                Text("Position Y:")
                    .frame(width: 80, alignment: .leading)
                Slider(value: $positionY, in: -1...1, step: 0.01)
                Text(String(format: "%.2f", positionY))
                    .frame(width: 40)
                    .monospaced()
            }
            
            HStack {
                Text("Scale:")
                    .frame(width: 80, alignment: .leading)
                Slider(value: $scale, in: 0.1...3, step: 0.01)
                Text(String(format: "%.2f", scale))
                    .frame(width: 40)
                    .monospaced()
            }
            
            HStack {
                Text("Rotation:")
                    .frame(width: 80, alignment: .leading)
                Slider(value: $rotation, in: -180...180, step: 1)
                Text(String(format: "%.0f°", rotation))
                    .frame(width: 40)
                    .monospaced()
            }
            
            Button("Reset Transform") {
                positionX = 0
                positionY = 0
                scale = 1
                rotation = 0
                var newTransform = VideoTransform()
                newTransform.reset()
                updateTransform(newTransform)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .onChange(of: positionX) { _ in updateTransformFromState() }
        .onChange(of: positionY) { _ in updateTransformFromState() }
        .onChange(of: scale) { _ in updateTransformFromState() }
        .onChange(of: rotation) { _ in updateTransformFromState() }
    }
    
    private func updateTransformFromState() {
        var newTransform = VideoTransform()
        newTransform.position = CGPoint(x: positionX, y: positionY)
        newTransform.scale = scale
        newTransform.rotation = Angle(degrees: rotation)
        newTransform.opacity = clip.transform.opacity
        newTransform.anchorPoint = clip.transform.anchorPoint
        updateTransform(newTransform)
    }
}
