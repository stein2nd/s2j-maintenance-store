# S2J Maintenance Store

[![License: GPL v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](https://www.gnu.org/)
[![Xcode](https://img.shields.io/badge/Xcode-26.5-blue?logo=xcode&logoColor=white)](https://developer.apple.com/xcode/)
[![Swift](https://img.shields.io/badge/Swift-6.3-blue?logo=Swift&logoColor=white)](https://www.swift.org)
[![macOS](https://img.shields.io/badge/macOS-15.0+-blue?logo=apple&logoColor=white)](https://www.apple.com/macos/)

## Description

<!-- 
**S2J Maintenance Store** (`S2JMaintenanceStore`) is a **macOS-only** Swift package responsible for reading, writing, and merging the `maintenance-snapshot.json` and `user-state.json` files shared among S2J friend applications. The implementation was originally an SPM target within [S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew), but has been extracted into this repository.
 -->

**S2J Maintenance Store** (`S2JMaintenanceStore`) は、S2J の friend アプリケーション間で共有する `maintenance-snapshot.json` / `user-state.json` の読み書きと merge を担う **macOS 専用** Swift パッケージです。実装はもともと [S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) 内の SPM ターゲットでしたが、本リポジトリに切り出されています。

<!-- 
| Consumer | Purpose |
| --- | --- |
| [S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) | Merge `slices.brew` (Outdated / Doctor / vulns, etc.) |
| [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) | Read + merge `npm` / `composer` slices via `@_spi(S2JFriend)` |
 -->

| 消費側 | 用途 |
| --- | --- |
| [S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) | `slices.brew` の merge (Outdated / Doctor / vulns 等) |
| [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) | 読取 + `@_spi(S2JFriend)` による `npm` / `composer` スライス merge |

<!-- 
The official version of the JSON contract and merge rules is [docs/maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md). For implementation status, see [docs/status.md](docs/status.md); for the index, see [docs/specs.md](docs/specs.md); and for CI, see [docs/SPEC_CICD.md](docs/SPEC_CICD.md).
 -->

JSON 契約と merge 規則の正本は [docs/maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) です。実装状況は [docs/status.md](docs/status.md)、索引は [docs/specs.md](docs/specs.md)、CI は [docs/SPEC_CICD.md](docs/SPEC_CICD.md) を参照してください。

## Features

<!-- 
* **Shared JSON Store**: App Group `group.com.s2j.maintenance`, environment variable overrides, Application Support fallback ([maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) §2)
* **Read APIs**: Public `MaintenanceSnapshotReader`, `MaintenanceStorePaths`
* **User State**: `MaintenanceUserStateStore` for `user-state.json`
* **Merge (Friend)**: `MaintenanceSnapshotMerger` / `MaintenanceFingerprints` with `@_spi(S2JFriend)` (Verify slice writers by bundle ID)
* **Models**: `MaintenanceSnapshot`, `BrewMaintenanceSlice`, axes and slice keys (`BrewMaintenanceAxis` / `BrewMaintenanceSliceKey`)
* **Quality**: Unit tests (Merger / Paths); Periphery master branch in this repo. CI runs **3** GitHub Actions (`Lint Docs` / `Swift Quality` / `Swift Test`; excludes `test-ios`, UI snapshots, and `version-check`)
 -->

* **共有 JSON ストア**: App Group `group.com.s2j.maintenance`、環境変数オーバーライド、Application Support フォールバック ([maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) §2)
* **読取 API**: 公開 `MaintenanceSnapshotReader`、`MaintenanceStorePaths`
* **ユーザー状態**: `user-state.json` 向け `MaintenanceUserStateStore`
* **merge (friend)**: `@_spi(S2JFriend)` の `MaintenanceSnapshotMerger` / `MaintenanceFingerprints` (bundle ID でスライス writer を検証)
* **モデル**: `MaintenanceSnapshot`、`BrewMaintenanceSlice`、軸・スライスキー (`BrewMaintenanceAxis` / `BrewMaintenanceSliceKey`)
* **品質**: ユニットテスト (Merger / Paths)、本リポで Periphery 正本。CI は GitHub Actions **3本** (`Lint Docs` / `Swift Quality` / `Swift Test`。`test-ios` / UI スナップショット / `version-check` なし)

## License

<!-- 
This project is licensed under the GPL v3.0 or later. For details, please refer to the [LICENSE](LICENSE) file.
 -->

本プロジェクトは GPL v3.0以降ライセンスの下で提供されています。詳細は [LICENSE](LICENSE) ファイルを参照してください。

## Support and Contact

<!-- 
For support, feature requests, or bug reports, please visit the [GitHub Issues](https://github.com/stein2nd/s2j-maintenance-store/issues) page.
 -->

サポート、機能リクエスト、またはバグ報告については、[GitHub Issues](https://github.com/stein2nd/s2j-maintenance-store/issues) ページをご覧ください。

---

## Installation

### Requirements

<!-- 
* macOS v15.0 or later
* Xcode v26.5 or later
* Swift v6.3 or later (Must match the `.swift-version` and the `swift-tools-version` in `Package.swift`. If using `swiftly`, select version 6.3 as well)
 -->

* macOS v15.0+
* Xcode v26.5+
* Swift v6.3+ (`.swift-version` と `Package.swift` の `swift-tools-version` に一致。`swiftly` 利用時は同じ6.3を選択)

### Swift Package Manager

<!-- 
Add the following to `Package.swift`. In the friend application, it is common practice to use either **revision pin** or `branch: main` + `Package.resolved` ([SPEC_CICD.md](docs/SPEC_CICD.md) §6).
 -->

`Package.swift` に以下を追加します。friend アプリケーションでは **revision pin** または `branch: main` + `Package.resolved` の運用が一般的です ([SPEC_CICD.md](docs/SPEC_CICD.md) §6)。

```swift
dependencies: [
    .package(url: "https://github.com/stein2nd/s2j-maintenance-store.git", from: "0.0.6"),
    // Or a revision pin (e.g., a commit with the tag v0.0.6; see CHANGELOG / GitHub Releases)
],
targets: [
    .target(
        name: "MyFriendApp",
        dependencies: [
            .product(name: "S2JMaintenanceStore", package: "s2j-maintenance-store"),
        ]
    ),
]
```

<!-- 
Alternatively, you can add it from Xcode.
 -->

あるいは Xcode から追加します。

<!-- 
1. File → Add Package Dependency
2. Repository URL: `https://github.com/stein2nd/s2j-maintenance-store.git`
3. Select a branch or revision, and link `S2JMaintenanceStore` as the target
 -->

1. ファイル → パッケージ依存関係を追加
2. リポジトリ URL: `https://github.com/stein2nd/s2j-maintenance-store.git`
3. ブランチまたはリビジョンを選び、ターゲットに `S2JMaintenanceStore` をリンク

<!-- 
For targets that use the merge API, please enable `@_spi(S2JFriend)` in the build settings (as with Cozy Brew and CLI Manager).
 -->

merge API を使うターゲットでは、ビルド設定で `@_spi(S2JFriend)` を有効にしてください (Cozy Brew / CLI Manager と同様)。

## Usage

### macOS

<!-- 
Examples of **read-only** elements, such as dashboards:
 -->

ダッシュボードなど **読取のみ** の例:

```swift
import S2JMaintenanceStore

func loadSharedSnapshot() throws -> MaintenanceSnapshot? {
    try MaintenanceSnapshotReader.load()
}

func storeLocation() {
    let root = MaintenanceStorePaths.storeRoot()
    let backend = MaintenanceStorePaths.activeBackend()
    // If backend == .appGroup, then the shared store on the App Group
    _ = root
}
```

<!-- 
Example of `user-state.json`:
 -->

`user-state.json` の例:

```swift
let userStateStore = MaintenanceUserStateStore()
if let state = try userStateStore.load() {
    // MaintenanceUserState / MaintenanceAcknowledgments
}
try userStateStore.save(MaintenanceUserState(/* … */))
```

<!-- 
An example of writing a slice using the **friend application** (Cozy Brew / CLI Manager) — SPI is required:
 -->

**friend アプリケーション** (Cozy Brew / CLI Manager) でスライスを書き込む例 — SPI が必要です:

```swift
import S2JMaintenanceStore
@_spi(S2JFriend) import S2JMaintenanceStore

let merger = MaintenanceSnapshotMerger()

// Cozy Brew: Update one of the axes of the “brew” slice
try merger.mergeBrewAxis(.outdated, callerBundleID: "com.s2j.CozyBrew") { brew, _ in
    // Update brew
}

// CLI Manager: npm Slice
try merger.mergeComposerOrNpmSlice(slice: .npm, callerBundleID: "com.s2j.CLIManager") { slice, _ in
    // Update the slice
}
```

<!-- 
In tests and CI, you can override the store root using `S2J_MAINTENANCE_STORE_ROOT` ([maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) §2.4).
 -->

テストや CI では `S2J_MAINTENANCE_STORE_ROOT` でストアのルートを差し替えできます ([maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) §2.4)。

## API Reference

<!-- 
The full text of the contract fields is set forth in [maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md), which serves as the official version. Only the key Swift surface is summarized here.
 -->

契約フィールドの全文は [maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) を正本とします。主要な Swift 表面のみ要約します。

### MaintenanceStorePaths

```swift
public enum MaintenanceStorePaths {
    public static let appGroupIdentifier = "group.com.s2j.maintenance"
    public static func storeRoot(fileManager: FileManager = .default) -> URL
    public static func maintenanceSnapshotURL(fileManager: FileManager = .default) -> URL
    public static func userStateURL(fileManager: FileManager = .default) -> URL
    public static func activeBackend(fileManager: FileManager = .default) -> MaintenanceStoreBackend
}
```

### MaintenanceSnapshotReader

```swift
public enum MaintenanceSnapshotReader {
    public static func load(fileManager: FileManager = .default) throws -> MaintenanceSnapshot?
}
```

### MaintenanceUserStateStore

```swift
public final class MaintenanceUserStateStore {
    public init(fileManager: FileManager = .default, stateURL: URL? = nil)
    public func load() throws -> MaintenanceUserState?
    public func save(_ state: MaintenanceUserState) throws
}
```

### MaintenanceSnapshotMerger (`@_spi(S2JFriend)`)

```swift
public enum MaintenanceStoreError: Error {
    case unauthorizedSliceWriter(slice: BrewMaintenanceSliceKey, bundleID: String)
    case decodeFailed
}

@_spi(S2JFriend) public final class MaintenanceSnapshotMerger {
    public init(fileManager: FileManager = .default, snapshotURL: URL? = nil)
    public func mergeBrewAxis(
        _ axis: BrewMaintenanceAxis,
        callerBundleID: String,
        transform: (inout BrewMaintenanceSlice, BrewMaintenanceSlice?) -> Void
    ) throws
    public func mergeComposerOrNpmSlice(
        slice: BrewMaintenanceSliceKey,
        callerBundleID: String,
        transform: (inout BrewMaintenanceSlice, BrewMaintenanceSlice?) -> Void
    ) throws
}
```

### Models (Excerpt)

```swift
public struct MaintenanceSnapshot: Codable, Sendable, Equatable { /* schemaVersion, slices */ }
public struct BrewMaintenanceSlice: Codable, Sendable, Equatable { /* Common Format for brew / npm / composer */ }
public enum BrewMaintenanceSliceKey: String { case brew, npm, composer }
public enum BrewMaintenanceAxis: String { /* outdated, doctor, … */ }
```

## Contributing

<!-- 
We welcome your contributions. Please follow these steps:
 -->

貢献をお待ちしています。以下の手順に従ってください。

<!-- 
1. Fork the repository.
2. Create a feature branch (`git checkout -b feature/amazing-feature`).
3. Commit your changes (`git commit -m ‘Add some amazing feature’`).
4. Push to the feature branch (`git push origin feature/amazing-feature`).
5. Open a Pull Request.
 -->

1. リポジトリをフォークしてください。
2. 機能ブランチを作成してください (`git checkout -b feature/amazing-feature`)。
3. 変更をコミットしてください (`git commit -m 'Add some amazing feature'`)。
4. 機能ブランチにプッシュしてください (`git push origin feature/amazing-feature`)。
5. Pull Request を開いてください。

<!-- 
*If you change the JSON contract or merge rules, please update [maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) first and add the changes to [CHANGELOG.md](CHANGELOG.md).*
 -->

*JSON 契約や merge 規則を変える場合は、先に [maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) を更新し、[CHANGELOG.md](CHANGELOG.md) に追記してください。*

### Development Guidelines

<!-- 
* Please follow the existing coding style (`npm run lint:swift` / `npm run format:swift`).
* For specification changes, use [docs/maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) as the authoritative version and synchronize `docs/` with [docs/status.md](docs/status.md).
* You can check Markdown formatting with `npm run lint:docs` and heading tags with `npm run docs:heading-tags`.
* Do not include `.xcodeproj` files in the repository. Generate them from `project.yml` using `npm run xcode:generate` (as in the [S2J Source List](https://github.com/stein2nd/s2j-source-list)).
* The official version of the CI and npm scripts is [docs/SPEC_CICD.md](docs/SPEC_CICD.md). [S2J About Window](https://github.com/stein2nd/s2j-about-window) / [S2J Source List](https://github.com/stein2nd/s2j-source-list). Since this repository does not contain any external `.package` files, `swift:ncu` returns an exit code of **0** (no `Package.resolved` required).
 -->

* 既存のコードスタイルに従ってください (`npm run lint:swift` / `npm run format:swift`)。
* 仕様変更は [docs/maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) を正本として `docs/` と [docs/status.md](docs/status.md) を同期してください。
* Markdown は `npm run lint:docs`、見出しタグは `npm run docs:heading-tags` で確認できます。
* `.xcodeproj` はリポジトリに含めません。`npm run xcode:generate` で `project.yml` から生成します ([S2J Source List](https://github.com/stein2nd/s2j-source-list) と同様)。
* CI、npm スクリプトの正本は [docs/SPEC_CICD.md](docs/SPEC_CICD.md) です。[S2J About Window](https://github.com/stein2nd/s2j-about-window) / [S2J Source List](https://github.com/stein2nd/s2j-source-list) / [S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) と同型の開発コマンド (`build:release*`、`swift:ncu*`、`version:sync`、`release:*` 等) を共有しています。本リポは外部 `.package` がないため `swift:ncu` は終了コード **0** (`Package.resolved` 不要)。タグ付け手順は SPEC_CICD **§6**。

### Running Tests Locally

<!-- 
The process, which is similar to the [GitHub Actions “Swift Test”](.github/workflows/swift-test.yml), is as follows ([SPEC_CICD.md](docs/SPEC_CICD.md)).
 -->

[GitHub Actions「Swift Test」](.github/workflows/swift-test.yml) に近い流れは次のとおりです ([SPEC_CICD.md](docs/SPEC_CICD.md))。

```zsh
npm ci
swift test
npm run test:local          # swift test --enable-code-coverage
```

<!-- 
Quality Check (Guidelines Before Committing):
 -->

品質チェック (コミット前の目安):

```zsh
npm run lint:docs
npm run lint:swift          # xcodegen / SwiftLint / SwiftFormat / Periphery
npm run lint:build          # Verify the build using Xcode's default DerivedData
npm run build:release       # Release Framework → build/DerivedData
npm run build:release:clean
npm run swift:ncu           # exit 0 in this repo (no external .package); see SPEC_CICD §4
npm run swift:install
npm run swift:pin-diff      # Package.resolved pin diff (friend apps; optional here)
npm run version:sync        # package.json version → project.yml
npm run release:before-tag-push   # タグ前ゲート (CHANGELOG 追記後)
```

<!-- 
Output of `scripts/build-release.sh`: `build/DerivedData/Build/Products/Release/S2JMaintenanceStore.framework`.
If the `.build` directory is locked, consider running `SWIFT_DEPS_SKIP_RESET=1 npm run swift:install`.
 -->

`scripts/build-release.sh` の成果物: `build/DerivedData/Build/Products/Release/S2JMaintenanceStore.framework`。
`.build` ロック時は `SWIFT_DEPS_SKIP_RESET=1 npm run swift:install` を検討してください。S2J 共通の SPM 手順 (`v` 付き Git tag、`main` 追従時の `latest tag` 表示) は [Cozy Brew `dependency_updates.md` § SPM](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) が正本です。

## Contributors & Developers

<!-- 
**“S2J Maintenance Store”** is open-source software. The following individuals have contributed to this plugin:
 -->

**"S2J Maintenance Store"** はオープンソース・ソフトウェアです。以下の皆様がこのツールに貢献しています。

<!-- 
* **Developer**: Koutarou ISHIKAWA
 -->

* **開発者**: Koutarou ISHIKAWA

## Acknowledgments

<!-- 
* Extracted from the maintenance-shared SPM target for [S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew)
* Built with Swift Package Manager
* The development workflow follows the [S2J About Window](https://github.com/stein2nd/s2j-about-window) / [S2J Source List](https://github.com/stein2nd/s2j-source-list) and the associated CI and toolchain
 -->

* [S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) のメンテナンス共有 SPM ターゲットから切り出し
* Swift Package Manager で構築
* 開発フローは [S2J About Window](https://github.com/stein2nd/s2j-about-window) / [S2J Source List](https://github.com/stein2nd/s2j-source-list) と横展開した CI、ツールチェーンに沿っています