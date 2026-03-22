import Foundation
import SwiftUI
import UniformTypeIdentifiers

// Simplified project for testing
struct SimpleProject: Codable {
    var name: String
    var clips: [SimpleClip]
    
    init(name: String = "Test Project") {
        self.name = name
        self.clips = []
    }
}

struct SimpleClip: Codable, Identifiable {
    let id: UUID
    var sourceURL: URL
    var positionX: Double
    var positionY: Double
    var scale: Double
    var rotation: Double
    
    enum CodingKeys: String, CodingKey {
        case id
        case sourceURL
        case positionX
        case positionY
        case scale
        case rotation
    }
    
    init(sourceURL: URL) {
        self.id = UUID()
        self.sourceURL = sourceURL
        self.positionX = 0
        self.positionY = 0
        self.scale = 1.0
        self.rotation = 0
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        sourceURL = try container.decode(URL.self, forKey: .sourceURL)
        positionX = try container.decode(Double.self, forKey: .positionX)
        positionY = try container.decode(Double.self, forKey: .positionY)
        scale = try container.decode(Double.self, forKey: .scale)
        rotation = try container.decode(Double.self, forKey: .rotation)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(sourceURL, forKey: .sourceURL)
        try container.encode(positionX, forKey: .positionX)
        try container.encode(positionY, forKey: .positionY)
        try container.encode(scale, forKey: .scale)
        try container.encode(rotation, forKey: .rotation)
    }
}
