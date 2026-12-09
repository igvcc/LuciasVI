# Lucia's VI (`LuciasVI`) — Unified Single-File Launcher & Xbox Series Runtime

**Lucia's VI** is a single-executable Windows application written in Rust that combines a native **Netflix / Apple Glass-style Launcher** (built with `tao` + Windows WebView2) and a high-performance **Xbox Series compatibility runtime (`lucias`)** into one portable `.exe` file.

Double-click the executable to open the GUI launcher — or pass CLI subcommands (`run`, `translate`, `inspect`, `nv-profile`, etc.) to use it directly from a terminal.

> **Documentation:** [📘 Full User Guide](docs/GUIDE.md) · [❓ FAQ & Troubleshooting](docs/faq.md) · [⬇️ Latest Releases](https://github.com/igvcc/LuciasVI/releases)

---

## Highlights

- **Single Portable Executable**:
  - Launcher UI, embedded artwork, and emulator live in one `.exe` (no PowerShell scripts, no localhost HTTP server, no console window when double-clicked).
  - **Clean Process Isolation**: Clicking **PLAY** spawns the binary itself (`current_exe() run ...`) in a fresh process with a clean virtual address space (`0x140000000`), keeping WebView2 completely isolated from D3D12, DXGI, and Streamline Frame Generation.
  - **Optional Self-Extracting Runtime Bundle**: Local builds can optionally pack `dlss/`, `fsr/`, `streamline/`, `mfg/`, `D3D12/`, and compiled `shader-replace/*.dxil` inside the binary via `LUCIAS_BUNDLE_DIR` (auto-extracted once on first run to `%LOCALAPPDATA%\Lucias\runtime\<hash>\`). Third-party DLLs are never committed to this repository.
- **Universal Hardware Auto-Detection (NVIDIA, AMD, Intel Arc)**:
  - Native Win32 DXGI probe detects your GPU vendor, exact dedicated VRAM, CPU thread count, and free system RAM.
  - **1-Click Auto-Optimize**: Automatically selects **DLSS + DLSS FG** on NVIDIA or **FSR 3.1 + FSR FG** on AMD / Intel Arc, plus safe VRAM placement ceilings (`LARP_PLACE_PCT`), mip caps, and `stream_budget` per VRAM tier (`6 GB`, `8 GB`, `12 GB`, `16+ GB`).
- **Built-in Performance Optimizations**:
  - **AVX2 BCPack** (`1.6–1.77×` faster texture decompression on modern CPUs).
  - **RT Counters in Local VRAM** (`PR #2335` + `#995`) — eliminates PCIe atomic stalls in RaytraceVBuffer compute shaders (`>1.0 ms` GPU savings).
  - **Memory & GPU Queue Improvements** — upload heap thrash elimination, 4-thread texture detiling, mip deduplication, command allocator pool capping, `draw.rs` state deduplication, `0.5 ms` Windows timer resolution, and VRAM Guard.
  - **In-Game Overlays**: Apple Glass `F9` performance HUD, `F10` live settings menu, and `F4` Mod Menu.
- **Zero Hardcoded Paths**:
  - Automatically discovers its workspace relative to the executable, stores persistent launcher preferences in `%APPDATA%\LuciasLauncher\config.json`, auto-discovers sibling engine builds, and supports adding any custom `.exe` / `.cmd` build via native Windows file dialogs.

---

## Quick Start

1. Download or build **`Lucias-Universal.exe`** (all modern Intel & AMD CPUs, AVX2) or **`Lucias-Zen3.exe`** (AMD Ryzen 5000+).
2. Double-click the executable — no installation or PowerShell required.
3. On first run, click **Select Game Folder** and choose the directory containing your legal copy of `game_scarlett_master.exe`.
4. Click **Auto-Optimize for My PC** (or pick one of the 1-click presets: *Series S Smooth*, *Series X Balanced*, *Series X Native 1080p*, *Turbo Low-VRAM*).
5. Choose your **Controller Prompts** (*PlayStation*, *Xbox*, *Keyboard*, or *Auto*) and click **▶ PLAY**.
6. Keep the launcher open in the background to monitor **live FPS, frame time, p99, VRAM, Free RAM, and pager refusals**, or click **■ STOP GAME** anytime.

### In-Game Shortcuts

| Key | Action |
|---|---|
| `F4` | Open / close Mod Menu |
| `F9` | Toggle Apple Glass Performance HUD (FPS, frametime, VRAM, CPU%) |
| `F10` | Open live Settings Menu (changes apply immediately without restart) |
| `F12` | Save native full-resolution PNG screenshot (`%LOCALAPPDATA%\Lucias\screenshots\`) |

---

## Hardware Auto-Optimization Tiers

| Detected VRAM | Default Preset | Console Mode | Upscaler (NVIDIA / AMD & Intel) | Texture Detail | Stream Budget | VRAM Ceiling |
|---|---|---|---|---|---|---|
| `≤ 6 GB` | Turbo (Low VRAM) | Series S | DLSS / FSR Balanced + FG 2× | 2 levels down | `2400 MB` | `74%` |
| `8 GB` | Series S Smooth | Series S | DLSS / FSR Balanced + FG 2× | 2 levels down | `3600 MB` | `78%` |
| `10–12 GB` | Series X Balanced | Series X | DLSS / FSR Quality + FG 2× | 1 level down | `4200 MB` | `82%` |
| `16+ GB` | Series X Native | Series X | DLSS / FSR Native (DLAA) + FG 2× | Full | `default` | `85%` |

---

## Building from Source

### Prerequisites
- **Windows 10 / 11 (x64)** with built-in Microsoft Edge WebView2 Runtime.
- **Rust toolchain** (`1.88+`, MSVC target `x86_64-pc-windows-msvc`).
- **Windows SDK (`dxc.exe`)** for compiling HLSL shader replacements in `shaders/replace/`.

### Standard Release Build (No Embedded Third-Party DLLs)
```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-release.ps1
```
Outputs to `dist\`:
- `dist\Lucias-Universal.exe` (`-C target-cpu=x86-64-v3`, AVX2)
- `dist\Lucias-Zen3.exe` (`-C target-cpu=znver3`, Ryzen 5000+)

### Self-Extracting Bundle Build (Optional Local Packaging)
To embed your local runtime folder (`dlss/`, `fsr/`, `streamline/`, `mfg/`, `D3D12/`, `shader-replace/`) into a single standalone `.exe`:
```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-release.ps1 -BundleDir "path\to\runtime\bin" -OutDir "dist"
```

### Running Tests
```powershell
cargo test -p larp
```

---

## Repository Layout

```text
apps/
  larp/
    build.rs                     # DXIL shader compiler + optional self-extracting runtime bundler
    src/
      main.rs                    # Unified CLI & GUI entry point (no args -> Launcher, subcommand -> Emulator)
      launcher/
        mod.rs                   # Native Win32 window (tao) + WebView2 (wry) + JSON IPC router
        hardware.rs              # Native DXGI GPU/VRAM, CPU & RAM probe + Auto-Optimize logic
        bundle.rs                # Self-extracting runtime archive manager
        config.rs                # Portable path discovery, comment-preserving INI editor, presets
        runner.rs                # Self-reexec emulator spawner + external build discovery
        doctor.rs                # Win32 process monitor, 7-point System Doctor, 1-click Repair, telemetry
        assets/                  # Embedded English Netflix/Glass UI (index.html) & artwork
crates/
  larp-core/                     # Core config, switches, i18n
  larp-formats/                  # Texture detiling & AVX2 BCPack decompression
  larp-gpu/                      # D3D12 translation, RT VRAM, DLSS/FSR/Streamline, pipeline cache
  larp-hle/                      # Xbox Series HLE runtime, audio, input, settings
  larp-menu/                     # In-game F4/F9/F10 overlays
  larp-shader/                   # RDNA2 -> DXIL shader translator
shaders/
  replace/                       # Hand-tuned HLSL shader replacements
scripts/
  build-release.ps1              # Dual-target Universal (AVX2) + Zen 3 release builder
```

---

## Asset & Distribution Policy

This repository contains **source code only** — no copyrighted game files, dumps, saves, or third-party proprietary DLLs (DLSS, FSR, Streamline, Agility SDK) are included or accepted in pull requests.

## License

Licensed under the [GPL-3.0-or-later](LICENSE) license.
