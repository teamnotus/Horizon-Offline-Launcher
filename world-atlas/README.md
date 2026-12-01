# World Atlas 0.4.1 para Nightly 2026-11-26 · 283cc14

Mod [World Atlas](https://github.com/publicusr/atlas) (mapa, minimapa, radar de entidades y
waypoints) recompilado contra el `horizon-mod-api` del build `283cc1448c80a4e2e7f09c2da1b111eff333c2c6`,
la nightly que instala este launcher.

El `.hmod` publicado por el autor apunta al SDK `0a875da91dbb0fdcb7ba8c42c11341aa229af51a`
(upstream, 20/11/2026) y el juego lo rechaza por ABI en cualquier otra nightly.

## Contenido

| Archivo | Qué es |
|---|---|
| `install.ps1` | Instalador para Windows (PowerShell 5.1+): descarga, verifica y coloca todo. |
| `README.txt` | Instrucciones para quien recibe el mod. |
| `LICENSE` | MIT de `publicusr/atlas` v0.4.1. |

Los binarios van como assets del release
[`world-atlas-0.4.1-283cc14`](https://github.com/teamnotus/Horizon-Offline-Launcher/releases/tag/world-atlas-0.4.1-283cc14),
no en el árbol del repo:

- `world_atlas-0.4.1.hmod` — SHA-256 `fdbfd732a0ef7b01517f75c64035c4acb26227a942dae4287556bc7e84165fef`
- `horizon-wasm-std.wasm` — SHA-256 `3c647d91c7c943ffb65a31ec406392de328daa7a6d2779e44e71c3561068b7dc`
- `world-atlas-283cc14.zip` — los dos anteriores, `LICENSE` y `README.txt`

## Instalación (Windows)

```powershell
irm https://github.com/teamnotus/Horizon-Offline-Launcher/releases/download/world-atlas-0.4.1-283cc14/install.ps1 | iex
```

Con el juego cerrado. Instala en `%APPDATA%\horizon\horizon-mods\` y en
`%APPDATA%\horizon-launcher\versions\nightly-2026-11-26-283cc14\`, respetando `HORIZON_HOME`,
`HORIZON_LAUNCHER_HOME` y una carpeta de datos elegida en el launcher
(`%APPDATA%\horizon-launcher-location\location.json`).

Para quitarlo:

```powershell
& ([scriptblock]::Create((irm https://github.com/teamnotus/Horizon-Offline-Launcher/releases/download/world-atlas-0.4.1-283cc14/install.ps1))) -Uninstall
```

## Recompilar

```sh
git clone --branch v0.4.1 https://github.com/publicusr/atlas
cd atlas/atlas
# Cargo.toml: [workspace], horizon-mod-api = { path = "<checkout>/crates/horizon-mod-api" },
#             sdk = "283cc1448c80a4e2e7f09c2da1b111eff333c2c6"
cargo horizon-mod build --wasm
# target/horizon-mod/world_atlas.hmod
```

El miembro wasm std se genera con `cargo horizon-mod wasm-std` y hay que dejarlo junto al
`horizon-client` de la versión: `.github/workflows/game.yml` no lo empaqueta, así que una
instalación limpia del launcher no lo trae.
