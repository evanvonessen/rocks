import XCTest

@MainActor
final class SpotifyLibraryTests: XCTestCase {
  func testBrowseAndDisconnect() {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    app.launchEnvironment["ROCKS_TEST_SPOTIFY"] = "library"
    app.launch()
    let profile = app.tabBars.buttons["Profile"]
    XCTAssertTrue(profile.waitForExistence(timeout: 15))
    profile.tap()
    app.buttons["Spotify"].tap()
    app.buttons["Browse library"].tap()
    XCTAssertTrue(app.staticTexts["High Water"].waitForExistence(timeout: 5))
    app.buttons["spotify-collection"].tap()
    app.buttons["Playlists"].tap()
    XCTAssertTrue(app.staticTexts["Late Night"].waitForExistence(timeout: 5))
    app.navigationBars.buttons.firstMatch.tap()
    app.buttons["Disconnect Spotify"].tap()
    XCTAssertTrue(app.buttons["Connect Spotify"].waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons["Browse library"].exists)
    app.tabBars.buttons["Listen"].tap()
    XCTAssertTrue(app.buttons["Like STS9"].waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons["Play on Spotify"].exists)
  }
}
