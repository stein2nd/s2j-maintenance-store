import Foundation

/// 実際に選択された Maintenance Store のバックエンド (§2.1 / §2.4)。
public enum MaintenanceStoreBackend: String, Sendable, Equatable {
    case appGroup
    case applicationSupportFallback
    case environmentOverride
}

/// App Group・環境変数・Application Support から共有ストアの URL を解決する。
public enum MaintenanceStorePaths {
    /// メンテナンス用 App Group の識別子。
    public static let appGroupIdentifier = "group.com.s2j.maintenance"
    /// ストアルート直下のサブディレクトリ名。
    public static let maintenanceSubdirectory = "S2JMaintenance"
    /// スナップショット JSON のファイル名。
    public static let snapshotFileName = "maintenance-snapshot.json"
    /// ユーザー状態 JSON のファイル名。
    public static let userStateFileName = "user-state.json"

    /// 環境変数・App Group・フォールバックの順で書き込み可能なストアルート URL を返す。
    public static func storeRoot(fileManager: FileManager = .default) -> URL {
        if let override = ProcessInfo.processInfo.environment["S2J_MAINTENANCE_STORE_ROOT"],
           !override.isEmpty
        {
            return URL(fileURLWithPath: override, isDirectory: true)
                .appendingPathComponent(maintenanceSubdirectory, isDirectory: true)
        }
        if let appGroupRoot = writableAppGroupStoreRoot(fileManager: fileManager) {
            return appGroupRoot
        }
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return appSupport
            .appendingPathComponent("com.s2j.CozyBrew", isDirectory: true)
            .appendingPathComponent(maintenanceSubdirectory, isDirectory: true)
    }

    /// `maintenance-snapshot.json` のフルパスを返す。
    public static func maintenanceSnapshotURL(fileManager: FileManager = .default) -> URL {
        storeRoot(fileManager: fileManager).appendingPathComponent(snapshotFileName)
    }

    /// `user-state.json` のフルパスを返す。
    public static func userStateURL(fileManager: FileManager = .default) -> URL {
        storeRoot(fileManager: fileManager).appendingPathComponent(userStateFileName)
    }

    /// ストアディレクトリが無ければ作成し、その URL を返す。
    public static func ensureStoreDirectory(fileManager: FileManager = .default) throws -> URL {
        let root = storeRoot(fileManager: fileManager)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    /// いまのプロセスで実際に使われているストアバックエンドの種類を返す。
    public static func activeBackend(fileManager: FileManager = .default) -> MaintenanceStoreBackend {
        if let override = ProcessInfo.processInfo.environment["S2J_MAINTENANCE_STORE_ROOT"],
           !override.isEmpty
        {
            return .environmentOverride
        }
        if writableAppGroupStoreRoot(fileManager: fileManager) != nil {
            return .appGroup
        }
        return .applicationSupportFallback
    }

    /// App Group コンテナの URL。取得できない場合は nil。
    public static func appGroupContainerURL(fileManager: FileManager = .default) -> URL? {
        fileManager.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier)
    }

    /// 書き込み可能な App Group 内ストアルート。不可なら nil。
    private static func writableAppGroupStoreRoot(fileManager: FileManager) -> URL? {
        guard
            let container = fileManager.containerURL(
                forSecurityApplicationGroupIdentifier: appGroupIdentifier
            ),
            fileManager.isWritableFile(atPath: container.path)
        else {
            return nil
        }
        return container.appendingPathComponent(maintenanceSubdirectory, isDirectory: true)
    }
}

/// `maintenance-snapshot.json` を読み取るだけの公開 API。
public enum MaintenanceSnapshotReader {
    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    /// 共有ストアからスナップショットを読み込む。ファイルが無い場合は nil。
    public static func load(fileManager: FileManager = .default) throws -> MaintenanceSnapshot? {
        let url = MaintenanceStorePaths.maintenanceSnapshotURL(fileManager: fileManager)
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        let data = try Data(contentsOf: url)
        return try decoder.decode(MaintenanceSnapshot.self, from: data)
    }
}
