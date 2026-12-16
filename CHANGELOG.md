# S2J Maintenance Store - CHANGELOG

形式は [Keep a Changelog](https://keepachangelog.com/) に準拠します。

## unreleased

## v0.0.2: 2026-12-16

### Added

* `scripts/build-release.sh` — `S2JMaintenanceStore` の **Release** を `build/DerivedData` にビルド
* `package.json` — `build:release` / `build:release:clean`

### Changed

* `README.md` — 開発手順に `lint:build` / `build:release*` と Release ビルド成果物パス、兄弟リポへの言及を追記
* `package.json` — devDependency `@s2j/docs-linter` を ^1.0.40に更新
* `.gitignore` — ローカル用 `.cursor/*` を除外しつつ `.cursor/rules/` は共有できるよう例外を追加
* `project.yml` — `attributes.LastUpgradeCheck`、`defaultConfig: Release`、トップレベル `configs` を追加 (XcodeGen 再生成後も `Project > Info > Configurations` の Release デフォルトを維持)

### Fixed

* `lint:swift` (`xcodegen generate`) 実行後に Xcode の Configurations で Release の **Use** が Debug に戻り、手動復旧時に Issue Navigator に警告が出ることがあった問題を、`project.yml` の構成デフォルトで抑止

## v0.0.1: 2026-12-02

### Added

* GitHub Actions: Swift テスト (カバレッジ、release build) / ドキュメント lint。
* `README.md` に消費側、開発手順、SPM 依存、移行メモを記載。
* CI 用 `scripts/export-coverage-xml.sh`。
* `S2JMaintenanceStore` モジュールを `s2j-cozy-brew` から切り出し。
* `Package.swift` / `project.yml` / `package.json` (Swift 品質ゲート)。
* `MaintenanceSnapshotMergerTests` / `MaintenanceStorePathsBackendTests` を本リポに移管。
* [docs/maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md) を CozyBrew からコピー (正本の段階的移行)。

### Fixed

* `Package.swift` を `lint:swift` (SwiftLint / SwiftFormat) に適合 (末尾改行・トレーリングカンマ)。

### Changed

* `.gitignore` を拡張 (Dropbox 競合コピー、`build/`、`node_modules`、ローカル workspace など)。
