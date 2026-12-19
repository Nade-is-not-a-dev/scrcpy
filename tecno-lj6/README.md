# TECNO LJ6 (MT6789) tuning notes

Device-specific scrcpy profile, measured on the real device over USB.
Goal: balanced quality vs. latency.

## Device profile

- TECNO LJ6, Android 16 (SDK 36), SoC MediaTek MT6789
- Panel: 1080x2460, modes 60/90/120 Hz (60 Hz active at idle; apps can
  trigger 120 Hz)
- Video encoders (`--list-encoders`):
  - `c2.mtk.avc.encoder` (hardware AVC, default)
  - `c2.mtk.hevc.encoder` (hardware HEVC)
  - `c2.android.*` software fallbacks (not used)
- Host decode verified: D3D11VA hardware decoding, Direct3D 11 renderer

## What was measured

Recorded 16 s sessions (`--no-audio --no-video-playback`) while driving
the screen with scripted `adb input swipe` gestures, then counted
encoded frames in the recordings with ffprobe. USB transfer measured
15-43 MB/s during server push, far above the video bitrate, so the
link was never the bottleneck.

Home-screen motion, first pass (frames / last PTS):

- default (native, 8 Mbit/s): 884 frames / 16.9 s
- downscaled 1920, 12 Mbit/s, cap 60 fps: 925 / 16.3 s
- same + `low-latency=1`: 1000 / 17.1 s

Repeat of the low-latency A/B (order reversed):

- `low-latency=1`: 852 / 16.7 s
- without it: 859 / 17.0 s

The `low-latency` MediaFormat key is therefore within noise on the
MTK encoder: not proven to help, not proven to hurt. It is opt-in in
the launch script (`-LowLatency`).

Settings app motion (screen reset before each run, 120 Hz active):

- downscaled 1920, cap 60 fps: 935 and 904 frames
- native 1080x2460, uncapped: 1271 and 1074 frames

Downscaling and capping at 60 fps loses frames on this device because
the encoder sustains native resolution and the display boosts to
120 Hz in motion. HEVC produced slightly fewer frames than AVC
(816 vs ~855 in the same test batch), so AVC stays the default.

## Chosen profile

`run-tecno-lj6.ps1` uses:

- `--video-encoder=c2.mtk.avc.encoder` (explicit hardware encoder)
- `--video-bit-rate=16M` (default 8 Mbit/s macroblocks on text/motion
  at 1080x2460; USB has ample headroom)
- `--max-fps=120` (match the panel's peak refresh instead of the
  60 fps encoder default)

Video buffering stays at the scrcpy default of 0.

## Not measured

No glass-to-glass latency measurement was performed (that requires a
camera/photodiode rig). Scripted swipe motion is not perfectly
reproducible between runs, which is why conclusions above only claim
what repeated runs support: keep native resolution, do not cap fps,
prefer AVC over HEVC on this device, and treat `low-latency=1` as
optional. Audio was excluded from benchmarks; it does not affect the
video encode path measured here.
