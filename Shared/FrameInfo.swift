import Foundation

struct FrameInfo: Codable {
    let sequence: UInt64
    let capturedAt: Date
    let width: Int
    let height: Int
}
