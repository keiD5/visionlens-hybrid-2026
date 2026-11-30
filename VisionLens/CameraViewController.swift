import UIKit
import AVFoundation
import Vision
import CoreML
import SwiftUI
import CoreImage

final class CameraViewController: UIViewController, AVCaptureVideoDataOutputSampleBufferDelegate {
    private let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "visionlens.camera")
    private var preview: AVCaptureVideoPreviewLayer!
    private let boxes = CALayer()
    private let status = UILabel()
    private let pauseButton = UIButton(type: .system)
    private let onlineButton = UIButton(type: .system)
    private let summaryButton = UIButton(type: .system)
    private let aiService = AIService()
    private var reviewPurpose = ReviewPurpose.onlineCheck
    private let snapshotContext = CIContext(options: [.cacheIntermediates: false])
    private var snapshotRequestID: UUID?
#if DEBUG && targetEnvironment(simulator)
    private var fixture: FrozenFrame?
#endif
    private var request: VNCoreMLRequest?
    private var configured = false
    private var active = false
    private var paused = false
    private var lastTime = -Double.infinity
    private var imageSize = CGSize(width: 480, height: 640)
    private let labels: Set<String> = ["person", "bicycle", "car", "motorcycle", "airplane", "bus", "train", "truck", "boat", "traffic light", "fire hydrant", "stop sign", "parking meter", "bench", "bird", "cat", "dog", "horse", "sheep", "cow", "elephant", "bear", "zebra", "giraffe", "backpack", "umbrella", "handbag", "tie", "suitcase", "frisbee", "skis", "snowboard", "sports ball", "kite", "baseball bat", "baseball glove", "skateboard", "surfboard", "tennis racket", "bottle", "wine glass", "cup", "fork", "knife", "spoon", "bowl", "banana", "apple", "sandwich", "orange", "broccoli", "carrot", "hot dog", "pizza", "donut", "cake", "chair", "couch", "potted plant", "bed", "dining table", "toilet", "tv", "laptop", "mouse", "remote", "keyboard", "cell phone", "microwave", "oven", "toaster", "sink", "refrigerator", "book", "clock", "vase", "scissors", "teddy bear", "hair drier", "toothbrush", "pencil", "ballpoint pen", "colored pencil", "marker", "pencil holder", "eraser", "ruler", "notebook", "wristwatch", "smartwatch"]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspect
        view.layer.addSublayer(preview)
        view.layer.addSublayer(boxes)
        status.numberOfLines = 0
        status.textColor = .white
        status.font = .preferredFont(forTextStyle: .subheadline)
        status.adjustsFontForContentSizeCategory = true
        status.layer.cornerRadius = 16
        status.clipsToBounds = true
        status.accessibilityIdentifier = "camera.status"
        status.accessibilityTraits.insert(.updatesFrequently)
        status.text = L10n.text("VISION LENS · On iPhone\nPreparing the local detector…")
        status.backgroundColor = UIColor.black.withAlphaComponent(0.65)
        status.textAlignment = .center
        status.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(status)
        pauseButton.setTitle(L10n.text("Pause"), for: .normal)
        pauseButton.accessibilityIdentifier = "camera.pause"
        pauseButton.addTarget(self, action: #selector(togglePause), for: .touchUpInside)
        onlineButton.setTitle(L10n.text("Check with AI"), for: .normal)
        onlineButton.accessibilityIdentifier = "camera.review"
        onlineButton.addTarget(self, action: #selector(captureReviewFrame), for: .touchUpInside)
        summaryButton.setTitle(L10n.text("Describe"), for: .normal)
        summaryButton.accessibilityIdentifier = "camera.summary"
        summaryButton.addTarget(self, action: #selector(captureSummaryFrame), for: .touchUpInside)
        for button in [pauseButton, summaryButton, onlineButton] {
            button.titleLabel?.font = .preferredFont(forTextStyle: .subheadline)
            button.titleLabel?.adjustsFontForContentSizeCategory = true
            button.titleLabel?.numberOfLines = 0
            button.titleLabel?.textAlignment = .center
            button.backgroundColor = UIColor.secondarySystemBackground
            button.layer.cornerRadius = 14
            button.setTitleColor(.systemMint, for: .normal)
        }
        onlineButton.backgroundColor = .systemMint
        onlineButton.setTitleColor(.black, for: .normal)
        let controls = UIStackView(arrangedSubviews: [pauseButton, summaryButton, onlineButton])
        controls.axis = .horizontal
        controls.spacing = 10
        controls.distribution = .fillEqually
        controls.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(controls)
        NSLayoutConstraint.activate([
            status.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            status.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            status.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            status.heightAnchor.constraint(greaterThanOrEqualToConstant: 76),
            controls.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            controls.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            controls.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            controls.heightAnchor.constraint(greaterThanOrEqualToConstant: 64)
        ])
        NotificationCenter.default.addObserver(self, selector: #selector(stop), name: UIApplication.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(start), name: UIApplication.didBecomeActiveNotification, object: nil)
    }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); start() }
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if presentedViewController == nil { stop() }
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        preview.frame = view.bounds
        boxes.frame = view.bounds
        preview.connection?.videoOrientation = .portrait
    }
    deinit { NotificationCenter.default.removeObserver(self) }
    @objc private func start() {
#if DEBUG && targetEnvironment(simulator)
        if ProcessInfo.processInfo.arguments.contains("--review-fixture") {
            showFixture()
            return
        }
#endif
        queue.async {
            self.active = true
            switch AVCaptureDevice.authorizationStatus(for: .video) {
            case .authorized: self.configure()
            case .notDetermined:
                AVCaptureDevice.requestAccess(for: .video) { allowed in
                    self.queue.async { if allowed && self.active { self.configure() } else { self.showStatus(L10n.text("Camera permission required. Enable Camera in Settings.")) } }
                }
            default: self.showStatus(L10n.text("Camera permission required. Enable Camera in Settings."))
            }
        }
    }
    @objc private func stop() {
        if let review = presentedViewController as? UIHostingController<OnlineReanalysisView> {
            review.dismiss(animated: false)
        }
        queue.async {
            self.active = false
            self.snapshotRequestID = nil
            if self.session.isRunning { self.session.stopRunning() }
            self.showStatus(L10n.text("Camera stopped"))
            DispatchQueue.main.async { self.onlineButton.isEnabled = true; self.summaryButton.isEnabled = true }
        }
    }
    @objc private func togglePause() {
        queue.async {
            self.paused.toggle(); let paused = self.paused
            DispatchQueue.main.async { self.pauseButton.setTitle(L10n.text(paused ? "Resume" : "Pause"), for: .normal); if paused { self.boxes.sublayers = nil; self.status.text = L10n.text("Paused · preview is still live\nTap Check with AI to freeze one frame.") } }
        }
    }
    @objc private func captureReviewFrame() { captureFrame(for: .onlineCheck) }
    @objc private func captureSummaryFrame() { captureFrame(for: .localSummary) }

    private func captureFrame(for purpose: ReviewPurpose) {
        guard presentedViewController == nil else { return }
        reviewPurpose = purpose
#if DEBUG && targetEnvironment(simulator)
        if let fixture { presentSnapshot(fixture); return }
#endif
        onlineButton.isEnabled = false
        summaryButton.isEnabled = false
        status.text = L10n.text("Freezing one frame…")
        queue.async {
            guard self.active, self.session.isRunning else {
                self.finishSnapshot(nil)
                return
            }
            let id = UUID()
            self.snapshotRequestID = id
            self.queue.asyncAfter(deadline: .now() + 2) {
                guard self.snapshotRequestID == id else { return }
                self.snapshotRequestID = nil
                self.finishSnapshot(nil)
            }
        }
    }

    private func finishSnapshot(_ snapshot: FrozenFrame?) {
        DispatchQueue.main.async {
            self.onlineButton.isEnabled = true; self.summaryButton.isEnabled = true
            guard UIApplication.shared.applicationState == .active,
                  self.view.window != nil, self.presentedViewController == nil else { return }
            if let snapshot {
                self.presentSnapshot(snapshot)
            } else {
                let alert = UIAlertController(title: L10n.text("Could not freeze a frame"), message: L10n.text("Check camera access and try again. No photo was saved or sent."), preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: L10n.text("Close"), style: .cancel))
                self.present(alert, animated: true)
            }
        }
    }

    private func presentSnapshot(_ snapshot: FrozenFrame) {
        let controller = UIHostingController(rootView: OnlineReanalysisView(snapshot: snapshot, purpose: reviewPurpose, service: aiService))
        controller.modalPresentationStyle = .pageSheet
        controller.sheetPresentationController?.detents = [.large()]
        present(controller, animated: true)
    }
    private func configure() {
        guard active else { return }
        do {
            if request == nil {
                guard let url = Bundle.main.url(forResource: "StationeryDetector", withExtension: "mlmodelc") else { showStatus(L10n.text("Bundled detector missing")); return }
                let config = MLModelConfiguration(); config.computeUnits = .all
                let model = try VNCoreMLModel(for: MLModel(contentsOf: url, configuration: config))
                model.featureProvider = try MLDictionaryFeatureProvider(dictionary: ["iouThreshold": 0.45, "confidenceThreshold": 0.25])
                request = VNCoreMLRequest(model: model)
                request?.imageCropAndScaleOption = .scaleFit
            }
            if !configured {
                guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else { showStatus(L10n.text("Rear camera unavailable")); return }
                let input = try AVCaptureDeviceInput(device: camera)
                let output = AVCaptureVideoDataOutput()
                output.alwaysDiscardsLateVideoFrames = true
                output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_32BGRA]
                output.setSampleBufferDelegate(self, queue: queue)
                session.beginConfiguration(); session.sessionPreset = .vga640x480
                guard session.canAddInput(input) else { session.commitConfiguration(); showStatus(L10n.text("Camera could not start. Close and reopen VisionLens.")); return }
                session.addInput(input)
                guard session.canAddOutput(output) else { session.removeInput(input); session.commitConfiguration(); showStatus(L10n.text("Camera could not start. Close and reopen VisionLens.")); return }
                session.addOutput(output)
                output.connection(with: .video)?.videoOrientation = .portrait
                session.commitConfiguration(); configured = true
            }
            if !session.isRunning { session.startRunning() }
            showStatus(L10n.text("VISION LENS · On iPhone\n90 categories · model score is not certainty."))
        } catch { showStatus(L10n.text("Local detector could not start. Close and reopen VisionLens.")) }
    }
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard active, let request, let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let shouldFreeze = snapshotRequestID != nil
        guard !paused || shouldFreeze else { return }
        let now = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sampleBuffer))
        guard shouldFreeze || now - lastTime >= 0.3 else { return }; lastTime = now
        if shouldFreeze { snapshotRequestID = nil }
        let capturedAt = Date()
        do {
            try VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up).perform([request])
            let proposals = request.results as? [VNRecognizedObjectObservation] ?? []
            let results = proposals.filter { item in
                guard let label = item.labels.first else { return false }
                return label.confidence >= 0.35 && labels.contains(label.identifier)
            }.sorted { ($0.labels.first?.confidence ?? 0) > ($1.labels.first?.confidence ?? 0) }
            let size = CGSize(width: CVPixelBufferGetWidth(pixelBuffer), height: CVPixelBufferGetHeight(pixelBuffer))
            let visible = Array(results.prefix(20))
            if shouldFreeze {
                let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
                if let image = snapshotContext.createCGImage(ciImage, from: ciImage.extent) {
                    let detections = visible.enumerated().compactMap { index, item -> SnapshotDetection? in
                        guard let label = item.labels.first,
                              FrozenFrame.pixelRect(for: item.boundingBox, width: image.width, height: image.height) != nil else { return nil }
                        return SnapshotDetection(id: index, label: label.identifier, score: label.confidence, boundingBox: item.boundingBox)
                    }
                    finishSnapshot(FrozenFrame(image: image, detections: detections,
                                               proposalCount: proposals.count, capturedAt: capturedAt))
                } else { finishSnapshot(nil) }
            }
            if !paused {
                DispatchQueue.main.async { self.imageSize = size; self.draw(visible) }
            }
        } catch {
            showStatus(L10n.text("Local detection interrupted. Try pausing and resuming."))
            if shouldFreeze { finishSnapshot(nil) }
        }
    }
    private func draw(_ results: [VNRecognizedObjectObservation]) {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        boxes.sublayers = nil
        let scale = min(view.bounds.width / imageSize.width, view.bounds.height / imageSize.height)
        let w = imageSize.width * scale, h = imageSize.height * scale
        let dx = (view.bounds.width - w) / 2, dy = (view.bounds.height - h) / 2
        var occupied: [CGRect] = []
        for item in results {
            guard let label = item.labels.first else { continue }
            let b = item.boundingBox.intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
            guard !b.isNull, b.width > 0, b.height > 0 else { continue }
            let rect = CGRect(x: dx+b.minX*w, y: dy+(1-b.maxY)*h, width: b.width*w, height: b.height*h)
            let outline = CAShapeLayer(); outline.path = UIBezierPath(roundedRect: rect, cornerRadius: 4).cgPath
            outline.fillColor = UIColor.clear.cgColor; outline.strokeColor = UIColor.systemMint.cgColor; outline.lineWidth = 2; boxes.addSublayer(outline)
            let caption = "\(label.identifier) \(Int((label.confidence*100).rounded()))%"
            let font = UIFont.systemFont(ofSize: 12, weight: .medium)
            let tw = min(180, ceil((caption as NSString).size(withAttributes: [.font: font]).width) + 10)
            let x = min(max(4, rect.minX), view.bounds.width - tw - 4)
            let limits = preview.frame.insetBy(dx: 4, dy: view.safeAreaInsets.top + 72)
            let candidates = [rect.minY - 20, rect.minY + 2, rect.maxY + 2, rect.maxY - 20]
                + (1...8).map { rect.minY - CGFloat($0) * 22 }
            guard let y = candidates.first(where: { y in
                let frame = CGRect(x: x, y: y, width: tw, height: 19)
                return limits.contains(frame) && !occupied.contains(where: { $0.intersects(frame.insetBy(dx: -3, dy: -2)) })
            }) else { continue }
            let text = CATextLayer(); text.string = caption
            text.fontSize = 12; text.contentsScale = UIScreen.main.scale
            text.truncationMode = .end; text.alignmentMode = .center
            text.foregroundColor = UIColor.black.cgColor
            text.backgroundColor = UIColor.systemMint.withAlphaComponent(0.9).cgColor
            text.cornerRadius = 3
            text.frame = CGRect(x: x, y: y, width: tw, height: 19)
            occupied.append(text.frame); boxes.addSublayer(text)

        }
        status.text = L10n.text("VISION LENS · On iPhone") + "\n" + (results.isEmpty
            ? L10n.text("No local match · tap Check with AI to review")
            : L10n.format("%d candidates · score is not certainty", results.count))
        status.accessibilityValue = results.prefix(8).compactMap { $0.labels.first?.identifier }.joined(separator: ", ")
        CATransaction.commit()
    }
    private func showStatus(_ text: String) { DispatchQueue.main.async { self.status.text = text; self.boxes.sublayers = nil } }

#if DEBUG && targetEnvironment(simulator)
    private func showFixture() {
        guard fixture == nil,
              let sample = SnapshotFixture.make(noBoxes: ProcessInfo.processInfo.arguments.contains("--no-boxes")) else { return }
        fixture = sample
        let imageView = UIImageView(image: UIImage(cgImage: sample.image))
        imageView.contentMode = .scaleAspectFit
        imageView.frame = view.bounds
        imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.insertSubview(imageView, belowSubview: status)
        status.text = "SYNTHETIC SAMPLE · UI checks only\nNot a camera or detector result"
    }
#endif
}
