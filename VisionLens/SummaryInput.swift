import Foundation

struct SummaryInput {
    let candidates: [SnapshotDetection]
    let scope: String

    init(snapshot: FrozenFrame, target: ReanalysisTarget) {
        switch target {
        case .fullFrame:
            candidates = Array(snapshot.detections.prefix(8))
        case .object(let id):
            candidates = snapshot.detections.filter { $0.id == id }
        }
        scope = snapshot.scope(for: target)
    }

    var prompt: String {
        let lines = candidates.enumerated().map { index, candidate in
            "ID \(index): possible \(candidate.label); position \(position(of: candidate)); detector score \(candidate.score)"
        }
        return """
        Select one to three candidate IDs that make a useful brief spatial overview.
        Prefer distinct objects and spatial coverage. Use only the IDs in this list.
        These are uncertain local detector candidates, not confirmed objects. You have no image.
        Do not interpret the detector score as the probability of correctness.
        Candidates:
        \(lines.joined(separator: "\n"))
        """
    }

    func renderedSummary(selectedIDs: [Int]) throws -> String {
        guard (1...3).contains(selectedIDs.count), Set(selectedIDs).count == selectedIDs.count,
              selectedIDs.allSatisfy({ candidates.indices.contains($0) }) else {
            throw AnalysisFailure.invalidResponse
        }
        return selectedIDs.map { id in
            L10n.format("%@: possibly %@", L10n.text(position(of: candidates[id])), candidates[id].label)
        }.joined(separator: "\n")
    }

    private func position(of candidate: SnapshotDetection) -> String {
        if candidate.boundingBox.midX < 0.333 { return "Left" }
        if candidate.boundingBox.midX > 0.667 { return "Right" }
        return "Center"
    }
}
