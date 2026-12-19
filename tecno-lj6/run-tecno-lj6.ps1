<#
.SYNOPSIS
    scrcpy launch profile tuned for TECNO LJ6 (MediaTek MT6789, Android 16).

.DESCRIPTION
    Measured on the actual device over USB (see README.md in this folder):
    - The MediaTek hardware AVC encoder sustains the native 1080x2460
      panel, including brief 120 Hz bursts; downscaling to 1920 and
      capping at 60 fps delivered fewer frames, not lower latency.
    - The generic "low-latency=1" MediaFormat key was A/B-neutral on
      this encoder (within run-to-run noise), so it is kept optional:
      pass -LowLatency to enable it.
    - HEVC (c2.mtk.hevc.encoder) produced slightly fewer frames than
      AVC on this device, so AVC is the default here.

    Extra scrcpy arguments can be appended, e.g.:
        .\run-tecno-lj6.ps1 --fullscreen --record=session.mkv
#>
param(
    [string]$ScrcpyPath = "",
    [switch]$LowLatency,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ExtraArgs
)

if (-not $ScrcpyPath) {
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA "Temp\opencode\scrcpy-rel\win64\scrcpy-win64-v5.1\scrcpy.exe"),
        "scrcpy.exe"
    )
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) { $ScrcpyPath = $candidate; break }
        $resolved = Get-Command $candidate -ErrorAction SilentlyContinue
        if ($resolved) { $ScrcpyPath = $resolved.Source; break }
    }
}

if (-not $ScrcpyPath -or -not (Test-Path $ScrcpyPath)) {
    Write-Error "scrcpy.exe not found. Pass -ScrcpyPath <path> or put scrcpy.exe next to this script."
    exit 1
}

$scrcpyArgs = @(
    "--video-encoder=c2.mtk.avc.encoder"
    "--video-bit-rate=16M"
    "--max-fps=120"
)
if ($LowLatency) {
    $scrcpyArgs += "--video-codec-options=low-latency=1"
}
if ($ExtraArgs) {
    $scrcpyArgs += $ExtraArgs
}

Write-Host "Launching: $ScrcpyPath $($scrcpyArgs -join ' ')"
& $ScrcpyPath @scrcpyArgs
exit $LASTEXITCODE
