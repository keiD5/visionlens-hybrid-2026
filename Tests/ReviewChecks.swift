import Foundation
import CoreGraphics

@main
enum ReviewChecks {
    static func main() async throws {
        var bytes = [UInt8](repeating: 0, count: 8 * 8 * 4)
        for y in 0..<8 {
            for x in 0..<8 {
                let offset = (y * 8 + x) * 4
                bytes[offset + (y < 4 ? 0 : 2)] = 255
                bytes[offset + 3] = 255
            }
        }
        let provider = CGDataProvider(data: Data(bytes) as CFData)!
        let image = CGImage(width: 8, height: 8, bitsPerComponent: 8, bitsPerPixel: 32,
                            bytesPerRow: 32, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                            provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
        let box = CGRect(x: 0, y: 0.5, width: 0.5, height: 0.5)
        precondition(FrozenFrame.pixelRect(for: box, width: 8, height: 8) == CGRect(x: 0, y: 0, width: 4, height: 4))
        print("PASS Vision top-left converts to image top-left")
        precondition(FrozenFrame.pixelRect(for: CGRect(x: 0, y: 0, width: 1, height: 1), width: 8, height: 8) == CGRect(x: 0, y: 0, width: 8, height: 8))
        print("PASS full-frame bounds")
        precondition(FrozenFrame.pixelRect(for: CGRect(x: -0.25, y: -0.25, width: 0.5, height: 0.5), width: 8, height: 8) == CGRect(x: 0, y: 6, width: 2, height: 2))
        print("PASS clipped box stays inside image")
        for invalid in [CGRect(x: 2, y: 2, width: 1, height: 1), .zero,
                        CGRect(x: CGFloat.nan, y: 0, width: 1, height: 1),
                        CGRect(x: 0, y: 0, width: -1, height: 1)] {
            precondition(FrozenFrame.pixelRect(for: invalid, width: 8, height: 8) == nil)
        }
        print("PASS invalid/outside/zero/nonfinite boxes rejected")
        let frame = FrozenFrame(image: image, detections: [SnapshotDetection(id: 0, label: "sample", score: 0.5, boundingBox: box)], proposalCount: 1, capturedAt: Date())
        let cropped = frame.image(for: .object(0))!
        precondition(cropped.width == 4 && cropped.height == 4)
        let cropBytes = cropped.dataProvider!.data! as Data
        precondition(cropBytes[0] == 255 && cropBytes[2] == 0)
        print("PASS selected crop contains the intended red top region, not blue bottom")
        precondition(frame.image(for: .object(99)) == nil)
        print("PASS missing selection never silently falls back to whole photo")
        let noBoxes = FrozenFrame(image: image, detections: [], proposalCount: 0, capturedAt: Date())
        precondition(noBoxes.image(for: .fullFrame)!.width == 8)
        print("PASS no-box full-frame path")
        let response = try await MockOnlineReanalysis().check(image: cropped, scope: "crop")
        precondition(response.scope == "crop" && response.message.contains("가짜 응답") && response.message.contains("확정할 수 없습니다"))
        print("PASS mock provenance and uncertainty")
        let canceled = Task { try await MockOnlineReanalysis().check(image: image, scope: "whole") }
        canceled.cancel()
        do {
            _ = try await canceled.value
            preconditionFailure("Canceled check returned a response")
        } catch is CancellationError {
            print("PASS canceled check produces no response")
        }
        precondition(!AIConfiguration.disabled.permitsConnection && !AIConfiguration.disabled.permitsCloud)
        precondition(!AIConfiguration.parse(["CloudImageRequestsApproved": true, "MaximumImageRequests": 9]).permitsCloud)
        precondition(!AIConfiguration.parse(["ConnectionApproved": true, "ApprovedProjectID": "  \n"]).permitsConnection)
        print("PASS absent connection approval cannot enable cloud")
        let limited = AIConfiguration.parse(["ConnectionApproved": true, "ApprovedProjectID": "test",
            "CloudImageRequestsApproved": true, "GeminiModel": "test-model", "MaximumImageRequests": -1])
        precondition(!limited.permitsCloud && limited.maximumImageRequests == 0)
        print("PASS a nonpositive request allowance blocks image sends")
        let good = try CloudAssessment.decode(#"{"candidateName":"pencil","observation":"Long yellow object","uncertain":true}"#)
        precondition(good.candidateName == "pencil" && good.uncertain)
        let unknown = try CloudAssessment.decode(#"{"candidateName":null,"observation":"Occluded object","uncertain":true}"#)
        precondition(unknown.candidateName == nil)
        print("PASS valid and uncertain unknown cloud responses decode")
        let badResponses = ["not JSON", #"{"candidateName":null,"observation":"x","uncertain":false}"#,
            #"{"candidateName":"","observation":"x","uncertain":true}"#,
            #"{"candidateName":"cup","observation":" ","uncertain":true}"#,
            #"{"candidateName":"cup","observation":"x"}"#]
        for text in badResponses {
            do { _ = try CloudAssessment.decode(text); preconditionFailure("Invalid result accepted") }
            catch AnalysisFailure.invalidResponse {}
        }
        print("PASS malformed and contradictory cloud responses rejected")
        let summary = SummaryInput(snapshot: frame, target: .fullFrame)
        let rendered = try summary.renderedSummary(selectedIDs: [0])
        precondition(rendered.contains("sample") && rendered.contains("possibly"))
        for ids in [[], [-1], [1], [0, 0], [0, 0, 0, 0]] {
            do { _ = try summary.renderedSummary(selectedIDs: ids); preconditionFailure("Ungrounded summary accepted") }
            catch AnalysisFailure.invalidResponse {}
        }
        print("PASS local summary uses existing candidate names and rejects invented IDs")
        precondition(SummaryInput(snapshot: frame, target: .object(99)).candidates.isEmpty)
        precondition(SummaryInput(snapshot: noBoxes, target: .fullFrame).candidates.isEmpty)
        print("PASS no-box and invalid-target summaries have no invented candidates")
        let crowded = FrozenFrame(image: image, detections: (0..<12).map {
            SnapshotDetection(id: $0, label: "object", score: 0.5, boundingBox: box)
        }, proposalCount: 12, capturedAt: Date())
        precondition(SummaryInput(snapshot: crowded, target: .fullFrame).candidates.count == 8)
        print("PASS summary input is bounded to eight detector candidates")
        print("16 checks passed. No network and no photo files used.")
    }
}
