import CryptoKit
import Foundation

/// メンテナンス情報の内容から、比較用の SHA256 フィンガープリント文字列を作る。
@_spi(S2JFriend) public enum MaintenanceFingerprints {
    /// 文字列を SHA256 でハッシュし、`sha256:` 付きの十六進表現で返す。
    public static func sha256Prefixed(_ input: String) -> String {
        let data = Data(input.utf8)
        let digest = SHA256.hash(data: data)
        let hex = digest.map { String(format: "%02x", $0) }.joined()
        return "sha256:\(hex)"
    }

    /// 古いパッケージ名一覧から、内容が変わったか判別するフィンガープリントを作る。
    public static func outdated(packages: [String]) -> String {
        let sorted = packages.sorted()
        return sha256Prefixed(sorted.joined(separator: "\n"))
    }

    /// `brew doctor` の警告タイトル一覧からフィンガープリントを作る。
    public static func doctor(warningTitles: [String]) -> String {
        let sorted = warningTitles.sorted()
        return sha256Prefixed(sorted.joined(separator: "\n"))
    }

    /// 脆弱性の formula と ID の組からフィンガープリントを作る。
    public static func vulns(pairs: [(formula: String, vulnerabilityID: String)]) -> String {
        let sorted = pairs.map { "\($0.formula)\t\($0.vulnerabilityID)" }.sorted()
        return sha256Prefixed(sorted.joined(separator: "\n"))
    }
}
