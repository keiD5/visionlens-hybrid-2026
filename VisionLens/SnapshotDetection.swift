import CoreGraphics

struct SnapshotDetection: Identifiable {
    let id: Int
    let label: String
    let score: Float
    /// Vision coordinates: normalized, with the origin at the bottom left.
    let boundingBox: CGRect
}
