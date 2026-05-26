public struct NavigationMappingController {
    public var isEnabled: Bool

    public init(isEnabled: Bool = true) {
        self.isEnabled = isEnabled
    }

    public func action(forButtonNumber buttonNumber: Int64) -> NavigationAction? {
        guard isEnabled else {
            return nil
        }

        return ButtonMapper.action(forButtonNumber: buttonNumber)
    }
}
