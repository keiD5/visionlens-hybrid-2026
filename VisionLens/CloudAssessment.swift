import Foundation

struct CloudAssessment: Decodable {
    let candidateName: String?
    let observation: String
    let uncertain: Bool

    static func decode(_ text: String) throws -> CloudAssessment {
        guard let data = text.data(using: .utf8), data.count <= 12_000,
              let result = try? JSONDecoder().decode(CloudAssessment.self, from: data),
              !result.observation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              result.observation.count <= 800,
              result.candidateName.map({ !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && $0.count <= 100 }) ?? true,
              result.candidateName != nil || result.uncertain else {
            throw AnalysisFailure.invalidResponse
        }
        return result
    }
}
