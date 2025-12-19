import Foundation

public struct MealSession: Codable, Identifiable {
    public let id: UUID
    public let startAt: Date
    public let endAt: Date
    public let durationSec: Int
    public let chewCount: Int
    public let chewPerMin: Double

    public init(id: UUID = UUID(), startAt: Date, endAt: Date, durationSec: Int, chewCount: Int, chewPerMin: Double) {
        self.id = id
        self.startAt = startAt
        self.endAt = endAt
        self.durationSec = durationSec
        self.chewCount = chewCount
        self.chewPerMin = chewPerMin
    }
}
