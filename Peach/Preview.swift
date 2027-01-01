import SwiftUI
import MobileDataCore

@main
struct UsagePreview: App {
    @StateObject private var model = DashboardModel()
    var body: some Scene {
        WindowGroup { RootView().environmentObject(model) }
    }
}

// This adapter only belongs to the preview target. The real tab views and
// billing logic run without App Groups, notifications or widget updates.
@MainActor
final class DashboardModel: ObservableObject {
    @Published private(set) var report: UsageReport?
    @Published private(set) var history: [CycleSummary] = []
    @Published private(set) var plan: PlanConfig = .default
    private let service = UsageFixture.make(overCap: ProcessInfo.processInfo.arguments.contains("--over-cap"))

    init() { onForeground() }

    func onForeground() {
        report = service.report()
        history = service.cycleHistory()
        plan = service.currentState().plan
    }

    func savePlan(_ newPlan: PlanConfig) {
        service.updatePlan { $0 = newPlan }
        onForeground()
    }

    func calibrate(usedThisCycleGB: Double) -> Bool {
        let applied = service.calibrate(usedThisCycle: DataSize(gigabytes: usedThisCycleGB))
        onForeground()
        return applied
    }

    func requestNotificationPermission() {}
}
