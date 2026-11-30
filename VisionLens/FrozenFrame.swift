import Foundation
import CoreGraphics

struct FrozenFrame {
    let image: CGImage
    let detections: [SnapshotDetection]
    let proposalCount: Int
    let capturedAt: Date
    var isSynthetic = false

    func image(for target: ReanalysisTarget) -> CGImage? {
        switch target {
        case .fullFrame:
            return image
        case .object(let id):
            guard let detection = detections.first(where: { $0.id == id }),
                  let rect = Self.pixelRect(for: detection.boundingBox,
                                            width: image.width, height: image.height) else { return nil }
            return image.cropping(to: rect)
        }
    }

    func scope(for target: ReanalysisTarget) -> String {
        switch target {
        case .fullFrame:
            return L10n.text("Full frame")
        case .object(let id):
            return L10n.format("Object %d only", id + 1)
        }
    }

    static func pixelRect(for box: CGRect, width: Int, height: Int) -> CGRect? {
        guard width > 0, height > 0,
              [box.origin.x, box.origin.y, box.size.width, box.size.height].allSatisfy(\.isFinite),
              box.width > 0, box.height > 0 else { return nil }
        let normalized = box.intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
        guard !normalized.isNull, normalized.width > 0, normalized.height > 0 else { return nil }
        let pixels = CGRect(x: normalized.minX * CGFloat(width),
                            y: (1 - normalized.maxY) * CGFloat(height),
                            width: normalized.width * CGFloat(width),
                            height: normalized.height * CGFloat(height)).integral
        return pixels.intersection(CGRect(x: 0, y: 0, width: width, height: height))
    }
}
