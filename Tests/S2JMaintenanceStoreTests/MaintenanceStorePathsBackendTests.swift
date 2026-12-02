import S2JMaintenanceStore
import XCTest

final class MaintenanceStorePathsBackendTests: XCTestCase {
    func testActiveBackendWithEnvironmentOverride() {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        setenv("S2J_MAINTENANCE_STORE_ROOT", root.path, 1)
        defer {
            unsetenv("S2J_MAINTENANCE_STORE_ROOT")
            try? FileManager.default.removeItem(at: root)
        }
        XCTAssertEqual(MaintenanceStorePaths.activeBackend(), .environmentOverride)
    }

    func testActiveBackendWithoutOverrideUsesAppGroupOrFallback() {
        unsetenv("S2J_MAINTENANCE_STORE_ROOT")
        let backend = MaintenanceStorePaths.activeBackend()
        XCTAssertTrue(backend == .appGroup || backend == .applicationSupportFallback)
    }
}
