import Foundation

/// App Group 上の `user-state.json` のルート（スキーマ v1）。
public struct MaintenanceUserState: Codable, Sendable, Equatable {
    /// JSON スキーマのバージョン番号。
    public var schemaVersion: Int
    /// 各メンテナンス軸でユーザーが確認済みとした記録。
    public var acknowledgments: MaintenanceAcknowledgments

    /// 既定のスキーマ版と確認記録で状態を作る。
    public init(schemaVersion: Int = 1, acknowledgments: MaintenanceAcknowledgments = .init()) {
        self.schemaVersion = schemaVersion
        self.acknowledgments = acknowledgments
    }
}

/// brew / npm / composer ごとの確認済み記録をまとめる。
public struct MaintenanceAcknowledgments: Codable, Sendable, Equatable {
    /// Homebrew 関連の軸別確認。
    public var brew: MaintenanceBrewAcknowledgments?
    /// npm 軸の確認。
    public var npm: MaintenanceAxisAcknowledgment?
    /// composer 軸の確認。
    public var composer: MaintenanceAxisAcknowledgment?

    /// 各スライスの確認記録を任意で渡して作る。
    public init(
        brew: MaintenanceBrewAcknowledgments? = nil,
        npm: MaintenanceAxisAcknowledgment? = nil,
        composer: MaintenanceAxisAcknowledgment? = nil
    ) {
        self.brew = brew
        self.npm = npm
        self.composer = composer
    }
}

/// outdated / doctor / vulns それぞれの確認済み状態。
public struct MaintenanceBrewAcknowledgments: Codable, Sendable, Equatable {
    /// 更新可能パッケージ軸の確認。
    public var outdated: MaintenanceAxisAcknowledgment?
    /// doctor 警告軸の確認。
    public var doctor: MaintenanceAxisAcknowledgment?
    /// 脆弱性軸の確認。
    public var vulns: MaintenanceAxisAcknowledgment?

    /// brew 内の各軸の確認記録を任意で渡して作る。
    public init(
        outdated: MaintenanceAxisAcknowledgment? = nil,
        doctor: MaintenanceAxisAcknowledgment? = nil,
        vulns: MaintenanceAxisAcknowledgment? = nil
    ) {
        self.outdated = outdated
        self.doctor = doctor
        self.vulns = vulns
    }
}

/// あるメンテナンス軸を「見た／対応した」と記録するための日時とフィンガープリント。
public struct MaintenanceAxisAcknowledgment: Codable, Sendable, Equatable {
    /// ユーザーが確認した日時。
    public var acknowledgedAt: Date?
    /// 確認時点のスナップショット内容を表すフィンガープリント。
    public var fingerprint: String?

    /// 確認日時とフィンガープリントを任意で渡して作る。
    public init(acknowledgedAt: Date? = nil, fingerprint: String? = nil) {
        self.acknowledgedAt = acknowledgedAt
        self.fingerprint = fingerprint
    }
}
