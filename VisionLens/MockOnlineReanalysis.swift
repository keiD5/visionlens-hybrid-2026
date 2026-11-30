#if DEBUG
import CoreGraphics
import Foundation

struct MockOnlineReanalysis {
    func check(image: CGImage, scope: String) async throws -> OnlineCheckResult {
        try await Task.sleep(for: .milliseconds(600))
        try Task.checkCancellation()
        return OnlineCheckResult(
            scope: scope,
            message: "실제 사진 분석 전의 가짜 응답입니다.\n물체 이름을 확정할 수 없습니다."
        )
    }
}
#endif
