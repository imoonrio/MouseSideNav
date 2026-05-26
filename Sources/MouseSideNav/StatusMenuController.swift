import AppKit

final class StatusMenuController: NSObject {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()
    private let enabledItem = NSMenuItem()
    private let permissionItem = NSMenuItem()
    private let launchAtLoginItem = NSMenuItem()
    private let statusItemText = NSMenuItem()
    private let eventTap: MouseEventTap
    private let launchAtLogin: LaunchAtLoginController

    init(eventTap: MouseEventTap, launchAtLogin: LaunchAtLoginController) {
        self.eventTap = eventTap
        self.launchAtLogin = launchAtLogin
        super.init()
        configureMenu()
        refresh()
    }

    private func configureMenu() {
        if let image = menuBarImage() {
            image.isTemplate = true
            statusItem.button?.image = image
        } else {
            statusItem.button?.title = "<>"
        }
        statusItem.button?.toolTip = "鼠标侧键导航"

        statusItemText.isEnabled = false
        menu.addItem(statusItemText)
        menu.addItem(NSMenuItem.separator())

        enabledItem.target = self
        enabledItem.action = #selector(toggleEnabled)
        menu.addItem(enabledItem)

        permissionItem.title = "打开辅助功能权限设置"
        permissionItem.target = self
        permissionItem.action = #selector(requestPermission)
        menu.addItem(permissionItem)

        launchAtLoginItem.title = "开机自动启动"
        launchAtLoginItem.target = self
        launchAtLoginItem.action = #selector(toggleLaunchAtLogin)
        menu.addItem(launchAtLoginItem)

        menu.addItem(NSMenuItem.separator())
        let quitItem = NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    private func menuBarImage() -> NSImage? {
        let resourceURL = Bundle.main.url(forResource: "MenuBarIcon", withExtension: "pdf")
            ?? Bundle.module.url(forResource: "MenuBarIcon", withExtension: "pdf")

        guard let resourceURL else {
            return nil
        }

        let image = NSImage(contentsOf: resourceURL)
        image?.size = NSSize(width: 18, height: 18)
        return image
    }

    func refresh() {
        switch eventTap.state {
        case .running:
            statusItemText.title = AccessibilityPermission.isTrusted ? "状态：运行中" : "状态：需要辅助功能权限"
        case .stopped:
            statusItemText.title = "状态：已停止"
        case .failed(let message):
            statusItemText.title = "状态：\(message)"
        }

        enabledItem.title = eventTap.isEnabled ? "已启用" : "已停用"
        enabledItem.state = eventTap.isEnabled ? .on : .off
        launchAtLoginItem.state = launchAtLogin.isEnabled ? .on : .off
    }

    @objc private func toggleEnabled() {
        eventTap.isEnabled.toggle()
        if eventTap.isEnabled, eventTap.state != .running {
            eventTap.start()
        }
        refresh()
    }

    @objc private func requestPermission() {
        AccessibilityPermission.requestPrompt()
        AccessibilityPermission.openSettings()
        if eventTap.isEnabled, eventTap.state != .running {
            eventTap.start()
        }
        refresh()
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            try launchAtLogin.setEnabled(!launchAtLogin.isEnabled)
        } catch {
            let alert = NSAlert()
            alert.messageText = "无法更新开机自动启动"
            alert.informativeText = error.localizedDescription
            alert.runModal()
        }
        refresh()
    }

    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }
}
