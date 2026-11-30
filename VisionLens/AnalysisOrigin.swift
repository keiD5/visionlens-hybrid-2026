enum AnalysisOrigin {
    case onDevice
    case gemini
    case sample

    var title: String {
        switch self {
        case .onDevice: return L10n.text("On-device summary")
        case .gemini: return L10n.text("Online check")
        case .sample: return L10n.text("Sample response")
        }
    }

    var symbol: String {
        switch self {
        case .onDevice: return "iphone.gen3"
        case .gemini: return "sparkles"
        case .sample: return "testtube.2"
        }
    }
}
