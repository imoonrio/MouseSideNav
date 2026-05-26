import ApplicationServices
import MouseSideNavCore

final class NavigationKeySender {
    private let source: CGEventSource?

    init(source: CGEventSource? = CGEventSource(stateID: .hidSystemState)) {
        self.source = source
    }

    func send(_ action: NavigationAction) {
        let keyCode: CGKeyCode

        switch action {
        case .back:
            keyCode = 33 // [
        case .forward:
            keyCode = 30 // ]
        }

        postCommandShortcut(keyCode: keyCode)
    }

    private func postCommandShortcut(keyCode: CGKeyCode) {
        let flags: CGEventFlags = .maskCommand
        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)

        keyDown?.flags = flags
        keyUp?.flags = flags
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }
}
