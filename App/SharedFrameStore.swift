import Foundation
import Combine
import UIKit

@MainActor
final class SharedFrameStore: ObservableObject {
    @Published private(set) var latestImage: UIImage?
    private var timer: Timer?
    private var lastSequence: UInt64 = 0

    func startPolling() {
        guard timer == nil else { return }
        loadLatestFrame()
        timer = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.loadLatestFrame() }
        }
    }

    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }

    private func loadLatestFrame() {
        guard let infoURL = AppGroupConfig.frameInfoURL,
              let imageURL = AppGroupConfig.latestFrameURL,
              let data = try? Data(contentsOf: infoURL),
              let info = try? JSONDecoder().decode(FrameInfo.self, from: data),
              info.sequence != lastSequence,
              let imageData = try? Data(contentsOf: imageURL),
              let image = UIImage(data: imageData) else { return }
        lastSequence = info.sequence
        latestImage = image
    }
}
