import Foundation
import ReplayKit
import CoreMedia
import CoreVideo
import CoreImage
import ImageIO
import UniformTypeIdentifiers

final class SampleHandler: RPBroadcastSampleHandler {
    private var sequence: UInt64 = 0
    private let ciContext = CIContext()

    override func broadcastStarted(withSetupInfo setupInfo: [String : NSObject]?) {
        sequence = 0
    }

    override func broadcastPaused() {}
    override func broadcastResumed() {}
    override func broadcastFinished() {}

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer,
                                      with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer),
              let groupURL = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: AppGroupConfig.appGroupIdentifier
              ) else { return }

        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
        let imageURL = groupURL.appendingPathComponent(AppGroupConfig.latestFrameName)
        let infoURL = groupURL.appendingPathComponent(AppGroupConfig.frameInfoName)

        // Demo throttling: process at most about 2 frames per second.
        let now = Date()
        if sequence > 0 && sequence % 2 == 1 { sequence += 1; return }

        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else { return }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            data, UTType.jpeg.identifier as CFString, 1, nil
        ) else { return }
        CGImageDestinationAddImage(destination, cgImage, [kCGImageDestinationLossyCompressionQuality: 0.55] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return }

        sequence += 1
        do {
            try (data as Data).write(to: imageURL, options: .atomic)
            let info = FrameInfo(sequence: sequence, capturedAt: now, width: width, height: height)
            let infoData = try JSONEncoder().encode(info)
            try infoData.write(to: infoURL, options: .atomic)
        } catch {
            // Avoid terminating the broadcast for a transient shared-container write failure.
        }
    }
}
