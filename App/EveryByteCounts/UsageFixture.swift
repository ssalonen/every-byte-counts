#if DEBUG
import Foundation
import MobileDataCore

enum UsageFixture {
    private final class Counter: CounterReader {
        var usage = DataSize.zero
        func read() -> CounterReading { CounterReading(cellular: usage, wifi: .zero) }
    }

    static func make(overCap: Bool, now: Date = Date()) -> MobileDataService {
        let calendar = Calendar(identifier: .gregorian)
        // Keep at least a week of the current cycle visible across month boundaries.
        let start = calendar.date(byAdding: .day, value: -10, to: now)!
        let reset = calendar.component(.day, from: start)
        let plan = PlanConfig(capGB: overCap ? 5 : 20, cycleResetDay: reset)
        let counter = Counter()
        let service = MobileDataService(store: InMemoryDataStore(AppState(plan: plan)), reader: counter)
        for daysAgo in (0...100).reversed() {
            let time = calendar.date(byAdding: .day, value: -daysAgo, to: now)!
            counter.usage = counter.usage + DataSize(gigabytes: [0.25, 0.5, 1, 1.25][daysAgo % 4])
            service.sample(now: time)
        }
        return service
    }
}
#endif
