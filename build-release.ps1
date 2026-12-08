# Builds both unified single-file self-extracting executables (Launcher + Emulator + Runtime Bundle):
#   1. Lucias-Universal.exe  (-C target-cpu=x86-64-v3, AVX2 — works on all modern Intel & AMD CPUs)
#   2. Lucias-Zen3.exe       (-C target-cpu=znver3 — maximum speed on Ryzen 5000+, also deployed as bin\larp.exe)
param(
    [string]$BundleDir = 'C:\pulpit\larp\bin',
    [string]$OutDir = 'C:\pulpit\larp',
    [switch]$SkipUniversal,
    [switch]$SkipZen3
)
$ErrorActionPreference = 'Stop'

$running = Get-Process -Name 'larp', 'game_scarlett_master', 'Lucias-Zen3', 'Lucias-Universal' -ErrorAction SilentlyContinue
if ($running) {
    Write-Error "Close the running game/launcher first ($($running.Name -join ', '))."
    exit 1
}

Push-Location $PSScriptRoot
try {
    $env:LUCIAS_BUNDLE_DIR = $BundleDir
    $env:LARP_BUILD = "Lucia's Unified"

    if (-not $SkipUniversal) {
        Write-Host "=== [1/2] Building Lucias-Universal.exe (x86-64-v3 AVX2 + Self-Extracting Bundle) ==="
        $env:RUSTFLAGS = '-C target-cpu=x86-64-v3'
        cargo build --release -p larp --target-dir target-universal
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        $uSrc = Join-Path $PSScriptRoot 'target-universal\release\larp.exe'
        $uDst = Join-Path $OutDir 'Lucias-Universal.exe'
        Copy-Item -LiteralPath $uSrc -Destination $uDst -Force
        $ui = Get-Item -LiteralPath $uDst
        Write-Host "Deployed: $($ui.FullName) ($([math]::Round($ui.Length / 1MB, 2)) MB)"
    }

    if (-not $SkipZen3) {
        Write-Host "=== [2/2] Building Lucias-Zen3.exe & bin\larp.exe (znver3 + Self-Extracting Bundle) ==="
        $env:RUSTFLAGS = '-C target-cpu=znver3'
        cargo build --release -p larp
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        $zSrc = Join-Path $PSScriptRoot 'target\release\larp.exe'
        $zDst1 = Join-Path $OutDir 'Lucias-Zen3.exe'
        $zDst2 = Join-Path $OutDir 'bin\larp.exe'
        Copy-Item -LiteralPath $zSrc -Destination $zDst1 -Force
        Copy-Item -LiteralPath $zSrc -Destination $zDst2 -Force
        $zi = Get-Item -LiteralPath $zDst1
        Write-Host "Deployed: $($zi.FullName) & $zDst2 ($([math]::Round($zi.Length / 1MB, 2)) MB)"
    }
} finally {
    Pop-Location
}
