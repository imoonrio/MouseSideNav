public enum ButtonMapper {
    public static func action(forButtonNumber buttonNumber: Int64) -> NavigationAction? {
        switch buttonNumber {
        case 3:
            return .back
        case 4:
            return .forward
        default:
            return nil
        }
    }
}
