import Foundation
import MobileDataCore
@main struct Check {
    static func main() {
        let calendar = Calendar(identifier: .gregorian)
        for month in 1...12 {
            for day in [1, 7, 11, 24, 28] {
                let date = calendar.date(from: DateComponents(year: 2027, month: month, day: day))!
                for over in [true, false] {
                    let service = UsageFixture.make(overCap: over, now: date)
                    let report = service.report(asOf: date)
                    precondition((report.summary.fractionUsed > 1) == over)
                    precondition(!report.dailyTotals.isEmpty && service.cycleHistory().count >= 2)
                    precondition(service.calibrate(usedThisCycle: DataSize(gigabytes: 3), now: date))
                    precondition(service.report(asOf: date).summary.used.gigabytes == 3)
                }
            }
        }
        print("120 preview scenarios passed")
    }
}
