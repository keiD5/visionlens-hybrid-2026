import SwiftUI

struct AnalysisResultCard: View {
    let result: OnlineCheckResult

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(result.origin.title, systemImage: result.origin.symbol)
                .font(.title3.bold())
            Text(result.scope).font(.subheadline).foregroundStyle(.secondary)
            if let name = result.candidateName {
                Text(L10n.format("Possible identification: %@", name)).font(.headline)
            }
            if result.origin == .gemini && result.uncertain {
                Label(L10n.text("Uncertain · try a clearer view"), systemImage: "questionmark.circle")
                    .foregroundStyle(.orange)
            }
            Text(result.message).textSelection(.enabled)
            if result.origin != .sample, let model = result.modelIdentifier, !model.isEmpty {
                Text(L10n.format("Model: %@", model))
                    .font(.caption).foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
            Text(L10n.text(result.origin == .onDevice
                ? "Based on local detector candidates. This summary does not confirm their names."
                : "This check stays separate from the live local boxes."))
                .font(.footnote).foregroundStyle(.secondary)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("review.result")
    }
}
