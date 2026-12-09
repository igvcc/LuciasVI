# Lucia's VI — Frequently Asked Questions (FAQ)

---

### Q: Why does the game suddenly drop to 3–15 FPS after 1–2+ hours of playing on an 8 GB GPU?
**A:** On 8 GB VRAM cards (e.g. RTX 3070 / RTX 4060), long driving sessions in dense city areas can fill dedicated VRAM and cause Windows WDDM to spill textures over PCIe into system RAM.
- **Immediate fix without restarting (keep your save!)**: Press **`F10`** in-game → switch **Upscaler Mode** to `Performance` (or toggle `Frame Generation` Off → On after 2 seconds). This rebuilds render targets and immediately frees VRAM so you can safely reach a save point.
- **Permanent fix**: Use the **Series S Smooth** preset (or click **✨ Auto-Optimize for My PC**), which sets `TD=2`, `LUCIAS_PLACE_PCT=78`, `LUCIAS_KEPT_MIPS_MB=64`, and `stream_budget=4000`.

---

### Q: The HUD / UI (like the fuel gauge) animates smoothly, but the game world briefly freezes while driving!
**A:** That happens when `stream_budget` is set too low (e.g. `2800 MB`), causing the world streamer to refuse map/collision chunks while you drive fast.
- **Fix:** Set **Stream Budget** in Quick Settings to **`4000`** (for 8 GB cards) or **`Default`** (for 12–16+ GB cards).

---

### Q: I'm using a PS4 DualShock 4 or PS5 DualSense controller, but the game shows PC keyboard prompts!
**A:** In the launcher under **Quick Settings → Controller Prompts**, select **`PlayStation`** and restart the game. Button prompt icons are initialized once at startup.

---

### Q: Which Frame Generation setting should I use on a 60 Hz monitor?
**A:** Use **`2x`** (not `3x`). On a 60 Hz display, `28–30 base FPS × 2 = 56–60 FPS` matches your monitor's refresh rate smoothly. Using `3x` pushes generated output above 60 Hz (`80–90 FPS`), which can cause frame pacing judder and extra input latency.

---

### Q: Does LuciasVI work on AMD Radeon and Intel Arc GPUs?
**A:** **Yes.** LuciasVI detects your GPU vendor automatically via DXGI:
- **NVIDIA RTX**: Uses **DLSS (Preset E — 5× faster than Preset M)** + **DLSS Frame Generation** (with Streamline / MFG support).
- **AMD Radeon & Intel Arc**: Automatically switches to **AMD FidelityFX FSR 3.1** + **FSR Frame Generation** and disables NVIDIA-only switches.

---

### Q: Why is `DLSS Preset E` recommended over `Preset M`?
**A:** Real GPU profiler measurements on RTX 3070 show **Preset E** takes only **`0.46 ms`** per frame versus **`~2.5 ms`** for Preset M (Transformer) — a **5× speedup** on DLSS upscaling with sharp 1080p image quality.

---

### Q: Frame Generation stopped working after I added ReShade / OptiScaler!
**A:** Any foreign `dxgi.dll` placed next to the executable intercepts `IDXGISwapChain` before Streamline and disables DLSS Frame Generation. Open **🩺 Doctor** in the launcher to verify **No Foreign `dxgi.dll` Conflict** is green.

---

### Q: Does LuciasVI require PowerShell or an internet connection?
**A:** **No.** Everything runs natively in Rust with Windows' built-in Edge WebView2 over an in-memory `app://` protocol. Zero network ports, zero PowerShell scripts, and 100% offline.

---

### Q: Windows Defender / Antivirus flagged the single `.exe` — is it safe?
**A:** Unsigned Rust executables that embed compressed archives or spawn child processes can occasionally trigger heuristic false positives. This repository is **100% open source** — you can inspect every line of code and compile your own binary from source in ~2 minutes using `scripts\build-release.ps1`.

---

### Q: Where are my saves, settings, screenshots, and launcher config stored?
- **Game saves & `settings.ini`**: `<folder_next_to_exe>\data\7952987A\`
- **Native `F12` screenshots**: `%LOCALAPPDATA%\Lucias\screenshots\` (override with `LUCIAS_SCREENSHOT_DIR`)
- **Shader pipeline cache**: `<folder_next_to_exe>\cache\`
- **Launcher settings & custom builds**: `%APPDATA%\LuciasLauncher\config.json`
- **Auto-extracted runtime files** *(when running standalone)*: `%LOCALAPPDATA%\Lucias\runtime\`
