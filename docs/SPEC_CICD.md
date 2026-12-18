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
| `npm run swift:ncu` / `swift:ncu:update` / `swift:install` | §4 |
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

## 4. SPM 依存 (`scripts/swift-deps.sh`) `{@spec_cicd:s4}`

[S2J Cozy Brew dependency_updates § SPM](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) と同一スクリプト実装です。

| npm | 役割 |
| --- | --- |
| `swift:ncu` | 更新候補があれば終了コード1 |
| `swift:ncu:update` | `from:` バンプ (該当時) + クリーン resolve |
| `swift:install` | ロックの入れ直し、`Package.resolved` → Xcode workspace 同期 |

**本リポの `Package.swift`:** 外部 `.package` **なし**。SPM は **`Package.resolved` を生成しない** ため、`swift:ncu` (`check`) は「依存なし」で終了コード **0**、`swift:install` は完了メッセージのみ (失敗扱いにしない)。

**他 S2J リポ共通:** `.package` 依存があるのにロック未生成のときだけ、従来どおり `install` を促して終了コード **1** ([Cozy Brew dependency_updates § SPM](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) の `check` / `install` 節)。

## 5. `project.yml` (XcodeGen) `{@spec_cicd:s5}`

| 設定 | 目的 |
| --- | --- |
| `attributes.LastUpgradeCheck: 2630` | `xcodeVersion: "26.3"` と整合 |
| `options.defaultConfig: Release` | **Project > Info > Configurations** の command-line builds デフォルト。`xcodegen` 再生成後に Release が Debug に戻るのを抑止 (XcodeGen v2.49以降) |
| トップレベル `configs:` (`Debug` / `Release`) | 上記とセットで `defaultConfigurationName = Release` を生成 |

`lint:swift` は先頭と Periphery 前に **`xcodegen generate`** を実行します。Xcode で Configurations を手修正したあと Issue Navigator に推奨設定が残る場合は、**Xcode 上で直さず** `project.yml` を正本として `npm run xcode:generate` してください ([S2J Cozy Brew dependency_updates](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) の Register App Groups / Configurations 節も参照)。

## 6. 消費側 SPM pin `{@spec_cicd:s6}`

Friend アプリケーション ([S2J CozyBrew](https://github.com/stein2nd/s2j-cozy-brew)、[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager)) は `Package.swift` / `project.yml` で **`branch: main`** を宣言し、確定 revision は **`Package.resolved` をコミット** してそろえます。

Store のタグ付きリリース (例: **`v0.0.4`**) は CHANGELOG と GitHub Releases を参照し、取り込み後は両アプリケーションでビルド・スモークします。Merger / Periphery の正本テストは本リポの `lint:swift` / `Tests/` です。

## 7. 関連 `{@spec_cicd:s7}`

* 契約: [maintenance-sharing-spec.md](./maintenance-sharing-spec.md)
* 索引: [specs.md](./specs.md)