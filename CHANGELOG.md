# AnymeZ v1.0.0+1 (Windows Portable)

Windows x64 portable build of **AnymeZ**, a Windows-focused fork of [AnymeX](https://github.com/RyanYuuki/AnymeX) (based on `v3.2.3+45`).

## Quick Start
1. Download `AnymeZ-Windows.zip` (`115.6 MB`).
2. Extract the entire archive to a folder (do not run from inside the ZIP viewer).
3. Launch `anymex.exe`, keeping all DLLs and subfolders (`data\`, `bin\`, `yt-dlp\`, `Shaders\`) together.

## What's Added in AnymeZ
- Windows-only update checker pointing to `blackravenbackup-design/AnymeZ` and updated About page crediting RyanYuuki and the AnymeX team.
- Local media library hub with metadata matching, search, sorting, and manual cover selection.
- Offline-first AniList/MAL sync queue with automatic retry and conflict checks.
- Expanded video shaders (Anime4K Ultra, denoise pre-pass, and 10 bundled D3D11 shaders in `Shaders\`).
- Subtitle handling improvements (UTF-8/Latin-1/WebVTT normalization, English-first ranking, audio-language auto policy).
- Desktop mini-player (PiP), Back/Forward navigation history, mouse side buttons, and quick list jump controls.
- Light, OLED, and Liquid Mode fixes, faithful custom/monochrome colors, 50% to 150% brightness slider, and pinned Settings button.

## Checksum (SHA-256)
```text
E323EBECA50D6DBA649755FC6B57CF3A963E7A6F7623F3C7E64C1086C6C216A8  AnymeZ-Windows.zip
```

## Credits & Licenses
- Original AnymeX by RyanYuuki & team (MIT License, `LICENSE-AnymeX.md`)
- AnymeZ Windows fork by RAVEN (`blackravenbackup-design`)
- `libmpv` (GPL License, `LICENSE-libmpv.GPL`), FFmpeg, `yt-dlp`, and bundled shaders belong to their respective authors.
