import Foundation

/// Christmas theme: on from December 1 to January 6 unless the user turns it off.
@MainActor
final class SantaMode: ObservableObject {
    static let shared = SantaMode()
    nonisolated static let enabledKey = "santaMode"

    @Published private(set) var isSeason: Bool
    @Published var isEnabled: Bool {
        didSet { defaults.set(isEnabled, forKey: Self.enabledKey) }
    }

    var isActive: Bool { isSeason && isEnabled }

    private let defaults: UserDefaults
    private let now: () -> Date

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
        isSeason = Self.isSeason(now())
        isEnabled = defaults.object(forKey: Self.enabledKey) as? Bool ?? true
        NotificationCenter.default.addObserver(forName: .NSCalendarDayChanged, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    func refresh() {
        isSeason = Self.isSeason(now())
    }

    nonisolated static func isSeason(_ date: Date, calendar: Calendar = .current) -> Bool {
        let day = calendar.dateComponents([.month, .day], from: date)
        return day.month == 12 || (day.month == 1 && (day.day ?? 0) <= 6)
    }
}
