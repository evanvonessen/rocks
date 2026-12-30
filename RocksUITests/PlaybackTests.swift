import XCTest

@MainActor
final class PlaybackTests: XCTestCase {
  func testPlayPauseAndScrubWithoutChangingPreferences() {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    app.launchEnvironment["ROCKS_TEST_SPOTIFY"] = "player"
    app.launch()
    let listen = app.tabBars.buttons["Listen"]
    XCTAssertTrue(listen.waitForExistence(timeout: 15))
    listen.tap()
    let play = app.buttons["Play on Spotify"]
    XCTAssertTrue(play.waitForExistence(timeout: 6))
    play.tap()
    let pause = app.buttons["Pause on Spotify"]
    XCTAssertTrue(pause.waitForExistence(timeout: 6))
    pause.tap()
    XCTAssertTrue(play.waitForExistence(timeout: 6))
    let seek = app.sliders["Seek in Spotify"]
    XCTAssertTrue(seek.waitForExistence(timeout: 6))
    seek.adjust(toNormalizedSliderPosition: 0.65)
    XCTAssertTrue(seek.wait(for: \.exists, toEqual: true, timeout: 6))
    XCTAssertEqual(seek.normalizedSliderPosition, 0.65, accuracy: 0.06)
    XCTAssertFalse(app.buttons["Undo"].isEnabled)
    let image = XCTAttachment(screenshot: app.screenshot())
    image.name = "Player"
    image.lifetime = .keepAlways
    add(image)
  }
}
