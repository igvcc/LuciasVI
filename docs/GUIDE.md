# Lucia's VI — Complete User Guide

Welcome to **LuciasVI**, the unified single-file launcher and Xbox Series compatibility runtime for Windows 10/11.

---

## 1. Which Download Should I Pick?

Go to the **Releases** page and download **one** file:

| File | Best For |
|---|---|
| **`Lucias-Universal.exe`** | **Most users** — works on any modern Intel or AMD CPU (2015+, AVX2) with NVIDIA, AMD Radeon, or Intel Arc GPUs. |
| **`Lucias-Zen3.exe`** | **AMD Ryzen 5000 / 7000 / 9000** users (compiled with `-C target-cpu=znver3` for maximum CPU throughput). |

Both files are **100% self-contained**: on first launch, the embedded runtime files unpack automatically to `%LOCALAPPDATA%\Lucias\runtime\`.

---

## 2. First-Time Setup (30 Seconds)

1. Place `Lucias-Universal.exe` (or `Lucias-Zen3.exe`) into any folder you like (for example `C:\Games\LuciasVI\`).
2. Double-click the `.exe` — the native dark-mode launcher window opens with **no console window** and **no PowerShell**.
3. If the red **First-time setup** banner appears, click **📁 Select Game Folder** and choose the directory containing your legal copy of `game_scarlett_master.exe`.
4. Click **✨ Auto-Optimize for My PC**. LuciasVI reads your GPU vendor, exact VRAM, CPU threads, and free RAM via Windows DXGI and applies the best stutter-free settings automatically.
5. Under **Quick Settings → Controller Prompts**, pick **PlayStation**, **Xbox**, **Keyboard**, or **Auto**.
6. Click **▶ PLAY**.

---

## 3. Understanding the 1-Click Presets

- **Series S Smooth (`8 GB BEST`)**: 1080p Balanced DLSS/FSR, Frame Generation 2×/3×, `TD=2`, `4000 MB` stream budget (`0` pager refusals), `78%` VRAM placement cap + automatic **Dynamic VRAM Governor**. Designed for **multi-hour stutter-free sessions** (~80–95 FPS with DLSS FG 3×) on 8 GB GPUs like the RTX 3070 / RX 6700 / RTX 4060.
- **Series X Balanced (`HIGH 1080P`)**: Xbox Series X lighting, fixed 32-lane shadows & 3D volumetric clouds at 1080p Balanced with sharper `TD=1` textures (~72–86 FPS with DLSS FG 3× on 8 GB GPUs, ~6.4 GB VRAM). Recommended for 8–12+ GB GPUs.
- **Series X Native 1080p (`100% DLAA`)**: Full native `1920×1080` rendering with zero downscaling. Best on 12–16+ GB GPUs or paired with FG 2×/3×.
- **Turbo (`6 GB MAX FPS`)**: 720p upscaled, low shadows, `2400 MB` stream budget. Built for 6 GB VRAM cards and maximum framerate.

---

## 4. In-Game Controls & Live Overlays

| Key | Feature |
|---|---|
| **`F4`** | Open / close the built-in **Mod Menu** |
| **`F9`** | Toggle the **Apple Glass Performance HUD** (FPS, frame time, VRAM, CPU%) |
| **`F10`** | Open the **Live Settings Menu** — changes to upscaler mode, Frame Generation, and graphics apply **immediately without restarting** |
| **`F12`** | Capture a native full-resolution **PNG screenshot** to `%LOCALAPPDATA%\Lucias\screenshots\` |

### Live Telemetry in the Launcher
Keep the launcher window open in the background while playing to watch live **FPS**, **Frame ms**, **p99**, **VRAM**, **Free RAM**, and **Pager Refusals**, or click **■ STOP GAME** at any time.

---

## 5. Adding Other / Custom Builds

Click the **`+ Add Custom Build`** card in the **Builds** shelf and select any `.exe` or `.cmd` build on your machine. Custom builds are saved to `%APPDATA%\LuciasLauncher\config.json` and can be removed anytime with the `✕` button.

---

## 6. Using the Built-In Doctor & 1-Click Repair

Click **🩺 Doctor** in the top bar to run 8 automatic health checks:
1. **GPU & VRAM** detection
2. **Game Folder** (`game_scarlett_master.exe`) verification
3. **Unified Engine & Runtime Bundle** status
4. **Upscaler & Frame Generation DLLs** (DLSS/Streamline on NVIDIA, FSR on AMD/Intel)
5. **No Foreign `dxgi.dll` Conflict** (foreign `dxgi.dll` hooks block Streamline Frame Generation)
6. **Shader Pipeline Cache** status
7. **Available System RAM** check
8. **Dynamic VRAM Governor & F12 Screenshots** status

Click **🔧 1-Click Repair** inside the Doctor modal to clean stale crash/error logs and terminate any hung game processes.
