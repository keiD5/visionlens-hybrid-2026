import FoundationModels

@available(iOS 26.0, *)
@Generable
struct SceneSummarySelection {
    @Guide(description: "One to three distinct candidate IDs from the supplied list, with no invented IDs.")
    var candidateIDs: [Int]
}
