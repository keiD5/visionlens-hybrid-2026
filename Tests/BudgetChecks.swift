import Foundation

@main
enum BudgetChecks {
    @MainActor
    static func main() throws {
        let domain = "VisionLens.BudgetChecks." + UUID().uuidString
        guard let defaults = UserDefaults(suiteName: domain) else {
            preconditionFailure("Could not create isolated preferences.")
        }
        defer { defaults.removePersistentDomain(forName: domain) }
        let key = "visionlens.imageRequests.test-project"
        defaults.set(1, forKey: key)
        let budget = ImageRequestBudget(projectID: "test-project", limit: 3, defaults: defaults)
        precondition(budget.remaining == 2)
        try budget.consume()
        let recreated = ImageRequestBudget(projectID: "test-project", limit: 3, defaults: defaults)
        precondition(recreated.remaining == 1 && defaults.integer(forKey: key) == 2)
        print("PASS existing request count survives budget recreation without reset")
        try recreated.consume()
        precondition(budget.remaining == 0)
        do {
            try budget.consume()
            preconditionFailure("Exhausted allowance accepted an image.")
        } catch AnalysisFailure.limitReached {}
        precondition(defaults.integer(forKey: key) == 3)
        print("PASS exhausted allowance cannot consume or change the persisted count")
        let other = ImageRequestBudget(projectID: "other-project", limit: 3, defaults: defaults)
        precondition(other.remaining == 3)
        try other.consume()
        precondition(other.remaining == 2 && budget.remaining == 0)
        print("PASS projects have independent allowances")
        do {
            try other.consume()
            throw CancellationError()
        } catch is CancellationError {}
        precondition(ImageRequestBudget(projectID: "other-project", limit: 3, defaults: defaults).remaining == 1)
        print("PASS a reserved request remains consumed after caller cancellation")
        let disabled = ImageRequestBudget(projectID: "disabled", limit: -3, defaults: defaults)
        precondition(disabled.remaining == 0)
        do {
            try disabled.consume()
            preconditionFailure("Negative allowance accepted a request.")
        } catch AnalysisFailure.limitReached {}
        defaults.set(99, forKey: key)
        precondition(budget.remaining == 0)
        print("PASS nonpositive and already-exceeded limits fail closed")
        precondition(AnalysisFailure.classifyingNetworkError(URLError(.notConnectedToInternet)) == .networkUnavailable)
        let nested = NSError(domain: "test.wrapper", code: 5,
            userInfo: [NSUnderlyingErrorKey: URLError(.timedOut)])
        precondition(AnalysisFailure.classifyingNetworkError(nested) == .requestTimedOut)
        let raw = NSError(domain: "test.provider", code: 42,
            userInfo: [NSLocalizedDescriptionKey: "RAW_PROVIDER_DETAILS"])
        let mapped = AnalysisFailure.classifyingNetworkError(raw)
        precondition(mapped == .providerUnavailable && !(mapped.errorDescription ?? "").contains("RAW_PROVIDER_DETAILS"))
        print("PASS actionable network errors map without exposing provider details")
        print("6 budget/error checks passed. No network and no photo files used.")
    }
}
