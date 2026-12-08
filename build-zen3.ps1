# Builds larp.exe optimized for Ryzen 9 5900X (Zen 3: AVX2/FMA/BMI2/MOVBE)
# and deploys it to C:\pulpit\larp\bin\larp.exe when the game is not running.
param(
    [string]$DeployDir = 'C:\pulpit\larp\bin',
    [switch]$NoDeploy
)
$ErrorActionPreference = 'Stop'

$running = Get-Process -Name 'larp', 'game_scarlett_master' -ErrorAction SilentlyContinue
if ($running) {
    Write-Error "Gra jest uruchomiona ($($running.Name -join ', ')). Zamknij gre przed kompilacja i deploymentem."
    exit 1
}

Push-Location $PSScriptRoot
try {
    $env:RUSTFLAGS = '-C target-cpu=znver3'
    $env:LARP_BUILD = "Lucia's Zen3"
    Write-Host "Building release larp.exe ($env:LARP_BUILD) with RUSTFLAGS='$env:RUSTFLAGS'..."
    cargo build --release -p larp
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    if (-not $NoDeploy) {
        $src = Join-Path $PSScriptRoot 'target\release\larp.exe'
        $dst = Join-Path $DeployDir 'larp.exe'
        if (-not (Test-Path $src)) {
            throw "Built binary not found at $src"
        }
        Copy-Item -LiteralPath $src -Destination $dst -Force
        $item = Get-Item -LiteralPath $dst
        Write-Host "Deployed: $($item.FullName) ($(([math]::Round($item.Length / 1MB, 2))) MB, $($item.LastWriteTime))"
    }
} finally {
    Pop-Location
}
