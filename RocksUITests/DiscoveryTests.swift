import XCTest

@MainActor
final class DiscoveryTests: XCTestCase {
  func testSwipesAndUndo() {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    app.launch()
    XCTAssertTrue(app.buttons["Concert areas"].waitForExistence(timeout: 15))
    capture(app, name: "For You")
    app.tabBars.buttons["Discover"].tap()
    XCTAssertTrue(app.buttons["Like STS9"].waitForExistence(timeout: 5))
    capture(app, name: "Discover")
    app.tabBars.buttons["Listen"].tap()
    let card = app.descendants(matching: .any)["artist-card"]
    XCTAssertTrue(card.waitForExistence(timeout: 5))
    capture(app, name: "Listen")
    card.swipeLeft()
    XCTAssertTrue(app.buttons["Like Rin"].waitForExistence(timeout: 5))
    app.buttons["Undo"].tap()
    XCTAssertTrue(app.buttons["Like STS9"].waitForExistence(timeout: 5))
    card.swipeRight()
    XCTAssertTrue(app.buttons["Like Rin"].waitForExistence(timeout: 5))
    app.tabBars.buttons["Profile"].tap()
    app.buttons["liked-artists"].tap()
    XCTAssertTrue(app.buttons["Undo choice for STS9"].waitForExistence(timeout: 5))
    app.buttons["Undo choice for STS9"].tap()
    XCTAssertFalse(app.buttons["Undo choice for STS9"].exists)
  }

  private func capture(_ app: XCUIApplication, name: String) {
    let image = XCTAttachment(screenshot: app.screenshot())
    image.name = name
    image.lifetime = .keepAlways
    add(image)
  }
}
