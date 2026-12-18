# docs_mod — メンテナンス共有の索引

**契約の正本は [docs/maintenance-sharing-spec.md](../docs/maintenance-sharing-spec.md)** です。

| トピック | 正本 |
| --- | --- |
| メンテナンス JSON / Merger / SPI | [maintenance-sharing-spec.md](../docs/maintenance-sharing-spec.md) |
| CI / npm / XcodeGen / リリース手順 | [SPEC_CICD.md](../docs/SPEC_CICD.md) (§1–§8) |
| SPM (`swift-deps.sh`) 詳細 | [Cozy Brew dependency_updates § SPM](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md) (本リポ §4は要約) |
| 仕様一覧 | [specs.md](../docs/specs.md) |
| 実装状況 | [status.md](../docs/status.md) |

CozyBrew 側ミラー: [s2j-cozy-brew `docs/maintenance-sharing-spec.md`](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/maintenance-sharing-spec.md)

---

## 実装段階 (P0– P5) と本リポ `{@docs_mod_readme:s-p0-p5}`

[maintenance-sharing-spec.md §8](../docs/maintenance-sharing-spec.md) と対応します。

| 段階 | 状態 (本リポ) |
| --- | --- |
| **P4** `S2JMaintenanceStore` SPM | **完了** — 本 Git リポが正本 (`Sources/S2JMaintenanceStore`) |
| Merger / fingerprint / テスト | **完了** — `MaintenanceSnapshotMerger`、ユニットテストは `Tests/` |
| App Group 実体 | CozyBrew / CLI Manager の Entitlement、実行時 (契約は §1) |

P0– P3 / P5の画面、`user-state` 作業は主に CozyBrew / CLI Manager 側です。