import XCTest

@MainActor
final class SpotifySettingsTests: XCTestCase {
  func testRequestsAccessOnlyAfterTheListenerChoosesToConnect() {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    app.launchEnvironment["ROCKS_TEST_SPOTIFY"] = "1"
    app.launch()
    let profile = app.tabBars.buttons["Profile"]
    XCTAssertTrue(profile.waitForExistence(timeout: 15))
    profile.tap()
    app.buttons["Spotify"].tap()
    XCTAssertTrue(app.buttons["Connect Spotify"].waitForExistence(timeout: 6))
    XCTAssertFalse(app.buttons["Disconnect Spotify"].exists)
    let image = XCTAttachment(screenshot: app.screenshot())
    image.name = "Spotify"
    image.lifetime = .keepAlways
    add(image)
  }
}
