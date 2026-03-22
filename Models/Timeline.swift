import Foundation
import CoreMedia

struct Timeline: Codable {
    var videoTracks: [VideoTrack]
    var audioTracks: [AudioTrack]
    var duration: CMTime
    var fps: Double = 50
    
    enum CodingKeys: String, CodingKey {
        case videoTracks
        case audioTracks
        case duration
        case fps
    }
    
    init() {
        self.videoTracks = [VideoTrack(index: 0)]
        self.audioTracks = [AudioTrack(index: 0)]
        self.duration = .zero
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        videoTracks = try container.decode([VideoTrack].self, forKey: .videoTracks)
        audioTracks = try container.decode([AudioTrack].self, forKey: .audioTracks)
        duration = try container.decode(CMTime.self, forKey: .duration)
        fps = try container.decode(Double.self, forKey: .fps)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(videoTracks, forKey: .videoTracks)
        try container.encode(audioTracks, forKey: .audioTracks)
        try container.encode(duration, forKey: .duration)
        try container.encode(fps, forKey: .fps)
    }
    
    mutating func addVideoClip(_ clip: Clip, at trackIndex: Int = 0) {
        while videoTracks.count <= trackIndex {
            videoTracks.append(VideoTrack(index: videoTracks.count))
        }
        videoTracks[trackIndex].clips.append(clip)
        videoTracks[trackIndex].clips.sort { $0.startTime.seconds < $1.startTime.seconds }
        updateDuration()
    }
    
    mutating func addAudioClip(_ clip: Clip, at trackIndex: Int = 0) {
        while audioTracks.count <= trackIndex {
            audioTracks.append(AudioTrack(index: audioTracks.count))
        }
        audioTracks[trackIndex].clips.append(clip)
        audioTracks[trackIndex].clips.sort { $0.startTime.seconds < $1.startTime.seconds }
        updateDuration()
    }
    
    private mutating func updateDuration() {
        let maxVideoEnd = videoTracks.flatMap { $0.clips }.map { $0.startTime + $0.duration }.max() ?? .zero
        let maxAudioEnd = audioTracks.flatMap { $0.clips }.map { $0.startTime + $0.duration }.max() ?? .zero
        duration = max(maxVideoEnd, maxAudioEnd)
    }
}

struct VideoTrack: Codable, Identifiable {
    let id: UUID
    var index: Int
    var clips: [Clip]
    var isMuted: Bool
    var opacity: Double
    
    enum CodingKeys: String, CodingKey {
        case id
        case index
        case clips
        case isMuted
        case opacity
    }
    
    init(index: Int) {
        self.id = UUID()
        self.index = index
        self.clips = []
        self.isMuted = false
        self.opacity = 1.0
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        index = try container.decode(Int.self, forKey: .index)
        clips = try container.decode([Clip].self, forKey: .clips)
        isMuted = try container.decode(Bool.self, forKey: .isMuted)
        opacity = try container.decode(Double.self, forKey: .opacity)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(index, forKey: .index)
        try container.encode(clips, forKey: .clips)
        try container.encode(isMuted, forKey: .isMuted)
        try container.encode(opacity, forKey: .opacity)
    }
}

struct AudioTrack: Codable, Identifiable {
    let id: UUID
    var index: Int
    var clips: [Clip]
    var isMuted: Bool
    var volume: Float
    
    enum CodingKeys: String, CodingKey {
        case id
        case index
        case clips
        case isMuted
        case volume
    }
    
    init(index: Int) {
        self.id = UUID()
        self.index = index
        self.clips = []
        self.isMuted = false
        self.volume = 1.0
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        index = try container.decode(Int.self, forKey: .index)
        clips = try container.decode([Clip].self, forKey: .clips)
        isMuted = try container.decode(Bool.self, forKey: .isMuted)
        volume = try container.decode(Float.self, forKey: .volume)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(index, forKey: .index)
        try container.encode(clips, forKey: .clips)
        try container.encode(isMuted, forKey: .isMuted)
        try container.encode(volume, forKey: .volume)
    }
}
