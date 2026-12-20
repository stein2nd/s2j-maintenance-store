# S2J Maintenance Store — CI/CD 仕様

## はじめに `{@spec_cicd:s-h001}`

* 本ドキュメントでは、Swift Package「S2J Maintenance Store」の CI/CD とローカル開発ツールを定義します。
* 共通設計の参照: [Swift/SwiftUI 向け CI/CD workflow](https://github.com/stein2nd/xcode-common-specs/blob/main/docs/COMMON_SPEC_CICD.md)
* 兄弟ライブラリ [S2J About Window](https://github.com/stein2nd/s2j-about-window) / [S2J Source List](https://github.com/stein2nd/s2j-source-list) と同型ですが、本リポは **macOS のみ**、**UI スナップショット・ワークフローなし**、**`swift-quality` に `version-check` なし** (アプリケーションではないため) です。

## 1. ワークフロー構成 `{@spec_cicd:s1}`

| ファイル | ジョブ | 役割 |
| --- | --- | --- |
| `docs-lint.yml` | `lint-docs` | `npm run lint:docs` |
| `swift-quality.yml` | `lint-swift` | `npm run lint:swift` |
| `swift-test.yml` | `test-macos` のみ | `swift test`、カバレッジ、Release ビルド・アーティファクト |

* **Swift Quality**: `macos-latest`、`xcodegen` / SwiftLint / SwiftFormat / Periphery を CI インストール後 `lint:swift`
* **Swift Test**: `macos-26`、Xcode v26.5系を優先選択。`test-ios` / `record-ui-snapshots` は **置かない**

## 2. ローカル npm スクリプト `{@spec_cicd:s2}`

| スクリプト | 内容 |
| --- | --- |
| `npm run lint:swift` | `xcodegen` → SwiftLint → SwiftFormat → Periphery |
| `npm run lint:build` | Xcode デフォルト DerivedData で `S2JMaintenanceStore` を Debug 相当ビルド |
| `npm run build:release` / `build:release:clean` | §3 |
| `npm run version:sync` / `version:check` | [`sync-package-version.mjs`](../scripts/sync-package-version.mjs) — `package.json` `version` ↔ `project.yml` |
| `npm run release:*` | **§6** - [`release-milestones.sh`](../scripts/release-milestones.sh) |
| `npm run release:refresh-xcodeproj` / `release:check-commit-paths` | **§6** — ビルド後の `xcodegen` 正規化とタグ前の `project.yml` / `package.json` / CHANGELOG 差分確認 |
| `npm run swift:ncu` / `swift:ncu:update` / `swift:install` | §4 |
| `npm run swift:update` / `swift:resolve` / `swift:show-deps` | `swift package` の薄いラッパー (本リポは外部 `.package` なし) |
| `npm run swift:pin-diff` | [`spm-pin-diff.sh`](../scripts/spm-pin-diff.sh) — friend 側の `Package.resolved` 差分補助 |
| `npm run test:local` | `swift test --enable-code-coverage` |

`.swift-version` は `Package.swift` の `swift-tools-version: 6.3` とそろえます。`npm run lint:periphery` は [**`scripts/lint-periphery.sh`**](../scripts/lint-periphery.sh) 経由で Xcode toolchain と IndexStore を固定し、swiftly の PATH 優先に左右されません (Store が Periphery 正本。CI `swift-quality.yml` と同型)。コンパイラの正本は **Xcode** (`xcode-select` / `xcrun`)。SPM は [`scripts/swift-deps.sh`](../scripts/swift-deps.sh) の `env -u TOOLCHAINS xcrun swift`。ローカルシェルは [S2J Cozy Brew `dependency_updates.md`](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) Periphery 節と同様に `.zprofile` → `.zshrc` でそろえ、Xcode toolchain を PATH 先頭に。**リポ内の `swiftly use` は `.swift-version` を書き換える** ので、グローバルデフォルトは `cd ~` で変更してください。

`.xcodeproj` は Git 管理外です。`project.yml` から `npm run xcode:generate` で生成します。

## 3. ローカル Release ビルド (XcodeGen Framework) `{@spec_cicd:s3}`

配布の正本は SPM (`swift build -c release`) です。Xcode Framework 成果物を **リポジトリ直下の DerivedData** に固定したい場合 (兄弟リポの `build:release` と同型) の経路です。

| 項目 | 内容 |
| --- | --- |
| スクリプト | `scripts/build-release.sh` |
| スキーム | `S2JMaintenanceStore` |
| 構成 | `Release` |
| DerivedData | デフォルト `build/DerivedData` (`DERIVED_DATA` で上書き可) |
| 成果物 | `build/DerivedData/Build/Products/Release/S2JMaintenanceStore.framework` |
| 署名 | `CODE_SIGNING_ALLOWED=NO` |

ビルド完了後、`scripts/build-release.sh` は存在すれば [`refresh-committed-xcodeproj.sh`](../scripts/refresh-committed-xcodeproj.sh) を呼び、`xcodebuild` が触ったプロジェクト表現を **`project.yml` 正本の `xcodegen generate` に戻します** (`.xcodeproj` は Git 追跡外だがローカル作業ツリーの正規化用)。

## 4. SPM 依存 (`scripts/swift-deps.sh`) `{@spec_cicd:s4}`

[S2J Cozy Brew dependency_updates § SPM](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) と同一スクリプト実装です。

| npm | 役割 |
| --- | --- |
| `swift:ncu` | 更新候補があれば終了コード1 |
| `swift:ncu:update` | `from:` バンプ (該当時) + クリーン resolve |
| `swift:install` | ロックの入れ直し、`Package.resolved` → Xcode workspace 同期 |

**実装メモ** ([`swift-deps.sh`](../scripts/swift-deps.sh)、正本の詳細は [Cozy Brew dependency_updates § SPM](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md)):

* `swift package` は `env -u TOOLCHAINS xcrun swift` (`swift_pkg`)。`.build` 使用中は `reset` をスキップし、`SWIFT_DEPS_SKIP_RESET` / `SWIFT_DEPS_VERBOSE` あり。
* **`check`:** `branch: main` は pin revision と `main` 先頭を比較。**`latest tag:`** 行は SemVer Git タグの参考表示 (`v2.0.31` / `2.0.31` の **`v?` 付きパターン**両対応。S2J リポは tag を **`v` 付き**で統一)。`✓` / `↑` どちらでも tag 行を出す。表示例: [Cozy Brew dependency_updates §swift:ncu 表示例](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md#swiftncu-の表示例-branch-main)
* **`update`:** `from:` 依存のみ manifest を更新。最新 tag は **先頭 `X.Y.Z` で semver 比較**し、`Package.swift` には **`v` を除いた** `from: "X.Y.Z"` を書く (`branch:` は manifest 変更なしのまま install)。
* **Xcode 同期:** ルート `Package.resolved` を `project.yml` の `name` から求めた `*.xcodeproj/.../swiftpm/Package.resolved` にコピー (未生成時はスキップ)。

**本リポの `Package.swift`:** 外部 `.package` **なし**。SPM は **`Package.resolved` を生成しない** ため、`swift:ncu` (`check`) は「依存なし」で終了コード **0**、`swift:install` は完了メッセージのみ (失敗扱いにしない)。

**他 S2J リポ共通:** `.package` 依存があるのにロック未生成のときだけ、従来どおり `install` を促して終了コード **1** (上記 dependency_updates の `check` / `install` 節)。

## 5. `project.yml` (XcodeGen) `{@spec_cicd:s5}`

| 設定 | 目的 |
| --- | --- |
| `attributes.LastUpgradeCheck: 2630` | `xcodeVersion: "26.3"` と整合 |
| `options.defaultConfig: Release` | **Project > Info > Configurations** の command-line builds デフォルト。`xcodegen` 再生成後に Release が Debug に戻るのを抑止 (XcodeGen v2.49以降) |
| トップレベル `configs:` (`Debug` / `Release`) | 上記とセットで `defaultConfigurationName = Release` を生成 |

`lint:swift` は先頭と Periphery 前に **`xcodegen generate`** を実行します。Xcode で Configurations を手修正したあと Issue Navigator に推奨設定が残る場合は、**Xcode 上で直さず** `project.yml` を正本として `npm run xcode:generate` してください ([S2J Cozy Brew dependency_updates](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) の Register App Groups / Configurations 節も参照)。

## 6. リリース・バージョン同期 (ライブラリ) `{@spec_cicd:s6}`

[S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) / [S2J Source List](https://github.com/stein2nd/s2j-source-list) 横展開。**本リポは SPM ライブラリ** のため `ack.config.json` はなく、`release-milestones.sh` の Ack / `upload-github-release` はスキップ。配布成果物は §3の Release **Framework** (`build/DerivedData`)。

| npm | 実体 | 用途 |
| --- | --- | --- |
| `version:check` / `version:sync` / `version:bump-build` | [`sync-package-version.mjs`](../scripts/sync-package-version.mjs) | `package.json` `version` → `project.yml` の `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` (`version:sync` 後に `xcodegen`)。**`package-lock.json` ルートのバージョン** も [`sync-package-lock-version.mjs`](../scripts/sync-package-lock-version.mjs) で追随 (Syft / Ack) |
| `release:after-spm-update` | [`release-milestones.sh`](../scripts/release-milestones.sh) | `swift:ncu` → `xcode:generate` → `lint:build` → `refresh-committed-xcodeproj` |
| `release:before-release-build` | 同上 | `version:check` → `swift:ncu` (Release ビルド前) |
| `release:build-distribution` / `release:after-release-build` | 同上 | `build:release` 後、コミット候補表示 (`check-release-working-tree --suggest`) |
| `release:before-tag-push` | 同上 | `version:check` → `swift:ncu` → `lint:docs` → 追跡パスがクリーン (`--require-clean`) |
| `release:refresh-xcodeproj` | [`refresh-committed-xcodeproj.sh`](../scripts/refresh-committed-xcodeproj.sh) | `project.yml` から XcodeGen 再生成 |
| `release:check-commit-paths` | [`check-release-working-tree.sh`](../scripts/check-release-working-tree.sh) | タグ前の差分確認 (`--suggest` / `--require-clean`) |

**タグ前にコミットする追跡パス** ([`release-commit-lib.sh`](../scripts/release-commit-lib.sh)): 典型的に `project.yml`、`package.json`、`CHANGELOG.md` (本リポは `Package.resolved` なし。README の SPM `from:` 例を必要に応じて更新)。`.xcodeproj` は Git 管理外。

**推奨流れ (Store タグ):** CHANGELOG 追記 → `version:sync` → friend で `swift package update s2j-maintenance-store` → `release:before-tag-push` → commit → `git tag v*` → push → `gh release create` ([Cozy Brew `dependency_updates.md`](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) の手順を簡略化した版)。

## 7. 消費側 SPM pin `{@spec_cicd:s7}`

Friend アプリケーション ([S2J CozyBrew](https://github.com/stein2nd/s2j-cozy-brew)、[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager)) は `Package.swift` / `project.yml` で **`branch: main`** を宣言し、確定 revision は **`Package.resolved` をコミット** してそろえます。取り込み手順・`swift:ncu` の見方 (`latest tag` は **`v0.0.x` 形式**の参考表示、更新判定は `main` revision) は各 friend アプリケーションの [dependency_updates.md](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) を正本とします。

Store のタグ付きリリース (例: **`v0.0.6`**) は CHANGELOG と GitHub Releases を参照し、friend では `swift package update s2j-maintenance-store` 後に `Package.resolved` をコミットしてビルド・スモークします。Merger / Periphery の正本テストは本リポの `lint:swift` / `Tests/` です。

## 8. 補助スクリプト `{@spec_cicd:s8}`

| スクリプト | 役割 |
| --- | --- |
| `scripts/export-coverage-xml.sh` | CI / Codecov 向け lcov 出力 |
| `scripts/build-release.sh` | **§3** — `build:release` / `build:release:clean` |
| `scripts/swift-deps.sh` | **§4** — `swift:ncu*` / `swift:install` |
| `scripts/lint-periphery.sh` | **§2** — Periphery (Xcode toolchain 固定) |
| `scripts/sync-package-version.mjs` | **§6** — `version:*` |
| `scripts/release-milestones.sh` | **§6** — `release:*` |
| `scripts/refresh-committed-xcodeproj.sh` | **§3** / **§6** — `xcodegen` 正規化 |
| `scripts/check-release-working-tree.sh` | **§6** — `release:check-commit-paths` |
| `scripts/spm-pin-diff.sh` | **§4** — `swift:pin-diff` |
| `scripts/release-commit-lib.sh` | 上記 release 系の共通関数 (`source` 専用。正本は Cozy Brew と横並び) |

## 9. 関連 `{@spec_cicd:s9}`

* 契約: [maintenance-sharing-spec.md](./maintenance-sharing-spec.md)
* 索引: [specs.md](./specs.md)