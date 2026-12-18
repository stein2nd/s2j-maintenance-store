# S2J Maintenance Store — 実装状況

| 項目 | 内容 |
| --- | --- |
| 最終更新 | 2026-12-18 (リリースマイルストーン反映) |
| リリース (`package.json` / タグ) | **0.0.5** (`v0.0.5`) |
| 最小 OS | macOS **15.0** (`Package.swift`) |
| モジュール | `S2JMaintenanceStore` |

---

## 概要 `{@status:s-h001}`

本ドキュメントは **現時点の実装スナップショット** を一ヵ所で確認するための索引です。JSON 契約の正文やリリース履歴の全文は持ちません。

## 目的 `{@status:s-h002}`

* カテゴリー別の完了率と **フォーカスすべき未了** を短時間で把握する。
* [maintenance-sharing-spec.md](./maintenance-sharing-spec.md) を開く前の入口にする。

## 非目標 `{@status:s-h003}`

* メンテナンス共有の契約、merge 規則の正文 (→ [maintenance-sharing-spec.md](./maintenance-sharing-spec.md))。
* リリース履歴の全文 (→ [CHANGELOG.md](../CHANGELOG.md))。
* CI 手順の全文 (→ [SPEC_CICD.md](./SPEC_CICD.md))。
* Friend アプリ側の UI / `brew` 実行 (→ [S2J CozyBrew](https://github.com/stein2nd/s2j-cozy-brew)、[S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager))。

## 正本との関係 `{@status:s-h004}`

| トピック | 正本 |
| --- | --- |
| App Group JSON、Merger、SPI、スライス | [maintenance-sharing-spec.md](./maintenance-sharing-spec.md) |
| 索引 | [specs.md](./specs.md) |
| CI / npm / XcodeGen | [SPEC_CICD.md](./SPEC_CICD.md) |
| P0– P5と本リポの位置付け | [docs_mod/README.md](../docs_mod/README.md) |
| 消費側 pin / Store タグ手順 | [SPEC_CICD.md §6–§7](./SPEC_CICD.md)、[Cozy Brew dependency_updates](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) |

**運用:** マイルストーン完了のたびに **最終更新** と下表を見直し、契約変更は `maintenance-sharing-spec.md` を先に更新する。

**完了条件列:** 100% 到達用チェックリスト。`[x]` = 満たし済み、`[ ]` = 未。実装％は当該§の `[x]` 数 ÷ 全項目数 ([§ゲート外](#status-gates) を除く)。

## 機能一覧 `{@status:s-h005}`

| 機能名 | 実装済み/未実装 | 実装％ | 完了条件 (100%) |
| --- | --- | --- | --- |
| 仕様 (`docs/`) | 確定 | 100 | [§仕様・ドキュメント](#status-spec-docs) (7/7) |
| コア Store (Must) | 実装済み | 100 | [§コア](#status-core) (7/7) |
| ユニットテスト | 実装済み | 100 | [§テスト](#status-tests) (3/3) |
| CI / 開発ツール | 実装済み | 100 | [§CI・品質](#status-s-ci) (12/12) |
| Friend 消費 (運用) | 実装済み | 100 | [§消費側](#status-consumers) (2/2) |

**Must 範囲 (上表の先頭3行):** **100%** — SPM ライブラリとして friend アプリに組込み可能な水準。

**全体:** チェックリスト **31項目中31項目** = **100%** (下記)。

## 100% 完了条件チェックリスト `{@status:s100}`

[s2j-about-window `docs/status.md`](https://github.com/stein2nd/s2j-about-window/blob/main/docs/status.md) / [s2j-source-list `docs/status.md`](https://github.com/stein2nd/s2j-source-list/blob/main/docs/status.md) 同型。検証は `npm run test:local` / `npm run lint:swift` / CI を正本とする ([SPEC_CICD.md](./SPEC_CICD.md))。

### 仕様・ドキュメント `{@status:s-h007}`

* [x] [specs.md](./specs.md) 索引
* [x] [status.md](./status.md) による実装状況の入口
* [x] [maintenance-sharing-spec.md](./maintenance-sharing-spec.md) が本リポ実装と同期 (§1.1 / §4リポ正本化)
* [x] [SPEC_CICD.md](./SPEC_CICD.md) (3ワークフロー、`project.yml`、`swift-deps.sh`)
* [x] [docs_mod/README.md](../docs_mod/README.md) (P4本リポ完了の注記)
* [x] GitHub Actions `Lint Docs` (`docs-lint.yml`)、`Swift Quality` (`swift-quality.yml` / `lint-swift`)
* [x] 見出しタグと `npm run docs:heading-tags`

### コア Store (Must) `{@status:s-store-must}`

正本: [maintenance-sharing-spec.md](./maintenance-sharing-spec.md) §2–§5

* [x] `MaintenanceSnapshot` / `BrewMaintenanceSlice` 等のモデル (`MaintenanceSnapshotModels.swift`)
* [x] `MaintenanceSnapshotMerger` と `@_spi(S2JFriend)` 表面 (`MaintenanceSnapshotMerger.swift`)
* [x] App Group パス解決 (`MaintenanceStorePaths.swift`)
* [x] fingerprint 算出 (`MaintenanceFingerprints.swift`)
* [x] `MaintenanceUserState` / `MaintenanceUserStateStore.swift`
* [x] `Package.swift` — macOS **15.0**、外部 `.package` なし
* [x] `project.yml` / XcodeGen (`defaultConfig: Release`、スキーム `S2JMaintenanceStore`)

### ユニットテスト `{@status:s-h009}`

* [x] `MaintenanceSnapshotMergerTests`
* [x] `MaintenanceStorePathsBackendTests`
* [x] `npm run test:local` (`swift test --enable-code-coverage`)

### CI / 開発ツール `{@status:s-ci}`

正本: [SPEC_CICD.md](./SPEC_CICD.md)

* [x] Workflow `Swift Test` (`test-macos` のみ、release ビルド、Codecov)
* [x] Workflow `Swift Quality` (`lint-swift` → `npm run lint:swift`)
* [x] `npm run lint:docs`
* [x] `npm run lint:swift` (SwiftLint / SwiftFormat / Periphery)
* [x] `npm run lint:build`
* [x] `npm run build:release` / `scripts/build-release.sh`
* [x] `npm run swift:ncu` / `swift:install` (外部依存なしでも `check` は終了コード **0**)
* [x] `scripts/lint-periphery.sh` — Periphery の Xcode toolchain 固定
* [x] `npm run version:sync` / `version:check` — [`sync-package-version.mjs`](../scripts/sync-package-version.mjs)
* [x] `npm run release:*` — [`release-milestones.sh`](../scripts/release-milestones.sh) (Ack / `upload-github-release` なし)
* [x] `npm run swift:pin-diff` と `swift:update` / `swift:resolve` / `swift:show-deps`
* [x] `.swift-version` **6.3** (`Package.swift` / Periphery と一致)

### Friend 消費 (運用) `{@status:s-friend}`

契約: [maintenance-sharing-spec.md §1.2](./maintenance-sharing-spec.md)

* [x] [S2J CozyBrew](https://github.com/stein2nd/s2j-cozy-brew): SPM、`slices.brew` merge
* [x] [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager): SPM、読取 + npm / Composer スライス merge

## ゲート外・任意 `{@status:s-h012}`

**100% 分母外** (未完了でも Store 本体の Must100% は維持)。

| # | 内容 | 備考 |
| --- | --- | --- |
| G1 | `npm` / `Composer` スライス型の Store 内集約 (中期) | CLI Manager 側 decision、CozyBrew 先行の記述あり |
| G2 | DocC / Xcode Preview | データ層ライブラリのため優先度低 |
| G3 | iOS ターゲット | 現行スコープは macOS のみ |
| G4 | `maintenance-sharing-spec` の CozyBrew ミラー削除 | 正本は本リポ `docs/` |

---

## スナップショット (カテゴリー別) `{@status:s-h013}`

| カテゴリー | 完了率 | 状態 |
| --- | --- | --- |
| 共有 JSON 契約 (正本 `docs/`) | 100% | `maintenance-sharing-spec.md` |
| Merger / SPI / パス / fingerprint | 100% | `Sources/S2JMaintenanceStore/` |
| ユニットテスト | 100% | Merger + Paths バックエンド |
| CI/CD (3ワークフロー) | 100% | iOS / Snapshot ワークフローなし |
| 開発ツール | 100% | `lint:periphery.sh`、`release:*`、`version:sync`、`swift:ncu*` |
| Friend 統合 | 100% | CozyBrew / CLI Manager (各リポで pin) |
| **全体 (概算)** | **100%** | チェックリスト **31/31** |

## 機能スナップショット `{@status:s-h014}`

| 領域 | 状態 | メモ |
| --- | --- | --- |
| `maintenance-snapshot.json` decode | ✅ | Public 表面 |
| `MaintenanceSnapshotMerger` | ✅ | slice + axis、ファイルロック |
| `@_spi(S2JFriend)` | ✅ | fingerprint / merge API |
| `user-state.json` | ✅ | `MaintenanceUserStateStore` |
| Periphery (Store 正本) | ✅ | `lint:periphery` |
| GitHub Actions: 3本 | ✅ | `version-check` なし |
| 見出しタグ | ✅ | [specs.md §見出しタグ](./specs.md) |

---

## 直近マイルストーン `{@status:s-h015}`

| 版 | 内容 |
| --- | --- |
| v0.0.1 | CozyBrew から切り出し、CI、契約ドキュメント |
| v0.0.2 | `build:release*`、`project.yml` (`defaultConfig: Release`)、タグリリース |
| v0.0.5 | `release-milestones.sh`、`sync-package-version.mjs`、`spm-pin-diff` 横展開 |
| v0.0.4 | `scripts/lint-periphery.sh`、`lint:periphery` の Xcode toolchain 固定 |
| v0.0.3 | `swift-quality.yml`、`swift-deps.sh`、`docs/status` / `SPEC_CICD`、`README` 兄弟リポ同型 |

---

## 短期 Backlog 索引 `{@status:s-backlog}`

詳細は各リポの status / Issue を参照。Store 本体で手を入れる候補のみ列挙します。

| 優先 | 項目 | 参照 |
| --- | --- | --- |
| — | 契約変更時は本リポ `maintenance-sharing-spec.md` を先に更新し、CHANGELOG → タグ → friend の pin | [SPEC_CICD.md §6–§7](./SPEC_CICD.md) |
| 低 | G1中期スライス型の Store 集約 | CLI Manager [decision](https://github.com/stein2nd/s2j-cli-manager/blob/main/docs/maintenance-store-npm-composer-decision.md) |