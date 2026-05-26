import Testing
@testable import MouseSideNavCore

@Suite
struct ButtonMapperTests {
    @Test
    func buttonFourMapsToBack() {
        #expect(ButtonMapper.action(forButtonNumber: 3) == .back)
    }

    @Test
    func buttonFiveMapsToForward() {
        #expect(ButtonMapper.action(forButtonNumber: 4) == .forward)
    }

    @Test
    func otherButtonsDoNotMap() {
        #expect(ButtonMapper.action(forButtonNumber: 0) == nil)
        #expect(ButtonMapper.action(forButtonNumber: 1) == nil)
        #expect(ButtonMapper.action(forButtonNumber: 2) == nil)
        #expect(ButtonMapper.action(forButtonNumber: 5) == nil)
    }

    @Test
    func disabledControllerBlocksMapping() {
        let controller = NavigationMappingController(isEnabled: false)
        #expect(controller.action(forButtonNumber: 3) == nil)
        #expect(controller.action(forButtonNumber: 4) == nil)
    }

    @Test
    func enabledControllerAllowsMapping() {
        let controller = NavigationMappingController(isEnabled: true)
        #expect(controller.action(forButtonNumber: 3) == .back)
        #expect(controller.action(forButtonNumber: 4) == .forward)
    }
}
