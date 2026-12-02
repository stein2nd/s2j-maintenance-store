import Foundation

/// `user-state.json` の読み込みとアトミックな保存を行う。
public final class MaintenanceUserStateStore: @unchecked Sendable {
    private let lock = NSLock()
    private let fileManager: FileManager
    private let stateURL: URL

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    /// 保存先 URL を指定してストアを作る。省略時は共有ストアの既定パスを使う。
    public init(fileManager: FileManager = .default, stateURL: URL? = nil) {
        self.fileManager = fileManager
        self.stateURL = stateURL ?? MaintenanceStorePaths.userStateURL(fileManager: fileManager)
    }

    /// ディスクからユーザー状態を読み込む。ファイルが無い場合は nil。
    public func load() throws -> MaintenanceUserState? {
        lock.lock()
        defer { lock.unlock() }
        guard fileManager.fileExists(atPath: stateURL.path) else { return nil }
        let data = try Data(contentsOf: stateURL)
        return try decoder.decode(MaintenanceUserState.self, from: data)
    }

    /// ユーザー状態を JSON としてアトミックに書き込む。
    public func save(_ state: MaintenanceUserState) throws {
        lock.lock()
        defer { lock.unlock() }
        _ = try MaintenanceStorePaths.ensureStoreDirectory(fileManager: fileManager)
        let data = try encoder.encode(state)
        try data.write(to: stateURL, options: .atomic)
    }
}
