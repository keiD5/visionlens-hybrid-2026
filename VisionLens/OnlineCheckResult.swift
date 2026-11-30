struct OnlineCheckResult {
    let scope: String
    let message: String
    var origin: AnalysisOrigin = .sample
    var candidateName: String? = nil
    var uncertain = true
    var modelIdentifier: String? = nil
}
