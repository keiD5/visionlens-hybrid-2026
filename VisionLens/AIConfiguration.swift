import Foundation

enum CloudAccessPolicy: Equatable {
    case trial
    case judging(until: Date)
    case disabled
}

struct AIConfiguration {
    let connectionApproved: Bool
    let cloudApproved: Bool
    let projectID: String
    let cloudModel: String
    let maximumImageRequests: Int
    let cloudAccessPolicy: CloudAccessPolicy

    static let latestJudgingEnd = Date(timeIntervalSince1970: 1_797_458_400)

    init(connectionApproved: Bool, cloudApproved: Bool, projectID: String,
         cloudModel: String, maximumImageRequests: Int, cloudAccessPolicy: CloudAccessPolicy = .trial) {
        self.connectionApproved = connectionApproved
        self.cloudApproved = cloudApproved
        self.projectID = projectID
        self.cloudModel = cloudModel
        self.maximumImageRequests = max(0, maximumImageRequests)
        self.cloudAccessPolicy = cloudAccessPolicy
    }

    static let disabled = AIConfiguration(connectionApproved: false, cloudApproved: false,
                                           projectID: "", cloudModel: "", maximumImageRequests: 0)

    static func load(bundle: Bundle = .main) -> AIConfiguration {
#if DEBUG && targetEnvironment(simulator)
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("--review-fixture") && arguments.contains("--judging-fixture") {
            return parse([
                "ConnectionApproved": true, "CloudImageRequestsApproved": true,
                "ApprovedProjectID": "synthetic-fixture", "GeminiModel": "gemini-3.5-flash-lite",
                "CloudAccessMode": "judging", "JudgingAccessApproved": true,
                "JudgingAccessExpiresAt": "2026-12-16T22:00:00Z"
            ])
        }
#endif
        guard let url = bundle.url(forResource: "VisionLensEnvironment", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let values = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        else { return .disabled }
        return parse(values)
    }

    static func parse(_ values: [String: Any]) -> AIConfiguration {
        AIConfiguration(
            connectionApproved: values["ConnectionApproved"] as? Bool ?? false,
            cloudApproved: values["CloudImageRequestsApproved"] as? Bool ?? false,
            projectID: (values["ApprovedProjectID"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
            cloudModel: (values["GeminiModel"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
            maximumImageRequests: max(0, values["MaximumImageRequests"] as? Int ?? 0),
            cloudAccessPolicy: parsePolicy(values)
        )
    }

    var permitsConnection: Bool { connectionApproved && !projectID.isEmpty }
    var permitsCloud: Bool { permitsCloud(at: Date()) }

    var judgingAccessExpiresAt: Date? {
        if case .judging(let end) = cloudAccessPolicy { return end }
        return nil
    }

    func permitsCloud(at now: Date) -> Bool {
        imageRequestFailure(at: now, remainingTrialRequests: maximumImageRequests) == nil
    }

    func imageRequestFailure(at now: Date, remainingTrialRequests: Int) -> AnalysisFailure? {
        guard permitsConnection, cloudApproved, !cloudModel.isEmpty else { return .cloudNotEnabled }
        switch cloudAccessPolicy {
        case .trial:
            guard maximumImageRequests > 0 else { return .cloudNotEnabled }
            return remainingTrialRequests > 0 ? nil : .limitReached
        case .judging(let end):
            guard end <= Self.latestJudgingEnd, cloudModel == "gemini-3.5-flash-lite" else {
                return .cloudNotEnabled
            }
            return now < end ? nil : .judgingAccessExpired
        case .disabled:
            return .cloudNotEnabled
        }
    }

    private static func parsePolicy(_ values: [String: Any]) -> CloudAccessPolicy {
        guard let raw = values["CloudAccessMode"] else { return .trial }
        guard let mode = raw as? String else { return .disabled }
        switch mode {
        case "trial": return .trial
        case "judging":
            guard values["JudgingAccessApproved"] as? Bool == true,
                  let text = values["JudgingAccessExpiresAt"] as? String,
                  let end = ISO8601DateFormatter().date(from: text),
                  end <= latestJudgingEnd else { return .disabled }
            return .judging(until: end)
        default: return .disabled
        }
    }
}
