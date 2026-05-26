import ApplicationServices
import Foundation
import MouseSideNavCore

final class MouseEventTap {
    enum State: Equatable {
        case stopped
        case running
        case failed(String)
    }

    private var mappingController = NavigationMappingController(isEnabled: true)
    private let keySender: NavigationKeySender
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private(set) var state: State = .stopped

    var isEnabled: Bool {
        get { mappingController.isEnabled }
        set { mappingController.isEnabled = newValue }
    }

    init(keySender: NavigationKeySender = NavigationKeySender()) {
        self.keySender = keySender
    }

    func start() {
        guard eventTap == nil else {
            state = .running
            return
        }

        let mask = CGEventMask(1 << CGEventType.otherMouseDown.rawValue)
        let userInfo = Unmanaged.passUnretained(self).toOpaque()

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: MouseEventTap.callback,
            userInfo: userInfo
        ) else {
            state = .failed("无法创建全局鼠标监听，需要辅助功能权限。")
            return
        }

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)

        if let runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }

        CGEvent.tapEnable(tap: tap, enable: true)
        state = .running
    }

    func stop() {
        if let eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
        }

        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }

        eventTap = nil
        runLoopSource = nil
        state = .stopped
    }

    private func handle(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let eventTap {
                CGEvent.tapEnable(tap: eventTap, enable: true)
                state = .running
            }
            return Unmanaged.passUnretained(event)
        }

        guard type == .otherMouseDown else {
            return Unmanaged.passUnretained(event)
        }

        let buttonNumber = event.getIntegerValueField(.mouseEventButtonNumber)
        guard let action = mappingController.action(forButtonNumber: buttonNumber) else {
            return Unmanaged.passUnretained(event)
        }

        keySender.send(action)
        return nil
    }

    private static let callback: CGEventTapCallBack = { proxy, type, event, userInfo in
        guard let userInfo else {
            return Unmanaged.passUnretained(event)
        }

        let tap = Unmanaged<MouseEventTap>.fromOpaque(userInfo).takeUnretainedValue()
        return tap.handle(proxy: proxy, type: type, event: event)
    }
}
