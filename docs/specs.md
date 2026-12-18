# S2J Maintenance Store — 仕様索引

## ドキュメント一覧 `{@specs:s-h001}`

| 文書 | 内容 |
| --- | --- |
| [status.md](./status.md) | **実装状況の入口** (スナップショット・チェックリスト) |
| [maintenance-sharing-spec.md](./maintenance-sharing-spec.md) | App Group JSON、Merger、SPI、スライス契約 (**正本**) |
| [SPEC_CICD.md](./SPEC_CICD.md) | GitHub Actions、npm、`swift-deps.sh` (§4)、リリース §6、XcodeGen §5 |
| [../README.md](../README.md) | 消費側一覧、開発コマンド要約 |
| [../CHANGELOG.md](../CHANGELOG.md) | リリース履歴 |

## 関連リポジトリ `{@specs:s-h002}`

| リポ | 役割 |
| --- | --- |
| [S2J CozyBrew](https://github.com/stein2nd/s2j-cozy-brew) | `slices.brew` 主管、`brew` 実行 |
| [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) | `slices.npm` / `slices.composer`、ダッシュボード読取 |
| [S2J CozyBrew `docs/maintenance-sharing-spec.md`](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/maintenance-sharing-spec.md) | 契約の **ミラー** (リンク互換) |

## クイック参照 `{@specs:quick-ref}`

* **実装状況 (一覧)** → [status.md](./status.md)
* **メンテナンス共有契約** → [maintenance-sharing-spec.md](./maintenance-sharing-spec.md)
* **CI / ローカル lint / SPM (`swift:ncu*`)** → [SPEC_CICD.md](./SPEC_CICD.md) §2・§4 (詳細は [Cozy Brew dependency_updates § SPM](https://github.com/stein2nd/s2j-cozy-brew/blob/main/docs/dependency_updates.md))

## 見出しタグ `{@specs:heading-tags}`

`docs/**/*.md` の見出し末尾 `` `{@file:section-id}` `` は [S2J docs-linter](https://www.npmjs.com/package/@s2j/docs-linter) 用です。`npm run docs:heading-tags` で付与・更新できます。