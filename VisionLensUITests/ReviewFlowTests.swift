import XCTest

final class ReviewFlowTests: XCTestCase {
    private func launch(_ extra: [String] = [], language: String = "en") -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--review-fixture", "-AppleLanguages", "(\(language))", "-AppleLocale", language == "ko" ? "ko_KR" : "en_US"] + extra
        app.launch()
        XCTAssertTrue(app.buttons["camera.review"].waitForExistence(timeout: 15))
        return app
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func reveal(_ element: XCUIElement, app: XCUIApplication) {
        for _ in 0..<5 {
            if element.isHittable { return }
            app.swipeUp()
        }
        XCTAssertTrue(element.isHittable)
    }

    func testCropWholeFrameAndClose() {
        let app = launch()
        capture("camera-synthetic")
        app.buttons["camera.review"].tap()
        let scope = app.staticTexts["review.scope"]
        XCTAssertTrue(scope.waitForExistence(timeout: 5))
        XCTAssertEqual(scope.label, "Object 1 only")
        capture("object-crop")
        app.buttons["review.target"].tap()
        app.buttons["Full frame"].tap()
        XCTAssertEqual(scope.label, "Full frame")
        capture("full-frame")
        let send = app.buttons["review.confirm"]
        reveal(send, app: app)
        XCTAssertFalse(send.isEnabled, "Cloud sends must stay disabled until separately approved.")
        capture("review-allowance-and-disabled-send")
        app.buttons["review.cancel"].tap()
        XCTAssertTrue(app.buttons["camera.review"].isHittable)
        app.buttons["camera.review"].tap()
        XCTAssertEqual(scope.label, "Object 1 only")
    }

    func testNoBoxesAndBackgroundRelease() {
        let app = launch(["--no-boxes"])
        app.buttons["camera.review"].tap()
        XCTAssertTrue(app.staticTexts["review.scope"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["review.scope"].label, "Full frame")
        capture("no-box-full-frame")
        let send = app.buttons["review.confirm"]
        reveal(send, app: app)
        XCTAssertFalse(send.isEnabled)
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.buttons["camera.review"].waitForExistence(timeout: 8))
        let visible = NSPredicate(format: "hittable == true")
        expectation(for: visible, evaluatedWith: app.buttons["camera.review"])
        waitForExpectations(timeout: 5)
    }

    func testSampleResultIsExplicit() {
        let app = launch(["--sample-response"])
        app.buttons["camera.review"].tap()
        let sample = app.buttons["review.sample"]
        XCTAssertTrue(sample.waitForExistence(timeout: 5))
        reveal(sample, app: app)
        sample.tap()
        let result = app.descendants(matching: .any).matching(identifier: "review.result").firstMatch
        XCTAssertTrue(result.waitForExistence(timeout: 5))
        XCTAssertTrue(result.label.contains("Sample response"))
        XCTAssertTrue(result.label.contains("not an AI result"))
        capture("sample-result-provenance")
        XCTAssertEqual(app.buttons["review.confirm"].label, "Check complete")
        XCTAssertFalse(app.buttons["review.confirm"].isEnabled)
        XCTAssertFalse(app.buttons["review.target"].isEnabled)
        let fresh = app.buttons["review.newFrame"]
        reveal(fresh, app: app)
        capture("completed-review-new-frame")
        fresh.tap()
        XCTAssertTrue(app.buttons["camera.review"].waitForExistence(timeout: 5))
        app.buttons["camera.review"].tap()
        XCTAssertEqual(app.buttons["review.confirm"].label, "Send this one image")
        XCTAssertFalse(app.descendants(matching: .any).matching(identifier: "review.result").firstMatch.exists)

    }

    func testKoreanLargeTextReview() {
        let app = launch(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"], language: "ko")
        app.buttons["camera.review"].tap()
        XCTAssertTrue(app.staticTexts["review.scope"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["review.scope"].label, "물체 1만")
        capture("korean-accessibility-text")
        let confirm = app.buttons["review.confirm"]
        reveal(confirm, app: app)
        XCTAssertFalse(confirm.isEnabled)
        capture("korean-accessibility-controls")
        app.buttons["review.cancel"].tap()
        XCTAssertTrue(app.buttons["camera.review"].isHittable)
    }

    func testSummaryWithoutCandidates() {
        let app = launch(["--no-boxes"])
        app.buttons["camera.summary"].tap()
        XCTAssertTrue(app.navigationBars["On-device summary"].waitForExistence(timeout: 5))
        capture("on-device-summary-unavailable")
        let confirm = app.buttons["review.confirm"]
        reveal(confirm, app: app)
        XCTAssertFalse(confirm.isEnabled)
        capture("summary-empty-action")
        app.buttons["review.cancel"].tap()
        XCTAssertTrue(app.buttons["camera.summary"].isHittable)
    }

    func testSampleLoadingCanBeStopped() {
        let app = launch(["--sample-response", "--sample-loading"])
        app.buttons["camera.review"].tap()
        let sample = app.buttons["review.sample"]
        XCTAssertTrue(sample.waitForExistence(timeout: 5))
        reveal(sample, app: app)
        sample.tap()
        let stop = app.buttons["review.stop"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        if !stop.isHittable { app.swipeDown() }
        XCTAssertEqual(app.buttons["review.confirm"].label, "Checking…")
        capture("sample-loading-cancellable")
        stop.tap()
        XCTAssertFalse(stop.exists)
        XCTAssertEqual(app.buttons["review.confirm"].label, "Send this one image")
        XCTAssertFalse(app.descendants(matching: .any).matching(identifier: "review.result").firstMatch.exists)
        app.buttons["review.cancel"].tap()
        XCTAssertTrue(app.buttons["camera.review"].waitForExistence(timeout: 5))
    }

    func testSampleFailureCanReturnToCamera() {
        let app = launch(["--sample-error"])
        app.buttons["camera.review"].tap()
        let sample = app.buttons["review.sample"]
        XCTAssertTrue(sample.waitForExistence(timeout: 5))
        reveal(sample, app: app)
        sample.tap()
        let error = app.descendants(matching: .any).matching(identifier: "review.error").firstMatch
        XCTAssertTrue(error.waitForExistence(timeout: 5))
        XCTAssertTrue(error.label.contains("no AI request was sent"))
        capture("sample-error-recovery")
        app.buttons["review.cancel"].tap()
        XCTAssertTrue(app.buttons["camera.review"].waitForExistence(timeout: 5))
    }

    func testJudgingWindowShowsSeparateAccessState() {
        let app = launch(["--judging-fixture"])
        app.buttons["camera.review"].tap()
        let status = app.staticTexts["review.judgingActive"]
        XCTAssertTrue(status.waitForExistence(timeout: 5))
        reveal(status, app: app)
        XCTAssertFalse(app.staticTexts["review.allowance"].exists)
        let send = app.buttons["review.confirm"]
        reveal(send, app: app)
        XCTAssertFalse(send.isEnabled)
        capture("synthetic-judging-active")
    }

    func testExpiredJudgingWindowKeepsLocalCameraAvailable() {
        let app = launch(["--judging-fixture", "--expired-judging-fixture"])
        app.buttons["camera.review"].tap()
        let status = app.staticTexts["review.judgingExpired"]
        XCTAssertTrue(status.waitForExistence(timeout: 5))
        reveal(status, app: app)
        capture("synthetic-judging-expired")
        let send = app.buttons["review.confirm"]
        reveal(send, app: app)
        XCTAssertFalse(send.isEnabled)
        app.buttons["review.cancel"].tap()
        XCTAssertTrue(app.buttons["camera.review"].waitForExistence(timeout: 5))
    }
}
