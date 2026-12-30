import XCTest

@MainActor
final class LargeTextTests: XCTestCase {
  func testAreaLabelAndArtistActionsAtLargestSize() throws {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    app.launchArguments = [
      "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL",
    ]
    app.launch()
    let area = app.buttons["Concert areas"]
    XCTAssertTrue(area.waitForExistence(timeout: 15))
    try app.performAccessibilityAudit(for: .textClipped)
    app.tabBars.buttons["Listen"].tap()
    let like = app.buttons["Like STS9"]
    let pass = app.buttons["Pass STS9"]
    XCTAssertTrue(like.waitForExistence(timeout: 8))
    XCTAssertTrue(pass.waitForExistence(timeout: 8))
    // Each choice needs a row wide enough to keep its label together.
    XCTAssertGreaterThanOrEqual(like.frame.minY, pass.frame.maxY)
    XCTAssertGreaterThan(pass.frame.width, pass.frame.height)
    XCTAssertGreaterThan(like.frame.width, like.frame.height)
    app.swipeUp()
    let image = XCTAttachment(screenshot: app.screenshot())
    image.name = "Artist choices"
    image.lifetime = .keepAlways
    add(image)
  }
}
