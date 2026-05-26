import Foundation

final class LaunchAtLoginController {
    private let fileManager: FileManager
    private let launchAgentsDirectory: URL
    private let plistURL: URL

    init(
        fileManager: FileManager = .default,
        homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser
    ) {
        self.fileManager = fileManager
        self.launchAgentsDirectory = homeDirectory.appendingPathComponent("Library/LaunchAgents", isDirectory: true)
        self.plistURL = launchAgentsDirectory.appendingPathComponent("local.imoon.MouseSideNav.plist")
    }

    var isEnabled: Bool {
        fileManager.fileExists(atPath: plistURL.path)
    }

    func setEnabled(_ enabled: Bool) throws {
        if enabled {
            try enable()
        } else {
            try disable()
        }
    }

    private func enable() throws {
        try fileManager.createDirectory(at: launchAgentsDirectory, withIntermediateDirectories: true)

        guard let executableURL = Bundle.main.executableURL else {
            throw LaunchAtLoginError.missingExecutable
        }

        let plist: [String: Any] = [
            "Label": "local.imoon.MouseSideNav",
            "ProgramArguments": [
                executableURL.path
            ],
            "RunAtLoad": true
        ]

        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        try data.write(to: plistURL, options: .atomic)
    }

    private func disable() throws {
        if fileManager.fileExists(atPath: plistURL.path) {
            try fileManager.removeItem(at: plistURL)
        }
    }
}

enum LaunchAtLoginError: LocalizedError {
    case missingExecutable

    var errorDescription: String? {
        "无法找到应用程序的可执行文件。"
    }
}
