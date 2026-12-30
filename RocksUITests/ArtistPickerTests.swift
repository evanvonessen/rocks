import XCTest

@MainActor
final class ArtistPickerTests: XCTestCase {
  func testAnOpeningActCanBringAShowToForYou() {
    let app = XCUIApplication()
    app.launchEnvironment["ROCKS_TEST_LIBRARY"] = UUID().uuidString
    app.launch()
    let pick = app.buttons["Pick artists"]
    XCTAssertTrue(pick.waitForExistence(timeout: 15))
    pick.tap()
    let opener = app.buttons["Anthony Green"]
    XCTAssertTrue(opener.waitForExistence(timeout: 5))
    opener.tap()
    XCTAssertEqual(opener.value as? String, "Liked")
    app.buttons["Done"].tap()
    let featured = app.buttons["featured-show"]
    XCTAssertTrue(featured.waitForExistence(timeout: 6))
    XCTAssertEqual(featured.value as? String, "Portugal. The Man")
    featured.tap()
    XCTAssertTrue(app.staticTexts["With Anthony Green"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.staticTexts["All ages"].exists)
    let image = XCTAttachment(screenshot: app.screenshot())
    image.name = "Lineup"
    image.lifetime = .keepAlways
    add(image)
  }
}
