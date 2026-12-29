# Installation Guide for AnymeZ (Windows)

AnymeZ targets **Windows 10 and Windows 11 (x64)**.

## Download & Install

Get the latest Windows installer (`.exe`) from [GitHub Releases](https://github.com/RavenDevX/AnymeZ/releases):

1. Download `AnymeZ-x86_64-<version>-Installer.exe`.
2. Run the setup wizard. If Windows SmartScreen shows **"Unknown publisher"** (unsigned build), click **More info → Run anyway**.
3. Launch **AnymeZ** from the Start Menu or Desktop shortcut.

The installer bundles `bin\` (FFmpeg), `Shaders\`, and `yt-dlp\` automatically.

## Updating

Download and run the newer `AnymeZ-x86_64-<version>-Installer.exe` — it closes any running `anymez.exe` instance, upgrades the app in place, and keeps all your data.

## Uninstalling (Two Modes)

- **Uninstall AnymeZ** (Windows **Settings → Apps** or Start Menu): removes the app files and keeps your user data (`Documents\AnymeZ\` and `%APPDATA%\com.example\AnymeZ`).
- **Uninstall AnymeZ (Full Clean)** (Start Menu or install folder): prompts for confirmation, then removes the app and all AnymeZ data (`Documents\AnymeZ\`, `%APPDATA%\com.example\AnymeZ`, and WebView2 cache).

## Requirements

- Windows 10 or Windows 11 (x64)
- Microsoft Visual C++ 2015 to 2022 Redistributable (x64)
- Microsoft Edge WebView2 Runtime (already installed on most Windows 10/11 systems)

## Local data

AnymeZ stores settings, tracking tokens, history, and optional local files inside your Windows user profile (`Documents\AnymeZ\` and `%APPDATA%\com.example\AnymeZ`).

## Other platforms and package managers

This fork focuses on Windows x64 builds only. For Android, iOS, Linux, macOS, Scoop, or Chocolatey packages, use upstream [AnymeX](https://github.com/RyanYuuki/AnymeX).
