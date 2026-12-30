import XCTest

@MainActor
final class LaunchTests: XCTestCase {
  func testShowDetailsAndBookmarks() {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    openCalendar(app)
    let info = app.buttons["Show details for STS9"]
    XCTAssertTrue(info.wait(for: \.isHittable, toEqual: true, timeout: 10))
    info.tap()
    let address = app.buttons["Copy address"]
    XCTAssertTrue(address.waitForExistence(timeout: 5))
    XCTAssertTrue(app.staticTexts["Ages 18+"].exists)
    XCTAssertEqual(address.value as? String, "429 Castro Street, San Francisco, CA 94114")
    address.tap()
    XCTAssertTrue(app.buttons["Address copied"].waitForExistence(timeout: 5))

    let details = app.navigationBars["Show details"]
    details.buttons["Save STS9"].tap()
    XCTAssertTrue(details.buttons["Unsave STS9"].waitForExistence(timeout: 5))
    details.buttons["Close"].tap()
    XCTAssertTrue(details.waitForNonExistence(timeout: 5))
    app.terminate()

    openCalendar(app)
    let saved = app.buttons["Saved"]
    XCTAssertTrue(saved.wait(for: \.isHittable, toEqual: true, timeout: 10))
    saved.tap()
    XCTAssertTrue(saved.wait(for: \.isSelected, toEqual: true, timeout: 5))
    XCTAssertTrue(app.buttons["Unsave STS9"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.buttons["Show details for Rin"].waitForNonExistence(timeout: 5))
  }

  func testAreaFilter() {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    openCalendar(app)
    XCTAssertTrue(app.buttons["Concert areas"].waitForExistence(timeout: 12))
    app.buttons["Concert areas"].tap()
    app.buttons["Oakland"].tap()
    XCTAssertEqual(app.buttons["Oakland"].value as? String, "Selected")
    app.buttons["Done"].tap()
    XCTAssertTrue(app.buttons["Show details for fakemink"].waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons["Show details for STS9"].exists)
  }

  private func openCalendar(_ app: XCUIApplication) {
    continueAfterFailure = false
    app.launch()
    let concerts = app.tabBars.buttons["Concerts"]
    XCTAssertTrue(concerts.wait(for: \.isHittable, toEqual: true, timeout: 15))
    concerts.tap()
    XCTAssertTrue(app.navigationBars["Concerts"].waitForExistence(timeout: 12))
  }
}
