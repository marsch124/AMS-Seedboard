import SwiftUI
import SeedboardCore
import AMSKeys

// 0.20: the shared "All keys" window (the AMS-Keys package) with Seedboard's keys. ⇧⌘? (0.21, everywhere) and ? (while the board has the
// keys and no words are typed), View ▸ Show All Keys, and Help ▸ All Keys open it. The keys are fixed, so the
// window has no Open Settings button. Help opens "How it works".

@MainActor
final class KeysDesk: ObservableObject {
    static let shared = KeysDesk()
    @Published var showKeys = LaunchOptions.arguments.contains("-keys")   // -keys: for pictures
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
    #if os(macOS)
    @State private var monitor: Any?
    #endif

    func body(content: Content) -> some View {
        content
            #if os(macOS)
            // 0.21: ⇧⌘? is macOS's own key for "open the Help menu", taken before a menu item with that key is
            // asked. Caught here, ahead of the menus (as in PARAGON 382). Layout-free: the shifted key must be "?".
            .onAppear {
                guard monitor == nil else { return }
                monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                    let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
                    let key = event.charactersIgnoringModifiers
                    let shifted = event.characters(byApplyingModifiers: .shift)
                    if flags == [.command, .shift], shifted == "?" || key == "?" || key == "/" {
                        KeysDesk.shared.showKeys = true
                        return nil
                    }
                    return event
                }
            }
            .onDisappear { if let monitor { NSEvent.removeMonitor(monitor) }; monitor = nil }
            #else
            // iPad and iPhone with a keyboard: ⇧⌘? (a hidden button, no sign on screen).
            .background {
                Button("All keys") { KeysDesk.shared.showKeys = true }
                    .keyboardShortcut("?", modifiers: .command)
                    .frame(width: 0, height: 0).opacity(0).accessibilityHidden(true)
            }
            #endif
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
