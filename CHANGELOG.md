# AnymeZ v1.1.0 (Windows)

Windows x64 build of **AnymeZ**, a Windows-focused fork of [AnymeX](https://github.com/RyanYuuki/AnymeX) (based on upstream `v3.2.4`).

## Quick Start
- **Installer (`AnymeZ-x86_64-1.1.0-Installer.exe`, 86.5 MB):** Full Windows setup wizard bundling `bin\` (FFmpeg), `Shaders\`, and `yt-dlp\`. Future `.exe` releases upgrade in place while keeping your data. Includes **dual uninstallers**:
  - **Uninstall AnymeZ** — removes the app and keeps your data.
  - **Uninstall AnymeZ (Full Clean)** — removes the app and all AnymeZ data (`Documents\AnymeZ\`, `%APPDATA%\com.example\AnymeZ`, and WebView2 cache).

> Windows SmartScreen may show "Unknown publisher" because the installer is unsigned. Click **More info → Run anyway** to proceed.

## What's New in v1.1.0
- Merged upstream **AnymeX `v3.2.4`** updates.
- Added Windows installer (`inno_bundle` / Inno Setup 6) with force-close during upgrades, bundled FFmpeg / `Shaders` / `yt-dlp`, fixed `anymez.exe` shortcuts, and **dual uninstallers**.
- Moved Windows user data folder to **`Documents\AnymeZ\`** with one-time non-destructive migration (copies database, extensions, shaders, tools, `mpv.conf`, and backups; skips large `Downloads`/`Clips`/`local` folders).
- Added **AnymeZ Extras** folder in Player Settings with inline slot pickers (`Hidden / Top / Left / Right / Menu`) and unified **`Clip Tools`** pill (`[ IN | ] OUT | ✂ Clip`) across all player themes.
- Removed upstream donation UI & popups (kept upstream credit, contributors, and MIT notice in About).
- Cleaned version display (`v1.1.0` / `based on v3.2.4`, no `+build` suffix) and updated Telegram link to [t.me/AnymeZ/1](https://t.me/AnymeZ/1).

## Fixes & Performance
- Fixed FFmpeg clip export error (`parse_playlist`) on proxied HLS streams.
- Fixed Windows exit crash (`flutter_windows.dll`) by deferring `windowManager.close()` and added a font-change crash guard (`flutter_window.cpp`).
- Defaulted seasonal effects to Off, locked folder dialogs to the parent window, added a 30s Discord RPC reconnect cooldown, and enabled `framedrop=vo` on Windows.
- Defaulted **Episode Range** to **All** and fixed `Color & Shaders` live preview scrim.
- Fixed guest MyAnimeList browsing (Tenrai fallback when `MAL_CLIENT_ID` is unset), Downloads sidebar icon contrast, automatic extension bridge initialization, and saved Aniyomi repo hydration.

## Included Windows Features
- Local media library hub with metadata/cover matching, search, sorting, and manual cover/series linking (`Fix Match`).
- Offline-first AniList/MAL sync queue with automatic retry and conflict checks.
- Expanded D3D11 video shaders (Anime4K Ultra, denoise pre-pass, `ArtCNN`, `CuNNy`, `FSRCNNX`, `RAVU`, `KrigBilateral`, `SSimDownscaler`).
- Subtitle handling improvements (header-aware fetching, UTF-8/Latin-1/WebVTT normalization, English-first ranking, audio-language auto policy).
- 30-second background next-episode preloader, desktop mini-player (PiP), Back/Forward history, mouse side buttons, and quick list jump controls (`Go to Top`, `Go to EP`, `Go to Bottom`).

## Checksum (SHA-256)
```text
765fc02cbcaf3f085c60fd29f395c2dada177b3bc6f07b2d8074cc77850954aa  AnymeZ-x86_64-1.1.0-Installer.exe
```

## Bug Reports & Updates
- Telegram: https://t.me/AnymeZ/1
- GitHub Issues: https://github.com/RavenDevX/AnymeZ/issues/new/choose

## Credits & Licenses
- Original AnymeX by RyanYuuki & team (MIT License, `LICENSE-AnymeX.md`)
- AnymeZ Windows fork by RAVEN (`RavenDevX`)
- `libmpv` (GPL License, `LICENSE-libmpv.GPL`), FFmpeg, `yt-dlp`, and bundled shaders belong to their respective authors.
