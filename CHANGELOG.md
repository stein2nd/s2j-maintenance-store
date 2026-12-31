# S2J Maintenance Store - CHANGELOG

形式は [Keep a Changelog](https://keepachangelog.com/) に準拠します。

## unreleased

## v0.0.9: 2026-12-31

### Changed

* `package.json` / `package-lock.json`: devDependency `@s2j/docs-linter` **^1.0.40** → **^1.0.44** (`lint:docs` / textlint チェーン更新。公開 Swift API は変更なし)

## v0.0.8: 2026-12-20

### Added

* [`scripts/sync-package-lock-version.mjs`](scripts/sync-package-lock-version.mjs): `package-lock.json` ルートのバージョンを `package.json` の `version` に追随 (Syft / Ack 向け)

### Changed

* [`scripts/sync-package-version.mjs`](scripts/sync-package-version.mjs): `version:sync` / `version:check` から上記 lock 同期を呼び出し
* [`docs/SPEC_CICD.md`](docs/SPEC_CICD.md): **§6** `version:*` の説明に `package-lock.json` を追記

### Fixed

* `v0.0.7` タグ後も `package-lock.json` のルートバージョンが **0.0.6** のまま残りうる問題 (次回 `version:sync` で **0.0.8** にそろえる)

## v0.0.7: 2026-12-20

### Added

* [`scripts/build-index-for-periphery.sh`](scripts/build-index-for-periphery.sh): Periphery 用 Index Store を `xcodebuild` で生成 (Cozy Brew 横展開)
* `package.json`: `lint:build-index-for-periphery`、`lint:swift` 内で Periphery 前に実行

### Changed

* [LICENSE](LICENSE): GPL テンプレートの著作権プレースホルダを、著者名に置換

## v0.0.6: 2026-12-18

### Fixed

* [`scripts/swift-deps.sh`](scripts/swift-deps.sh): S2J の **`v` 付き Git tag** (`v?X.Y.Z`) を最新 SemVer として扱い、`swift:ncu:update` の `from:` には **`v` なし** `X.Y.Z` を書き込む

### Changed

* [`scripts/swift-deps.sh`](scripts/swift-deps.sh): `check` で tag を **3段 SemVer** ソート。`branch: main` でも **`latest tag`** 参考行を表示 (兄弟リポと同一実装)
* ドキュメント: [`docs/SPEC_CICD.md`](docs/SPEC_CICD.md) §4、§7、[`docs/status.md`](docs/status.md)、[`docs/specs.md`](docs/specs.md)、[`README.md`](README.md) (`swift:pin-diff` 等)、[`docs_mod/README.md`](docs_mod/README.md) — SPM / friend pin (詳細正本は [Cozy Brew dependency_updates § SPM](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md))

## v0.0.5: 2026-12-18

### Added

* リリース・バージョン同期 (Cozy Brew / Source List 横展開): [`release-milestones.sh`](scripts/release-milestones.sh)、[`release-commit-lib.sh`](scripts/release-commit-lib.sh)、[`check-release-working-tree.sh`](scripts/check-release-working-tree.sh)、[`refresh-committed-xcodeproj.sh`](scripts/refresh-committed-xcodeproj.sh)、[`spm-pin-diff.sh`](scripts/spm-pin-diff.sh)、[`sync-package-version.mjs`](scripts/sync-package-version.mjs) (`ack` / GitHub `.app` upload なし)
* `package.json`: `version:check` / `version:sync` / `version:bump-build`、`release:after-spm-update` 他 `release:*`、`swift:pin-diff`、`swift:update` / `swift:resolve` / `swift:show-deps`

### Changed

* [`build-release.sh`](scripts/build-release.sh): Release 成功後に `refresh-committed-xcodeproj.sh` で `xcodegen` 正規化
* 仕様: [`docs/SPEC_CICD.md`](docs/SPEC_CICD.md) **§6** リリース、**§7** 消費側 pin、**§8** スクリプト一覧、[`docs/status.md`](docs/status.md) チェックリスト、`maintenance-sharing-spec` §10、[`docs_mod/README.md`](docs_mod/README.md)
* [`README.md`](README.md): Contributing に `version:sync` / `release:before-tag-push`、タグ手順は SPEC §6

## v0.0.4: 2026-12-18

### Fixed

* `lint:periphery`: swiftly の PATH 優先で `.swift-version` と衝突し失敗しうる問題を、Xcode toolchain / IndexStore 固定の [`scripts/lint-periphery.sh`](scripts/lint-periphery.sh) に寄せて解消 (CI `swift-quality.yml` と同趣旨)

### Added

* `scripts/lint-periphery.sh`: `env -u TOOLCHAINS` + `DEVELOPER_DIR` / `DYLD_LIBRARY_PATH` で Periphery を実行

### Changed

* `package.json`: `lint:periphery` を `xcodegen && periphery` 直たたきから上記スクリプト経由に変更 (`lint:swift` 内の `xcodegen` は従来どおり)
* `docs/SPEC_CICD.md`: Periphery 正本、Xcode / swiftly / ローカル PATH の運用注記 (Cozy Brew `dependency_updates.md` Periphery 節に準拠)
* `README.md`: SPM 例コメントを英語に統一 (インストール節)

## v0.0.3: 2026-12-17

### Fixed

* `.swift-version` を `6.0` → `6.3` に更新 (`Package.swift` / `.swiftformat` と一致。`swiftly` + Periphery で `lint:periphery` が落ちる問題。`docs/SPEC_CICD.md` に swiftly 注記)
* `scripts/swift-deps.sh`: 外部 `.package` なしのとき `swift:ncu` が `Package.resolved` 不足で終了コード **1** になる問題を解消

### Added

* `docs/status.md`: 実装状況の入口 ([S2J About Window](https://github.com/stein2nd/s2j-about-window) / [S2J Source List](https://github.com/stein2nd/s2j-source-list) 同型)
* `.github/workflows/swift-quality.yml`: ジョブ `lint-swift` (`version-check` なし。[S2J About Window](https://github.com/stein2nd/s2j-about-window) 横展開)
* `scripts/swift-deps.sh` と `npm run swift:ncu` / `swift:ncu:update` / `swift:install` (他 S2J リポと同一実装。外部 `.package` なしでも `install` 可)

### Changed

* `docs/SPEC_CICD.md` / `README.md`: `swift-deps.sh` の「外部 `.package` なし」時の `swift:ncu` / `install` 挙動を明記
* `scripts/swift-deps.sh`: 他 S2J リポと同一実装に更新
* `README.md`: [S2J About Window](https://github.com/stein2nd/s2j-about-window) / [S2J Source List](https://github.com/stein2nd/s2j-source-list) 同型の見出し構成 (Description / Installation / API Reference / Contributing 等)、`SPEC_CICD` 誘導、`swift:ncu*` 注記
* `docs/maintenance-sharing-spec.md`: リポ正本化 (§1.1 / §4)、brew-vulns リンク、CI 参照
* `docs/SPEC_CICD.md` / `docs/specs.md` / `docs_mod/README.md`: 新規 (CI、XcodeGen、消費側 pin)
* 兄弟リポ `dependency_updates.md`: Store タグ / `SPEC_CICD` へのリンク (CozyBrew / CLI Manager)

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

* `.gitignore` をエクステンション (Dropbox 競合コピー、`build/`、`node_modules`、ローカル workspace など)。
