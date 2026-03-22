import SwiftUI
import UniformTypeIdentifiers

struct SimpleDocument: FileDocument {
    var project: SimpleProject
    
    init(project: SimpleProject = SimpleProject()) {
        self.project = project
        print("📄 Created new SimpleDocument with project: \(project.name)")
    }
    
    static var readableContentTypes: [UTType] { [.bizzyVidzProject] }
    static var writableContentTypes: [UTType] { [.bizzyVidzProject] }
    
    init(configuration: ReadConfiguration) throws {
        print("📂 Reading SimpleDocument from file")
        guard let data = configuration.file.regularFileContents else {
            print("❌ No file contents")
            throw CocoaError(.fileReadCorruptFile)
        }
        
        do {
            let decoder = JSONDecoder()
            self.project = try decoder.decode(SimpleProject.self, from: data)
            print("✅ Successfully decoded SimpleProject: \(project.name)")
            print("   Clips count: \(project.clips.count)")
            
            // Verify each clip URL is accessible
            for clip in project.clips {
                let isReachable = FileManager.default.fileExists(atPath: clip.sourceURL.path)
                print("   Clip: \(clip.sourceURL.lastPathComponent) - reachable: \(isReachable)")
            }
        } catch {
            print("❌ Failed to decode: \(error)")
            throw CocoaError(.fileReadCorruptFile)
        }
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        print("💾 Saving SimpleDocument: \(project.name)")
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(project)
            print("✅ Encoded project size: \(data.count) bytes")
            
            // Print first 200 bytes of JSON for debugging
            if let jsonString = String(data: data, encoding: .utf8) {
                let preview = String(jsonString.prefix(200))
                print("JSON preview: \(preview)...")
            }
            
            return FileWrapper(regularFileWithContents: data)
        } catch {
            print("❌ Failed to encode: \(error)")
            if let encodingError = error as? EncodingError {
                switch encodingError {
                case .invalidValue(let value, let context):
                    print("   Invalid value: \(value)")
                    print("   Context: \(context.debugDescription)")
                    print("   Coding path: \(context.codingPath)")
                default:
                    print("   Other encoding error: \(encodingError)")
                }
            }
            throw error
        }
    }
}
