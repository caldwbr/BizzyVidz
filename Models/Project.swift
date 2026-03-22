import Foundation
import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static var bizzyVidzProject: UTType {
        UTType(exportedAs: "com.bizzyvidz.project")
    }
}

struct Project: Codable {
    var name: String
    var timeline: Timeline
    var videoSettings: VideoSettings
    var audioSettings: AudioSettings
    var createdAt: Date
    var modifiedAt: Date
    
    init(name: String = "Untitled Project") {
        self.name = name
        self.timeline = Timeline()
        self.videoSettings = VideoSettings()
        self.audioSettings = AudioSettings()
        self.createdAt = Date()
        self.modifiedAt = Date()
    }
}

struct VideoSettings: Codable {
    var width: Int = 1920
    var height: Int = 1080
    var frameRate: Double = 50
    var backgroundColor: CodableColor = .black
    
    var size: CGSize { CGSize(width: width, height: height) }
}

struct AudioSettings: Codable {
    var sampleRate: Double = 48000
    var masterVolume: Float = 1.0
}

struct CodableColor: Codable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double
    
    static var black: CodableColor { CodableColor(red: 0, green: 0, blue: 0, alpha: 1) }
    static var white: CodableColor { CodableColor(red: 1, green: 1, blue: 1, alpha: 1) }
    
    var color: Color { Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha) }
}
