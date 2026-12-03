import XCTest
@testable import SeedboardCore

/// 0.20: the All keys window.
final class AllKeys20Tests: XCTestCase {
    func testEveryToolLetterOfTheInsertMenuIsInTheList() {
        let keys = AllKeys.cards(mac: true).flatMap(\.lines).map(\.key)
        for t in MenuRules.tools + MenuRules.moreShapes {
            XCTAssertTrue(keys.contains(String(t.letter).uppercased()), t.name)
        }
    }

    func testTheIPadListHasNoMacOnlyKeys() {
        let keys = AllKeys.cards(mac: false).flatMap(\.lines).map(\.key)
        XCTAssertFalse(keys.contains("⌃⌘S"))
        XCTAssertTrue(AllKeys.cards(mac: true).flatMap(\.lines).map(\.key).contains("⌃⌘S"))
    }

    func testNoTwoLinesShareAKeyOrAnId_AndCardsStaySmall() {
        let lines = AllKeys.cards(mac: true).flatMap(\.lines)
        XCTAssertEqual(Set(lines.map(\.key)).count, lines.count)
        XCTAssertEqual(Set(lines.map(\.id)).count, lines.count)
        XCTAssertTrue(AllKeys.cards(mac: true).allSatisfy { $0.lines.count >= 2 && $0.lines.count <= 7 })
        XCTAssertTrue(lines.contains { $0.title == "Show all keys" && $0.key == "⇧⌘?" })
        XCTAssertFalse(lines.contains { $0.key == "⌘?" })
    }
}
