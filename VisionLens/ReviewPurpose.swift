enum ReviewPurpose {
    case onlineCheck
    case localSummary

    var title: String {
        switch self {
        case .onlineCheck: return L10n.text("Review a frame")
        case .localSummary: return L10n.text("On-device summary")
        }
    }
}
