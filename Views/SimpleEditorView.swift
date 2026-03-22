import SwiftUI
import UniformTypeIdentifiers

struct SimpleEditorView: View {
    @Binding var document: SimpleDocument
    @State private var showingImporter = false
    
    var body: some View {
        VStack {
            Text("BizzyVidz - Simple Test")
                .font(.title)
                .padding()
            
            Text("Project: \(document.project.name)")
                .padding()
            
            if document.project.clips.isEmpty {
                Text("No clips added yet")
                    .foregroundColor(.gray)
                    .padding()
            } else {
                List(document.project.clips) { clip in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(clip.sourceURL.lastPathComponent)
                            .font(.headline)
                        HStack {
                            Text("Pos: (\(String(format: "%.2f", clip.positionX)), \(String(format: "%.2f", clip.positionY)))")
                            Text("Scale: \(String(format: "%.2f", clip.scale))")
                            Text("Rot: \(String(format: "%.0f", clip.rotation))°")
                        }
                        .font(.caption)
                        .foregroundColor(.gray)
                    }
                    .padding(4)
                }
            }
            
            Button(action: addClip) {
                Label("Add Clip", systemImage: "plus")
            }
            .padding()
            
            Text("Try: File → Save (⌘S) to save the project")
                .font(.caption)
                .foregroundColor(.gray)
                .padding()
        }
        .frame(minWidth: 600, minHeight: 400)
        .padding()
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
                // Start accessing the security-scoped resource
                let didStartAccessing = url.startAccessingSecurityScopedResource()
                defer {
                    if didStartAccessing {
                        url.stopAccessingSecurityScopedResource()
                    }
                }
                
                DispatchQueue.main.async {
                    let clip = SimpleClip(sourceURL: url)
                    document.project.clips.append(clip)
                    print("✅ Added clip: \(url.lastPathComponent)")
                }
            }
        }
    }
}
