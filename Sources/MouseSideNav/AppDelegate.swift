import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let eventTap = MouseEventTap()
    private let launchAtLogin = LaunchAtLoginController()
    private var menuController: StatusMenuController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.accessory)

        if !AccessibilityPermission.isTrusted {
            AccessibilityPermission.requestPrompt()
        }

        eventTap.start()
        menuController = StatusMenuController(eventTap: eventTap, launchAtLogin: launchAtLogin)
    }

    func applicationWillTerminate(_ notification: Notification) {
        eventTap.stop()
    }
}
