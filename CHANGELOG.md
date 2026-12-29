# AnymeZ v1.1.0+2 (Windows)

Windows x64 build of **AnymeZ**, a Windows-focused fork of [AnymeX](https://github.com/RyanYuuki/AnymeX) (based on `v3.2.4`).

## Quick Start
- **Portable ZIP:** Extract the entire archive to a folder (do not run from inside the ZIP viewer) and launch `anymez.exe`, keeping all DLLs and subfolders (`data\`, `bin\`, `yt-dlp\`, `Shaders\`) together.
- **Installer (`.exe`):** Run the setup wizard. Use standard **Uninstall AnymeZ** to keep your data, or **Uninstall AnymeZ (Full Clean)** to remove the app and all AnymeZ data (`Documents\AnymeZ\`, `%APPDATA%\com.example\AnymeZ`, and WebView2 cache).

## What's New in v1.1.0+2
- Merged upstream **AnymeX `v3.2.4`** updates.
- Added Windows installer support (`inno_bundle` / Inno Setup) with **dual uninstallers** (standard keep-data and Full Clean).
- Moved Windows user data folder to **`Documents\AnymeZ\`**.
- Renamed Windows executable to **`anymez.exe`** and updated maintainer links to **`RavenDevX/AnymeZ`**.
- Updated **About** and **Donate & Support** pages for desktop (centered layout, offline avatar fallback, clear upstream attribution, and public Telegram link).
- Defaulted **Episode Range** dropdown to **All** and fixed `Color & Shaders` live preview (removed dark overlay scrim and auto-hide controls while open).
- Fixed guest MyAnimeList browsing (Tenrai fallback when `MAL_CLIENT_ID` is unset), Downloads sidebar icon contrast, automatic desktop extension bridge initialization, and saved Aniyomi repo hydration.
- Fixed Windows font-change crash guard (`flutter_window.cpp`) and clean update-version display in the update sheet.

## Included Windows Features
- Local media library hub with metadata/cover matching, search, sorting, and manual cover/series linking (`Fix Match`).
- Offline-first AniList/MAL sync queue with automatic retry and conflict checks.
- Expanded D3D11 video shaders (Anime4K Ultra, denoise pre-pass, and 10 bundled shaders in `Shaders\`).
- Subtitle handling improvements (header-aware fetching, UTF-8/Latin-1/WebVTT normalization, English-first ranking, audio-language auto policy).
- 30-second background next-episode preloader, desktop mini-player (PiP), Back/Forward history, mouse side buttons, and quick list jump controls (`Go to Top`, `Go to EP`, `Go to Bottom`).
- Light, OLED, and Liquid Mode fixes, faithful custom/monochrome colors, 50% to 150% brightness slider, and pinned Settings button.

## Bug Reports & Updates
- Telegram: https://t.me/AnymeZ/1
- GitHub Issues: https://github.com/RavenDevX/AnymeZ/issues/new/choose

## Credits & Licenses
- Original AnymeX by RyanYuuki & team (MIT License, `LICENSE-AnymeX.md`)
- AnymeZ Windows fork by RAVEN (`RavenDevX`)
- `libmpv` (GPL License, `LICENSE-libmpv.GPL`), FFmpeg, `yt-dlp`, and bundled shaders belong to their respective authors.
