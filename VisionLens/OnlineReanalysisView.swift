import SwiftUI
import Combine

struct OnlineReanalysisView: View {
    let snapshot: FrozenFrame
    let purpose: ReviewPurpose
    @ObservedObject var service: AIService
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var target: ReanalysisTarget
    @State private var result: OnlineCheckResult?
    @State private var failure: String?
    @State private var pending: Task<Void, Never>?
    @State private var clockTick = Date()

    init(snapshot: FrozenFrame, purpose: ReviewPurpose, service: AIService) {
        self.snapshot = snapshot
        self.purpose = purpose
        self.service = service
        let initial: ReanalysisTarget = purpose == .localSummary ? .fullFrame
            : snapshot.detections.first.map { .object($0.id) } ?? .fullFrame
        _target = State(initialValue: initial)
#if DEBUG && targetEnvironment(simulator)
        if snapshot.isSynthetic && ProcessInfo.processInfo.arguments.contains("--judging-fixture") {
            let expired = ProcessInfo.processInfo.arguments.contains("--expired-judging-fixture")
            _clockTick = State(initialValue: AIConfiguration.latestJudgingEnd.addingTimeInterval(expired ? 1 : -1))
        }
#endif
    }

    private var unavailable: String? {
        if snapshot.isSynthetic { return L10n.text("Synthetic sample · AI calls are disabled") }
        if purpose == .localSummary && snapshot.detections.isEmpty {
            return AnalysisFailure.noCandidates.errorDescription
        }
        return purpose == .onlineCheck ? service.cloudAvailabilityMessage(at: clockTick) : service.localUnavailableMessage
    }

    private var canAnalyze: Bool {
        pending == nil && !service.isWorking && unavailable == nil && result == nil
            && snapshot.image(for: target) != nil
            && (purpose != .localSummary || !snapshot.detections.isEmpty)
    }

    private var actionTitle: String {
        if result != nil { return L10n.text("Check complete") }
        if pending != nil { return L10n.text("Checking…") }
        return L10n.text(purpose == .onlineCheck ? "Send this one image" : "Summarize on iPhone")
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        introduction
                        Picker(L10n.text("Review area"), selection: $target) {
                            Text(L10n.text("Full frame")).tag(ReanalysisTarget.fullFrame)
                            ForEach(snapshot.detections) { detection in
                                Text(L10n.format("Object %d · %@", detection.id + 1, detection.label))
                                    .tag(ReanalysisTarget.object(detection.id))
                            }
                        }
                        .pickerStyle(.menu)
                        .accessibilityIdentifier("review.target")
                        .disabled(pending != nil || result != nil)

                        if let image = snapshot.image(for: target) {
                            Image(image, scale: 1, label: Text(L10n.format("Frozen preview: %@", snapshot.scope(for: target))))
                                .resizable().scaledToFit()
                                .frame(maxWidth: .infinity, maxHeight: 280)
                                .background(.black)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .accessibilityIdentifier("review.preview")
                        }
                        candidateDetails
                        if let unavailable {
                            Label(unavailable, systemImage: "info.circle")
                                .font(.subheadline).foregroundStyle(.secondary)
                                .accessibilityIdentifier("review.unavailable")
                        }
                        if purpose == .onlineCheck, let end = service.configuration.judgingAccessExpiresAt,
                           service.configuration.permitsConnection, service.configuration.cloudApproved {
                            Text(clockTick >= end
                                ? L10n.text("The online access period has ended. Local detection and on-device summaries remain available.")
                                : L10n.format("Online access until %@", end.formatted(date: .abbreviated, time: .shortened)))
                                .font(.subheadline)
                                .foregroundStyle(clockTick >= end ? Color.orange : Color.secondary)
                                .accessibilityIdentifier(clockTick >= end ? "review.judgingExpired" : "review.judgingActive")
                            Text(L10n.text("Service availability and free-tier limits apply."))
                                .font(.footnote).foregroundStyle(.secondary)
                        } else if purpose == .onlineCheck && service.configuration.permitsCloud {
                            Text(L10n.format("%d of %d online checks remaining", service.remainingImageRequests,
                                             service.configuration.maximumImageRequests))
                                .font(.subheadline)
                                .accessibilityIdentifier("review.allowance")
                            Text(L10n.text("A started request uses an allowance even if it fails or you stop waiting."))
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        Button(action: analyze) {
                            HStack(spacing: 10) {
                                if pending != nil { ProgressView().tint(.white) }
                                if result != nil { Image(systemName: "checkmark.circle") }
                                Text(actionTitle)
                                    .frame(maxWidth: .infinity)
                            }.frame(minHeight: 44)
                        }
                        .buttonStyle(.borderedProminent).tint(.mint)
                        .foregroundStyle(canAnalyze ? Color.black : Color.white)
                        .disabled(!canAnalyze)
                        .accessibilityIdentifier("review.confirm")
                        if pending != nil {
                            Button(L10n.text("Stop waiting"), action: cancelCheck)
                                .frame(minHeight: 44)
                                .accessibilityIdentifier("review.stop")
                        }
                        Text(L10n.text(purpose == .onlineCheck
                            ? "Only the preview above is sent to Google when you tap Send. A sent request cannot be recalled. VisionLens does not save the original. On the free tier, Google may use sent content to improve its products."
                            : "Only the local candidate names and positions go to Apple Foundation Models through Firebase AI Logic. The photo stays on this iPhone."))
                            .font(.footnote).foregroundStyle(.secondary)
                        if let failure {
                            Label(failure, systemImage: "exclamationmark.circle")
                                .foregroundStyle(.orange).accessibilityIdentifier("review.error")
                                .id("review-outcome")
                        }
                        if let result {
                            AnalysisResultCard(result: result).id("review-outcome")
                            Button(L10n.text("New camera frame"), action: close)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .buttonStyle(.bordered)
                                .tint(.mint)
                                .accessibilityIdentifier("review.newFrame")
                        }
#if DEBUG
                        if snapshot.isSynthetic && (ProcessInfo.processInfo.arguments.contains("--sample-response")
                            || ProcessInfo.processInfo.arguments.contains("--sample-error")) {
                            Button(L10n.text("Show sample response · no AI call"), action: showSampleResponse)
                                .frame(minHeight: 44).disabled(pending != nil || result != nil)
                                .accessibilityIdentifier("review.sample")
                        }
#endif
                    }.padding(20)
                }
                .onChange(of: result?.message) { _ in proxy.scrollTo("review-outcome", anchor: .top) }
                .onChange(of: failure) { _ in proxy.scrollTo("review-outcome", anchor: .top) }
            }
            .navigationTitle(purpose.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(uiColor: .systemBackground), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.text("Close"), action: close)
                        .frame(minHeight: 44).accessibilityIdentifier("review.cancel")
                }
            }
        }
        .onChange(of: target) { _ in result = nil; failure = nil }
        .onChange(of: scenePhase) { phase in if phase == .background { close() } }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { now in
            if !snapshot.isSynthetic && service.configuration.judgingAccessExpiresAt != nil {
                clockTick = now
            }
        }
        .onDisappear(perform: cancelCheck)
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(L10n.text("One frozen moment"), systemImage: "camera.viewfinder")
                .font(.title2.bold())
            Text(L10n.text(purpose == .onlineCheck
                ? "Choose what you want AI to check. Review the exact image before sending."
                : "Get a short spatial overview of the local detector’s candidates."))
                .foregroundStyle(.secondary)
            if snapshot.isSynthetic {
                Label(L10n.text("Synthetic sample · UI checks only"), systemImage: "testtube.2")
                    .font(.subheadline.bold()).foregroundStyle(.orange)
            }
        }
    }

    private var candidateDetails: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(snapshot.scope(for: target)).font(.headline).accessibilityIdentifier("review.scope")
            if snapshot.detections.isEmpty {
                Text(L10n.text("No local box. Review the full frame. This does not mean no object is present."))
            } else if case .object(let id) = target,
                      let detection = snapshot.detections.first(where: { $0.id == id }) {
                Text(L10n.format("Local candidate: %@", detection.label))
                Text(L10n.format("Model score %d%% · not probability of correctness", Int((detection.score * 100).rounded())))
            } else {
                Text(snapshot.detections.map(\.label).joined(separator: ", "))
            }
            Text(L10n.format("Frozen at %@ · %d local boxes",
                snapshot.capturedAt.formatted(date: .omitted, time: .standard), snapshot.detections.count))
                .font(.footnote)
        }.foregroundStyle(.secondary)
    }

    private func analyze() {
        guard canAnalyze, let image = snapshot.image(for: target) else { return }
        result = nil
        failure = nil
        let input = SummaryInput(snapshot: snapshot, target: target)
        let scope = snapshot.scope(for: target)
        pending = Task { @MainActor in
            do {
                let answer: OnlineCheckResult
                if purpose == .onlineCheck {
                    answer = try await service.checkConfirmedImage(image, scope: scope)
                } else {
                    answer = try await service.summarize(input)
                }
                try Task.checkCancellation()
                result = answer
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                failure = (error as? AnalysisFailure)?.errorDescription
                    ?? AnalysisFailure.providerUnavailable.errorDescription
            }
            pending = nil
        }
    }

    private func cancelCheck() {
        pending?.cancel()
        pending = nil
    }

#if DEBUG
    private func showSampleResponse() {
        guard snapshot.isSynthetic, pending == nil, result == nil else { return }
        failure = nil
        let scope = snapshot.scope(for: target)
        pending = Task { @MainActor in
            do {
                let delay: Duration = ProcessInfo.processInfo.arguments.contains("--sample-loading")
                    ? .seconds(30) : .milliseconds(600)
                try await Task.sleep(for: delay)
                try Task.checkCancellation()
                if ProcessInfo.processInfo.arguments.contains("--sample-error") {
                    failure = L10n.text("Sample error · no AI request was sent. Close to return to the camera.")
                } else {
                    result = OnlineCheckResult(scope: scope,
                        message: L10n.text("This sample shows an uncertain pencil candidate. It is not an AI result."),
                        origin: .sample, candidateName: "pencil", uncertain: true)
                }
            } catch is CancellationError {
                return
            } catch {
                return
            }
            pending = nil
        }
    }
#endif

    private func close() {
        cancelCheck()
        dismiss()
    }
}
