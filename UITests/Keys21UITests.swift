import XCTest

/// 0.21: the real key press Shift-Command-? opens the All keys window (Mac: caught ahead of the Help menu; iPad: hidden ⌘? button).
final class Keys21UITests: XCTestCase {
    func testShiftCommandQuestionMarkOpensAllKeys() {
        let app = XCUIApplication()
        var arguments: [String] = []
        #if os(macOS)
        arguments += ["-ApplePersistenceIgnoreState", "YES"]
        #endif
        arguments.append("-sampleData")
        app.launchArguments = arguments
        app.launch()
        #if os(macOS)
        if !app.windows.firstMatch.waitForExistence(timeout: 5) { app.activate() }
        #endif
        sleep(3)
        app.typeKey("/", modifierFlags: [.command, .shift])
        XCTAssertTrue(app.staticTexts["All keys"].waitForExistence(timeout: 6))
    }
}
