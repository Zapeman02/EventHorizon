import Foundation
import Testing
@testable import EventHorizon

@MainActor
struct SantaModeTests {
    private let calendar = Calendar(identifier: .gregorian)

    private func date(_ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
    }

    private func defaults() -> UserDefaults {
        let name = "SantaModeTests-\(UUID())"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test func seasonRunsFromDecemberFirstToJanuarySixth() {
        #expect(!SantaMode.isSeason(date(11, 30), calendar: calendar))
        #expect(SantaMode.isSeason(date(12, 1), calendar: calendar))
        #expect(SantaMode.isSeason(date(12, 31), calendar: calendar))
        #expect(SantaMode.isSeason(date(1, 6), calendar: calendar))
        #expect(!SantaMode.isSeason(date(1, 7), calendar: calendar))
        #expect(!SantaMode.isSeason(date(7, 1), calendar: calendar))
    }

    @Test func activeOnlyInSeasonAndWhenEnabled() {
        let store = defaults()
        let december = SantaMode(defaults: store, now: { date(12, 4) })
        #expect(december.isActive)
        december.isEnabled = false
        #expect(!december.isActive)
        #expect(!SantaMode(defaults: defaults(), now: { date(3, 1) }).isActive)
    }

    @Test func turningItOffIsRemembered() {
        let store = defaults()
        SantaMode(defaults: store, now: { date(12, 4) }).isEnabled = false
        #expect(!SantaMode(defaults: store, now: { date(12, 4) }).isEnabled)
    }

    @Test func refreshPicksUpNewDay() {
        var today = date(11, 30)
        let mode = SantaMode(defaults: defaults(), now: { today })
        #expect(!mode.isSeason)
        today = date(12, 1)
        mode.refresh()
        #expect(mode.isSeason)
    }
}
