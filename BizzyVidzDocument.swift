import SwiftUI
import UniformTypeIdentifiers
import CoreMedia

struct BizzyVidzDocument: FileDocument {
    var project: Project
    
    init(project: Project = Project()) {
        self.project = project
        print("📄 Initializing new document with project: \(project.name)")
        print("   Timeline duration: \(project.timeline.duration.seconds)")
        print("   Video tracks: \(project.timeline.videoTracks.count)")
        print("   Audio tracks: \(project.timeline.audioTracks.count)")
    }
    
    static var readableContentTypes: [UTType] { [.bizzyVidzProject] }
    static var writableContentTypes: [UTType] { [.bizzyVidzProject] }
    
    init(configuration: ReadConfiguration) throws {
        print("📂 Reading document from file")
        
        guard let data = configuration.file.regularFileContents else {
            print("❌ No file contents")
            throw CocoaError(.fileReadCorruptFile)
        }
        
        print("📦 File size: \(data.count) bytes")
        
        // Print first 100 bytes as hex for debugging
        let hexString = data.prefix(100).map { String(format: "%02x", $0) }.joined()
        print("First 100 bytes (hex): \(hexString)")
        
        // Try to decode as string first to see if it's valid JSON
        if let jsonString = String(data: data, encoding: .utf8) {
            print("JSON content preview: \(jsonString.prefix(500))")
        } else {
            print("⚠️ Data is not valid UTF-8 string")
        }
        
        do {
            let decoder = JSONDecoder()
            self.project = try decoder.decode(Project.self, from: data)
            print("✅ Successfully decoded project: \(project.name)")
            print("   Clips: \(project.timeline.videoTracks.first?.clips.count ?? 0) video clips")
        } catch {
            print("❌ Failed to decode: \(error)")
            if let decodingError = error as? DecodingError {
                switch decodingError {
                case .keyNotFound(let key, let context):
                    print("   Key not found: \(key)")
                    print("   Context: \(context.debugDescription)")
                case .typeMismatch(let type, let context):
                    print("   Type mismatch: expected \(type)")
                    print("   Context: \(context.debugDescription)")
                case .valueNotFound(let type, let context):
                    print("   Value not found: \(type)")
                    print("   Context: \(context.debugDescription)")
                case .dataCorrupted(let context):
                    print("   Data corrupted: \(context.debugDescription)")
                @unknown default:
                    print("   Unknown decoding error")
                }
            }
            throw CocoaError(.fileReadCorruptFile)
        }
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        print("💾 Saving document: \(project.name)")
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(project)
            print("✅ Encoded project size: \(data.count) bytes")
            
            // Verify we can decode what we just encoded
            do {
                let decoded = try JSONDecoder().decode(Project.self, from: data)
                print("✅ Save verification: Successfully decoded saved data")
                print("   Clips count: \(decoded.timeline.videoTracks.first?.clips.count ?? 0)")
            } catch {
                print("⚠️ Warning: Saved data cannot be decoded: \(error)")
            }
            
            // Save to a test file to verify
            let testPath = FileManager.default.temporaryDirectory.appendingPathComponent("test_save_verify.bizzyvidz")
            try data.write(to: testPath)
            print("📁 Test file written to: \(testPath.path)")
            
            return FileWrapper(regularFileWithContents: data)
        } catch {
            print("❌ Failed to encode: \(error)")
            throw error
        }
    }
}
