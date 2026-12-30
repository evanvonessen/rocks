import XCTest

final class LaunchTests: XCTestCase {
  @MainActor
  func testConcertsOpens() {
    let app = XCUIApplication()
    app.launch()
    XCTAssertTrue(app.navigationBars["Concerts"].waitForExistence(timeout: 10))
  }
}
