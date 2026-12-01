World Atlas 0.4.1 para Horizon Offline Launcher
================================================

Version del juego: Nightly 2026-11-26 - 283cc14 (obligatoria).
En otra nightly el mod se rechaza por ABI.

Contenido del zip
-----------------
- world_atlas-0.4.1.hmod   El mod, recompilado contra el build 283cc14.
- horizon-wasm-std.wasm    Miembro wasm std que una instalacion limpia no trae.
- LICENSE                  MIT, publicusr/atlas v0.4.1.
- README.txt               Este archivo.

Instalacion automatica (Windows)
--------------------------------
Abre PowerShell y pega:

  irm https://github.com/teamnotus/Horizon-Offline-Launcher/releases/download/world-atlas-0.4.1-283cc14/install.ps1 | iex

Si la politica de ejecucion lo bloquea:

  powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://github.com/teamnotus/Horizon-Offline-Launcher/releases/download/world-atlas-0.4.1-283cc14/install.ps1 | iex"

Cierra el juego antes de ejecutarlo.

Instalacion manual
------------------
1. Cierra Horizon.
2. Copia world_atlas-0.4.1.hmod a:
     %APPDATA%\horizon\horizon-mods\
3. Copia horizon-wasm-std.wasm junto al horizon-client.exe de la version:
     %APPDATA%\horizon-launcher\versions\nightly-2026-11-26-283cc14\
4. Anade esta linea a %APPDATA%\horizon\horizon-mods.txt:
     mod.world_atlas:true
5. Abre Horizon y comprueba en Options > Mods que World Atlas esta activo.

Teclas
------
M   Mapa completo
N   Minimapa
J   Waypoint en el bloque apuntado
Z   Ampliar el mapa
[ ] Zoom del minimapa
