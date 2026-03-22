import Foundation
import CoreMedia
import CoreGraphics
import SwiftUI

struct Clip: Identifiable, Codable {
    let id: UUID
    var sourceURL: URL
    var startTime: CMTime
    var duration: CMTime
    var sourceStartTime: CMTime
    var sourceDuration: CMTime
    var transform: VideoTransform
    var volume: Float
    var audioPitchShift: Float?
    var audioTimeStretchCurve: [CGPoint]?
    var zIndex: Int
    
    enum CodingKeys: String, CodingKey {
        case id
        case sourceURL
        case startTime
        case duration
        case sourceStartTime
        case sourceDuration
        case transform
        case volume
        case audioPitchShift
        case audioTimeStretchCurve
        case zIndex
    }
    
    enum MediaType {
        case video, audio, both
    }
    
    var mediaType: MediaType {
        let ext = sourceURL.pathExtension.lowercased()
        if ["mp4", "mov", "m4v", "avi", "mkv"].contains(ext) {
            return .both
        } else if ["mp3", "wav", "m4a", "aiff", "flac"].contains(ext) {
            return .audio
        }
        return .video
    }
    
    init(sourceURL: URL, startTime: CMTime = .zero, duration: CMTime = .zero,
         sourceStartTime: CMTime = .zero, sourceDuration: CMTime = .zero) {
        self.id = UUID()
        self.sourceURL = sourceURL
        self.startTime = startTime
        self.duration = duration
        self.sourceStartTime = sourceStartTime
        self.sourceDuration = sourceDuration
        self.transform = VideoTransform()
        self.volume = 1.0
        self.audioPitchShift = nil
        self.audioTimeStretchCurve = nil
        self.zIndex = 0
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        sourceURL = try container.decode(URL.self, forKey: .sourceURL)
        startTime = try container.decode(CMTime.self, forKey: .startTime)
        duration = try container.decode(CMTime.self, forKey: .duration)
        sourceStartTime = try container.decode(CMTime.self, forKey: .sourceStartTime)
        sourceDuration = try container.decode(CMTime.self, forKey: .sourceDuration)
        transform = try container.decode(VideoTransform.self, forKey: .transform)
        volume = try container.decode(Float.self, forKey: .volume)
        audioPitchShift = try container.decodeIfPresent(Float.self, forKey: .audioPitchShift)
        audioTimeStretchCurve = try container.decodeIfPresent([CGPoint].self, forKey: .audioTimeStretchCurve)
        zIndex = try container.decode(Int.self, forKey: .zIndex)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(sourceURL, forKey: .sourceURL)
        try container.encode(startTime, forKey: .startTime)
        try container.encode(duration, forKey: .duration)
        try container.encode(sourceStartTime, forKey: .sourceStartTime)
        try container.encode(sourceDuration, forKey: .sourceDuration)
        try container.encode(transform, forKey: .transform)
        try container.encode(volume, forKey: .volume)
        try container.encodeIfPresent(audioPitchShift, forKey: .audioPitchShift)
        try container.encodeIfPresent(audioTimeStretchCurve, forKey: .audioTimeStretchCurve)
        try container.encode(zIndex, forKey: .zIndex)
    }
}

struct VideoTransform: Codable {
    var position: CGPoint
    var scale: CGFloat
    var rotation: Angle
    var opacity: CGFloat
    var anchorPoint: CGPoint
    var cropRect: CGRect?
    
    enum CodingKeys: String, CodingKey {
        case position
        case scale
        case rotation
        case opacity
        case anchorPoint
        case cropRect
    }
    
    init() {
        self.position = .zero
        self.scale = 1.0
        self.rotation = .zero
        self.opacity = 1.0
        self.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        self.cropRect = nil
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        position = try container.decode(CGPoint.self, forKey: .position)
        scale = try container.decode(CGFloat.self, forKey: .scale)
        rotation = try container.decode(Angle.self, forKey: .rotation)
        opacity = try container.decode(CGFloat.self, forKey: .opacity)
        anchorPoint = try container.decode(CGPoint.self, forKey: .anchorPoint)
        cropRect = try container.decodeIfPresent(CGRect.self, forKey: .cropRect)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(position, forKey: .position)
        try container.encode(scale, forKey: .scale)
        try container.encode(rotation, forKey: .rotation)
        try container.encode(opacity, forKey: .opacity)
        try container.encode(anchorPoint, forKey: .anchorPoint)
        try container.encodeIfPresent(cropRect, forKey: .cropRect)
    }
    
    mutating func reset() {
        position = .zero
        scale = 1.0
        rotation = .zero
        opacity = 1.0
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        cropRect = nil
    }
}

// Make Angle Codable
extension Angle: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let radians = try container.decode(Double.self)
        self.init(radians: radians)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(radians)
    }
}

// Make CGPoint Codable
extension CGPoint: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let x = try container.decode(CGFloat.self, forKey: .x)
        let y = try container.decode(CGFloat.self, forKey: .y)
        self.init(x: x, y: y)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(x, forKey: .x)
        try container.encode(y, forKey: .y)
    }
    
    enum CodingKeys: String, CodingKey {
        case x, y
    }
}

// Make CGRect Codable
extension CGRect: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let origin = try container.decode(CGPoint.self, forKey: .origin)
        let size = try container.decode(CGSize.self, forKey: .size)
        self.init(origin: origin, size: size)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(origin, forKey: .origin)
        try container.encode(size, forKey: .size)
    }
    
    enum CodingKeys: String, CodingKey {
        case origin, size
    }
}
