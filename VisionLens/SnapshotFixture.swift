#if DEBUG && targetEnvironment(simulator)
import CoreGraphics
import Foundation

/// Programmatic stationery shapes for UI checks, never detector-quality evidence.
enum SnapshotFixture {
    static func make(noBoxes: Bool) -> FrozenFrame? {
        guard let context = CGContext(data: nil, width: 480, height: 640,
                                      bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.translateBy(x: 0, y: 640)
        context.scaleBy(x: 1, y: -1)
        context.setFillColor(CGColor(red: 0.91, green: 0.88, blue: 0.81, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: 480, height: 640))
        context.setFillColor(CGColor(red: 0.95, green: 0.66, blue: 0.12, alpha: 1))
        context.fill(CGRect(x: 100, y: 150, width: 30, height: 240))
        context.setFillColor(CGColor(gray: 0.2, alpha: 1))
        context.move(to: CGPoint(x: 100, y: 390))
        context.addLine(to: CGPoint(x: 130, y: 390))
        context.addLine(to: CGPoint(x: 115, y: 420))
        context.closePath()
        context.fillPath()
        context.setFillColor(CGColor(red: 0.85, green: 0.36, blue: 0.45, alpha: 1))
        context.fill(CGRect(x: 100, y: 132, width: 30, height: 18))
        for x in [275, 305, 335] {
            context.setFillColor(CGColor(red: 0.15, green: 0.30, blue: 0.45, alpha: 1))
            context.fill(CGRect(x: x, y: 220, width: 12, height: 180))
        }
        context.setFillColor(CGColor(red: 0.18, green: 0.59, blue: 0.65, alpha: 1))
        context.fill(CGRect(x: 250, y: 330, width: 140, height: 160))
        guard let image = context.makeImage() else { return nil }
        let detections: [SnapshotDetection] = noBoxes ? [] : [
            SnapshotDetection(id: 0, label: "pencil", score: 0.71,
                              boundingBox: CGRect(x: 90.0/480, y: 210.0/640, width: 50.0/480, height: 310.0/640)),
            SnapshotDetection(id: 1, label: "pencil holder", score: 0.62,
                              boundingBox: CGRect(x: 250.0/480, y: 150.0/640, width: 140.0/480, height: 180.0/640))
        ]
        return FrozenFrame(image: image, detections: detections, proposalCount: detections.count,
                           capturedAt: Date(), isSynthetic: true)
    }
}
#endif
