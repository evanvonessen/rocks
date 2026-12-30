import XCTest

@MainActor
final class DataUseTests: XCTestCase {
  func testGuestCanReadAboutDataBeforeSigningIn() {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    app.launch()
    let profile = app.tabBars.buttons["Profile"]
    XCTAssertTrue(profile.waitForExistence(timeout: 15))
    profile.tap()
    app.buttons["Your data"].tap()
    XCTAssertTrue(app.navigationBars["Your data"].waitForExistence(timeout: 5))
    let note = "You choose cities yourself. Rocks doesn’t request your location or address book."
    XCTAssertTrue(app.staticTexts[note].exists)
  }
}
