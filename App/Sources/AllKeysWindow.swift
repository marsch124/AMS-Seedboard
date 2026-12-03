import SwiftUI
import SeedboardCore
import AMSKeys

// 0.20: the shared "All keys" window (the AMS-Keys package) with Seedboard's keys. ? (while the board has the
// keys and no words are typed), View ▸ Show All Keys, and Help ▸ All Keys open it. The keys are fixed, so the
// window has no Open Settings button. Help opens "How it works".

@MainActor
final class KeysDesk: ObservableObject {
    static let shared = KeysDesk()
    @Published var showKeys = false
    /// iPhone and iPad: "How it works" over the board, after Help was pressed in the window.
    @Published var showGuide = false
}

struct AllKeysWindow: View {
    @ObservedObject private var desk = KeysDesk.shared

    private var groups: [KeysGroup] {
        #if os(macOS)
        let mac = true
        #else
        let mac = false
        #endif
        return AllKeys.cards(mac: mac).map { c in
            KeysGroup(title: c.title, rows: c.lines.map { KeysRow(id: $0.id, symbol: $0.symbol, title: $0.title, key: $0.key) })
        }
    }

    var body: some View {
        KeysWindow(groups: groups, tint: Theme.text(.boards),
                   openHelp: {
                       desk.showKeys = false
                       #if os(macOS)
                       MacDesk.shared.showGuide(.how)
                       #else
                       DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { desk.showGuide = true }
                       #endif
                   },
                   done: { desk.showKeys = false })
    }
}

/// On the whole window: the All keys sheet, and (iPhone, iPad) the guide it can open.
struct AllKeysHost: ViewModifier {
    @ObservedObject private var desk = KeysDesk.shared

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $desk.showKeys) { AllKeysWindow() }
            #if !os(macOS)
            .sheet(isPresented: $desk.showGuide) {
                NavigationStack {
                    GuidePage()
                        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { desk.showGuide = false } } }
                }
            }
            #endif
    }
}
