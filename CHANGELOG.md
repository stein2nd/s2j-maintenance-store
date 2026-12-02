# S2J Maintenance Store - CHANGELOG

形式は [Keep a Changelog](https://keepachangelog.com/) に準拠します。

## unreleased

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
