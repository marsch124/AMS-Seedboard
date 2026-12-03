import Foundation

/// 0.20: the keys of Seedboard for the shared "All keys" window — the words, the key and a symbol, in small
/// topic cards. The keys are fixed (Seedboard has no page to change them). The letters of the Insert menu come
/// from `MenuRules`, so the list can never drift from the keys the board answers.
public enum AllKeys {
    public struct Line: Equatable {
        public let id: String, symbol: String, title: String, key: String
    }
    public struct Card: Equatable {
        public let title: String
        public let lines: [Line]
    }

    private static func l(_ id: String, _ symbol: String, _ title: String, _ key: String) -> Line {
        Line(id: id, symbol: symbol, title: title, key: key)
    }

    private static let toolSymbols: [String: String] = [
        "m": "point.3.connected.trianglepath.dotted", "b": "square", "d": "diamond", "a": "arrow.up.right",
        "n": "note.text", "t": "textformat", "f": "rectangle.dashed", "u": "app", "o": "circle",
    ]

    private static func tool(_ t: MenuRules.ToolLine) -> Line {
        l("tool-\(t.letter)", toolSymbols[String(t.letter)] ?? "square", t.name, String(t.letter).uppercased())
    }

    public static func cards(mac: Bool) -> [Card] {
        let tools = Dictionary(uniqueKeysWithValues: (MenuRules.tools + MenuRules.moreShapes).map { ($0.letter, $0) })
        func t(_ c: Character) -> Line { tool(tools[c]!) }
        return [
            Card(title: "Boards", lines: [
                l("new", "plus.square", "New board", "⌘N"),
                l("newblank", "square.and.pencil", "New blank board", "⇧⌘N"),
                l("send", "paperplane", "Send to PARAGON", "⌘↩"),
                l("print", "printer", "Print", "⌘P"),
                l("back", "chevron.backward", "Back from a door", "⌘["),
            ]),
            Card(title: "Make on the board", lines: [t("m"), t("b"), t("d"), t("u"), t("o")]),
            Card(title: "Add to the board", lines: [
                t("a"), t("n"), t("t"), t("f"),
                l("draw", "pencil.tip", "Draw", "S"),
                l("picture", "photo", "Picture", "P"),
            ]),
            Card(title: "Edit", lines: [
                l("undo", "arrow.uturn.backward", "Undo", "⌘Z"),
                l("redo", "arrow.uturn.forward", "Redo", "⇧⌘Z"),
                l("undolist", "list.bullet", "Undo list", "⌥⌘Z"),
                l("selectall", "checkmark.square", "Select all", "⌘A"),
                l("duplicate", "plus.square.on.square", "Duplicate", "⌘D"),
            ]),
            Card(title: "Look and marks", lines: [
                l("copylook", "paintbrush", "Copy look", "⌥⌘C"),
                l("pastelook", "paintbrush.pointed", "Paste look", "⌃⌥⌘V"),
                l("vote", "circle.fill", "Vote dot", "⌥⌘V"),
                l("todo", "checkmark.circle", "To do", "⇧⌘T"),
                l("today", "calendar", "Today's date in words", "⇧⌘D"),
            ]),
            Card(title: "Arrange", lines: [
                l("frame", "rectangle.dashed", "Put in a frame", "⇧⌘F"),
                l("list", "doc.on.clipboard", "Paste a list", "⇧⌘V"),
                l("grid", "square.grid.3x3", "Tidy into a grid", "⌥⌘G"),
                l("focus", "scope", "Focus on the frame", "⌥⌘F"),
                l("show", "play.rectangle", "Show frames", "⌥⌘P"),
            ]),
            Card(title: "View", lines: [
                l("zoomin", "plus.magnifyingglass", "Zoom in", "⌘+"),
                l("zoomout", "minus.magnifyingglass", "Zoom out", "⌘−"),
                l("actual", "1.magnifyingglass", "Actual size", "⌘0"),
                l("whole", "arrow.up.left.and.down.right.magnifyingglass", "Whole board", "⌘1"),
                l("chosen", "viewfinder", "Zoom to chosen", "⌘3"),
                l("read", "eye", "Read mode", "⌥⌘R"),
            ] + (mac ? [l("sidebar", "sidebar.left", "Hide or show the list", "⌃⌘S")] : [])),
            Card(title: "Help", lines: [
                l("keys", "keyboard", "Show all keys", "⇧⌘?"),
                l("keys-quick", "keyboard", "Show all keys, on a board", "?"),
            ] + (mac ? [l("guide", "questionmark.circle", "How it works", "Help menu")] : [])),
        ]
    }
}
