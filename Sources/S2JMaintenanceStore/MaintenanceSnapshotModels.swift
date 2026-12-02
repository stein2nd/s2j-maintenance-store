import Foundation

/// App Group 上の `maintenance-snapshot.json` ルート (schema v1)。
public struct MaintenanceSnapshot: Codable, Sendable, Equatable {
    /// JSON スキーマのバージョン番号。
    public var schemaVersion: Int
    /// brew / npm / composer 各スライスの集まり。
    public var slices: MaintenanceSnapshotSlices

    /// スキーマ版本とスライス集合からスナップショットを作る。
    public init(schemaVersion: Int = 1, slices: MaintenanceSnapshotSlices) {
        self.schemaVersion = schemaVersion
        self.slices = slices
    }
}

/// メンテナンススナップショット内のスライス（ツール別の状態ブロック）。
public struct MaintenanceSnapshotSlices: Codable, Sendable, Equatable {
    /// Homebrew 由来のメンテナンス情報。
    public var brew: BrewMaintenanceSlice?
    /// npm 由来のメンテナンス情報。
    public var npm: BrewMaintenanceSlice?
    /// Composer 由来のメンテナンス情報。
    public var composer: BrewMaintenanceSlice?

    /// 各スライスを任意で渡して作る。
    public init(
        brew: BrewMaintenanceSlice? = nil,
        npm: BrewMaintenanceSlice? = nil,
        composer: BrewMaintenanceSlice? = nil
    ) {
        self.brew = brew
        self.npm = npm
        self.composer = composer
    }
}

/// あるプロデューサーが生成した、一つのツール向けメンテナンス状態ブロック。
public struct BrewMaintenanceSlice: Codable, Sendable, Equatable {
    /// このスライスを書き込んだアプリやコンポーネントの識別子。
    public var producer: String
    /// いまのスライス内容が生成された日時。
    public var generatedAt: Date
    /// 直前の生成日時（差分表示用）。
    public var previousGeneratedAt: Date?
    /// 収集時点の `brew --version` 相当の文字列。
    public var brewVersion: String?
    /// 件数サマリー（古いパッケージ数など）。
    public var counts: BrewMaintenanceCounts
    /// 各軸のデータがいつ更新されたか。
    public var freshness: BrewMaintenanceFreshness
    /// スキャンが完了したかどうかのフラグ。
    public var complete: BrewMaintenanceComplete
    /// 実行環境がサポートする機能。
    public var capabilities: BrewMaintenanceCapabilities
    /// 前回スナップショットからの差分。
    public var delta: BrewMaintenanceDelta
    /// 各軸の内容ハッシュ（確認済み判定用）。
    public var fingerprints: BrewMaintenanceFingerprints

    /// プロデューサーと生成日時を必須に、他フィールドは既定値で作る。
    public init(
        producer: String,
        generatedAt: Date,
        previousGeneratedAt: Date? = nil,
        brewVersion: String? = nil,
        counts: BrewMaintenanceCounts = .init(),
        freshness: BrewMaintenanceFreshness = .init(),
        complete: BrewMaintenanceComplete = .init(),
        capabilities: BrewMaintenanceCapabilities = .init(),
        delta: BrewMaintenanceDelta = .init(),
        fingerprints: BrewMaintenanceFingerprints = .init()
    ) {
        self.producer = producer
        self.generatedAt = generatedAt
        self.previousGeneratedAt = previousGeneratedAt
        self.brewVersion = brewVersion
        self.counts = counts
        self.freshness = freshness
        self.complete = complete
        self.capabilities = capabilities
        self.delta = delta
        self.fingerprints = fingerprints
    }
}

/// メンテナンス状況の数値カウント。
public struct BrewMaintenanceCounts: Codable, Sendable, Equatable {
    /// 更新可能な formula の数。
    public var outdatedFormulae: Int?
    /// 更新可能な cask の数。
    public var outdatedCasks: Int?
    /// `brew doctor` 警告の数。
    public var doctorWarnings: Int?
    /// 脆弱性のある formula の数。
    public var vulnerableFormulaCount: Int?
    /// 未対応の脆弱性エントリ数。
    public var openVulnerabilityCount: Int?

    /// 各カウントを任意で渡して作る。
    public init(
        outdatedFormulae: Int? = nil,
        outdatedCasks: Int? = nil,
        doctorWarnings: Int? = nil,
        vulnerableFormulaCount: Int? = nil,
        openVulnerabilityCount: Int? = nil
    ) {
        self.outdatedFormulae = outdatedFormulae
        self.outdatedCasks = outdatedCasks
        self.doctorWarnings = doctorWarnings
        self.vulnerableFormulaCount = vulnerableFormulaCount
        self.openVulnerabilityCount = openVulnerabilityCount
    }
}

/// 各メンテナンス軸のデータが最後に更新された日時。
public struct BrewMaintenanceFreshness: Codable, Sendable, Equatable {
    /// outdated 情報の取得日時。
    public var outdatedAt: Date?
    /// doctor 情報の取得日時。
    public var doctorAt: Date?
    /// 脆弱性スキャンの取得日時。
    public var vulnsAt: Date?

    /// 各軸の更新日時を任意で渡して作る。
    public init(outdatedAt: Date? = nil, doctorAt: Date? = nil, vulnsAt: Date? = nil) {
        self.outdatedAt = outdatedAt
        self.doctorAt = doctorAt
        self.vulnsAt = vulnsAt
    }
}

/// 長時間かかるスキャンが完了したかどうか。
public struct BrewMaintenanceComplete: Codable, Sendable, Equatable {
    /// 脆弱性スキャンが完了したか。
    public var vulnsScan: Bool?

    /// 完了フラグを任意で渡して作る。
    public init(vulnsScan: Bool? = nil) {
        self.vulnsScan = vulnsScan
    }
}

/// 現在の Homebrew 環境で使えるコマンドや機能。
public struct BrewMaintenanceCapabilities: Codable, Sendable, Equatable {
    /// `brew vulns` 系コマンドが使えるか。
    public var vulnsCommand: Bool?

    /// 能力フラグを任意で渡して作る。
    public init(vulnsCommand: Bool? = nil) {
        self.vulnsCommand = vulnsCommand
    }
}

/// 前回スナップショットから追加・削除された項目と数の変化。
public struct BrewMaintenanceDelta: Codable, Sendable, Equatable {
    /// 新たに outdated になった formula 名。
    public var outdatedFormulaeAdded: [String]
    /// outdated から外れた formula 名。
    public var outdatedFormulaeRemoved: [String]
    /// doctor 警告数の変化量。
    public var doctorWarningsDelta: Int
    /// 新たに脆弱と判定された formula 名。
    public var vulnerableFormulaeAdded: [String]
    /// 脆弱リストから外れた formula 名。
    public var vulnerableFormulaeRemoved: [String]
    /// 未対応脆弱性数の変化量。
    public var openVulnerabilityCountDelta: Int

    /// 差分配列と数値を任意で渡して作る。省略時は空・ゼロ。
    public init(
        outdatedFormulaeAdded: [String] = [],
        outdatedFormulaeRemoved: [String] = [],
        doctorWarningsDelta: Int = 0,
        vulnerableFormulaeAdded: [String] = [],
        vulnerableFormulaeRemoved: [String] = [],
        openVulnerabilityCountDelta: Int = 0
    ) {
        self.outdatedFormulaeAdded = outdatedFormulaeAdded
        self.outdatedFormulaeRemoved = outdatedFormulaeRemoved
        self.doctorWarningsDelta = doctorWarningsDelta
        self.vulnerableFormulaeAdded = vulnerableFormulaeAdded
        self.vulnerableFormulaeRemoved = vulnerableFormulaeRemoved
        self.openVulnerabilityCountDelta = openVulnerabilityCountDelta
    }
}

/// 各軸のスナップショット内容を一意に表すハッシュ文字列。
public struct BrewMaintenanceFingerprints: Codable, Sendable, Equatable {
    /// outdated 一覧のフィンガープリント。
    public var outdated: String?
    /// doctor 警告のフィンガープリント。
    public var doctor: String?
    /// 脆弱性情報のフィンガープリント。
    public var vulns: String?

    /// 各軸のフィンガープリントを任意で渡して作る。
    public init(outdated: String? = nil, doctor: String? = nil, vulns: String? = nil) {
        self.outdated = outdated
        self.doctor = doctor
        self.vulns = vulns
    }
}

/// スナップショット内でマージ対象になりうるスライスの種類。
public enum BrewMaintenanceSliceKey: String, Sendable {
    case brew
    case npm
    case composer
}

/// Homebrew スライス内で独立に更新できるメンテナンス軸。
public enum BrewMaintenanceAxis: String, Sendable {
    case outdated
    case doctor
    case vulns
}
