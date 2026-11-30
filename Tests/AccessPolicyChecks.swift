import Foundation

@main
enum AccessPolicyChecks {
    @MainActor
    static func main() throws {
        guard let end = ISO8601DateFormatter().date(from: "2026-12-16T22:00:00Z") else {
            preconditionFailure("Invalid test fixture date.")
        }
        let before = end.addingTimeInterval(-1)
        let base: [String: Any] = [
            "ConnectionApproved": true, "CloudImageRequestsApproved": true,
            "ApprovedProjectID": "policy-test", "GeminiModel": "gemini-3.5-flash-lite",
            "MaximumImageRequests": 3
        ]
        let legacy = AIConfiguration.parse(base)
        precondition(legacy.imageRequestFailure(at: before, remainingTrialRequests: 1) == nil)
        precondition(legacy.imageRequestFailure(at: before, remainingTrialRequests: 0) == .limitReached)
        print("PASS legacy trial allowance remains enforced")

        let suite = "VisionLens.AccessPolicyChecks." + UUID().uuidString
        guard let defaults = UserDefaults(suiteName: suite) else {
            preconditionFailure("Could not create isolated preferences.")
        }
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(3, forKey: "visionlens.imageRequests.policy-test")
        let topup = ImageRequestBudget(projectID: "policy-test", limit: 4, defaults: defaults)
        precondition(topup.remaining == 1)
        try topup.consume()
        precondition(topup.remaining == 0)
        do {
            try topup.consume()
            preconditionFailure("Top-up allowed more than one additional request.")
        } catch AnalysisFailure.limitReached {}
        precondition(defaults.integer(forKey: "visionlens.imageRequests.policy-test") == 4)
        print("PASS one-request top-up preserves existing consumed count")

        var judging = base
        judging["MaximumImageRequests"] = 0
        judging["CloudAccessMode"] = "judging"
        judging["JudgingAccessApproved"] = true
        judging["JudgingAccessExpiresAt"] = "2026-12-16T22:00:00Z"
        let active = AIConfiguration.parse(judging)
        precondition(active.permitsCloud(at: before))
        precondition(active.imageRequestFailure(at: before, remainingTrialRequests: 0) == nil)
        print("PASS approved judging access is independent of the trial allowance")

        precondition(!active.permitsCloud(at: end))
        precondition(active.imageRequestFailure(at: end, remainingTrialRequests: 4) == .judgingAccessExpired)
        precondition(active.imageRequestFailure(at: end.addingTimeInterval(1), remainingTrialRequests: 4) == .judgingAccessExpired)
        precondition(active.permitsConnection)
        print("PASS exact expiry blocks new images while retaining local setup")

        for flag in ["ConnectionApproved", "CloudImageRequestsApproved", "JudgingAccessApproved"] {
            var denied = judging
            denied[flag] = false
            precondition(!AIConfiguration.parse(denied).permitsCloud(at: before))
        }
        var unapproved = judging
        unapproved.removeValue(forKey: "JudgingAccessApproved")
        precondition(!AIConfiguration.parse(unapproved).permitsCloud(at: before))
        print("PASS every required approval gates judging access")

        for invalidMode: Any in ["unknown", 12] {
            var invalid = base
            invalid["CloudAccessMode"] = invalidMode
            precondition(!AIConfiguration.parse(invalid).permitsCloud(at: before))
        }
        for date: Any in ["", "not-a-date", "2026-12-16T22:00:01Z", "2099-01-01T00:00:00Z", 12] {
            var invalid = judging
            invalid["JudgingAccessExpiresAt"] = date
            invalid["MaximumImageRequests"] = 4
            precondition(!AIConfiguration.parse(invalid).permitsCloud(at: before))
        }
        var missing = judging
        missing.removeValue(forKey: "JudgingAccessExpiresAt")
        precondition(!AIConfiguration.parse(missing).permitsCloud(at: before))
        print("PASS invalid modes and deadlines cannot fall back to the trial")

        var wrongModel = judging
        wrongModel["GeminiModel"] = "not-the-approved-model"
        precondition(!AIConfiguration.parse(wrongModel).permitsCloud(at: before))
        precondition(!AIConfiguration.disabled.permitsCloud(at: before))
        print("PASS judging model scope and disabled defaults fail closed")
        print("7 access-policy checks passed. No network or photo files used.")
    }
}
