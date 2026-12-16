# S2J Maintenance Store

**S2J Maintenance Store** (`S2JMaintenanceStore`) は、S2J アプリ間で共有する `maintenance-snapshot.json` / `user-state.json` の読み書き、merge を担う **macOS 用 Swift パッケージ** です。

| 消費側 | 用途 |
| --- | --- |
| [S2J CozyBrew](https://github.com/stein2nd/s2j-cozy-brew) | `slices.brew` の merge (Outdated / Doctor / vulns 等) |
| [S2J CLI Manager](https://github.com/stein2nd/s2j-cli-manager) | 読取 + `@_spi(S2JFriend)` による `npm` / `composer` スライス merge |

契約の正本: [docs/maintenance-sharing-spec.md](docs/maintenance-sharing-spec.md)

## 開発

```bash
swift test
npm ci
npm run lint:swift   # xcodegen / SwiftLint / SwiftFormat / Periphery
npm run lint:build     # Xcode 既定 DerivedData でビルド確認
npm run build:release        # Release Framework → build/DerivedData (derivedDataPath 固定)
npm run build:release:clean  # 上記の前に build/DerivedData を削除
```

`project.yml` から `s2j-maintenance-store.xcodeproj` を生成する場合:

```bash
npm run xcode:generate
```

`scripts/build-release.sh` は [S2J Cozy Brew](https://github.com/stein2nd/s2j-cozy-brew) の `install-applications.sh --build-only` と同型です (スキーム `S2JMaintenanceStore`、成果物 `build/DerivedData/Build/Products/Release/S2JMaintenanceStore.framework`)。兄弟リポ [s2j-about-window](https://github.com/stein2nd/s2j-about-window) / [s2j-source-list](https://github.com/stein2nd/s2j-source-list) も同じ npm スクリプト名です。

`.xcodeproj` はリポジトリに含めず、ローカルまたは CI で生成します (兄弟リポ `s2j-source-list` と同様)。

## SPM 依存

```swift
.package(url: "https://github.com/stein2nd/s2j-maintenance-store.git", revision: "…"),
// …
.product(name: "S2JMaintenanceStore", package: "s2j-maintenance-store"),
```

## 移行メモ

実装はもともと `s2j-cozy-brew` 内の SPM ターゲットでした。本リポへの切り出し後、CozyBrew / CLI Manager は **本 URL + revision pin** に差し替えます。
