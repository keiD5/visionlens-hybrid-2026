import Foundation

enum AnalysisFailure: Error, LocalizedError, Equatable {
    case setupRequired
    case cloudNotEnabled
    case localModelUnavailable
    case noCandidates
    case invalidSelection
    case invalidResponse
    case limitReached
    case busy
    case providerUnavailable
    case networkUnavailable
    case requestTimedOut
    case judgingAccessExpired

    static func classifyingNetworkError(_ error: Error) -> AnalysisFailure {
        var current = error as NSError
        for _ in 0..<4 {
            if current.domain == NSURLErrorDomain {
                switch current.code {
                case URLError.notConnectedToInternet.rawValue,
                     URLError.networkConnectionLost.rawValue,
                     URLError.cannotConnectToHost.rawValue,
                     URLError.cannotFindHost.rawValue:
                    return .networkUnavailable
                case URLError.timedOut.rawValue:
                    return .requestTimedOut
                default:
                    return .providerUnavailable
                }
            }
            guard let underlying = current.userInfo[NSUnderlyingErrorKey] as? NSError else { break }
            current = underlying
        }
        return .providerUnavailable
    }

    var errorDescription: String? {
        switch self {
        case .setupRequired:
            return L10n.text("AI setup is not complete. Local camera detection still works.")
        case .cloudNotEnabled:
            return L10n.text("Online checks are not enabled. No photo has been sent.")
        case .localModelUnavailable:
            return L10n.text("On-device AI is not ready. Check Apple Intelligence in Settings. Local detection still works.")
        case .noCandidates:
            return L10n.text("There are no local candidates to summarize. You can review the full frame instead.")
        case .invalidSelection:
            return L10n.text("This region could not be prepared. Choose another region or capture a new frame. Nothing was sent.")
        case .invalidResponse:
            return L10n.text("The AI response could not be verified. No object name has been confirmed.")
        case .limitReached:
            return L10n.text("The configured online check limit has been reached. Local detection is still available.")
        case .busy:
            return L10n.text("An AI check is already running. Wait for it to finish or close this review.")
        case .providerUnavailable:
            return L10n.text("The check could not finish. Local detection is still available. You can choose to try again.")
        case .networkUnavailable:
            return L10n.text("The online check lost its connection. Check your internet connection or return to the local camera.")
        case .requestTimedOut:
            return L10n.text("The online check took too long. Return to the local camera, or check the remaining allowance before trying again.")
        case .judgingAccessExpired:
            return L10n.text("The online access period has ended. Local detection and on-device summaries remain available.")
        }
    }
}
