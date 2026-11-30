import Foundation

@MainActor
struct ImageRequestBudget {
    private let defaults: UserDefaults
    private let key: String
    private let limit: Int

    init(projectID: String, limit: Int, defaults: UserDefaults) {
        self.defaults = defaults
        self.key = "visionlens.imageRequests." + projectID
        self.limit = max(0, limit)
    }

    private var used: Int { max(0, defaults.integer(forKey: key)) }
    var remaining: Int { max(0, limit - used) }

    func consume() throws {
        guard remaining > 0 else { throw AnalysisFailure.limitReached }
        defaults.set(used + 1, forKey: key)
    }
}
