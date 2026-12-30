import XCTest

@MainActor
final class LaunchTests: XCTestCase {
  func testShowDetailsAndBookmarks() {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    app.launch()
    XCTAssertTrue(app.tabBars.buttons["Concerts"].waitForExistence(timeout: 15))
    app.tabBars.buttons["Concerts"].tap()
    XCTAssertTrue(app.navigationBars["Concerts"].waitForExistence(timeout: 12))
    app.buttons["Show details for STS9"].tap()
    let address = app.buttons["Copy address"]
    XCTAssertTrue(address.waitForExistence(timeout: 5))
    XCTAssertEqual(address.value as? String, "429 Castro Street, San Francisco, CA 94114")
    address.tap()
    XCTAssertTrue(app.buttons["Address copied"].waitForExistence(timeout: 3))
    app.buttons["Save STS9"].firstMatch.tap()
    app.buttons["Close"].tap()
    app.terminate()
    app.launch()
    XCTAssertTrue(app.tabBars.buttons["Concerts"].waitForExistence(timeout: 15))
    app.tabBars.buttons["Concerts"].tap()
    XCTAssertTrue(app.buttons["Saved"].waitForExistence(timeout: 10))
    app.buttons["Saved"].tap()
    XCTAssertTrue(app.buttons["Unsave STS9"].waitForExistence(timeout: 4))
    XCTAssertFalse(app.buttons["Show details for Rin"].exists)
  }

  func testAreaFilter() {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    app.launch()
    XCTAssertTrue(app.tabBars.buttons["Concerts"].waitForExistence(timeout: 15))
    app.tabBars.buttons["Concerts"].tap()
    XCTAssertTrue(app.buttons["Concert areas"].waitForExistence(timeout: 12))
    app.buttons["Concert areas"].tap()
    app.buttons["Oakland"].tap()
    XCTAssertEqual(app.buttons["Oakland"].value as? String, "Selected")
    app.buttons["Done"].tap()
    XCTAssertTrue(app.buttons["Show details for fakemink"].waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons["Show details for STS9"].exists)
  }
}
