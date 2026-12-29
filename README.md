<div align="center">
  <img src="assets/images/logo.png" alt="AnymeZ icon" width="140" height="140">

  <p align="center">
    <img src="https://img.shields.io/badge/platform-windows%20x64-06599d?color=white&labelColor=black&style=for-the-badge" alt="Platform: Windows x64">
    <a href="https://github.com/RavenDevX/AnymeZ/releases"><img src="https://img.shields.io/github/downloads/RavenDevX/AnymeZ/total?color=white&labelColor=black&label=Downloads&style=for-the-badge" alt="GitHub Downloads"></a>
    <a href="https://github.com/RavenDevX/AnymeZ/stargazers"><img src="https://img.shields.io/github/stars/RavenDevX/AnymeZ?color=white&labelColor=black&style=for-the-badge" alt="GitHub Stars"></a>
  </p>
</div>

# AnymeZ: Windows Tracking Client

> [!NOTE]
> **Status: Beta — now working (with some known issues).**
> The app is now working on Windows x64, though some bugs and rough edges still exist. Please report bugs via [Telegram](https://t.me/AnymeZ/1) or [GitHub Issues](https://github.com/RavenDevX/AnymeZ/issues/new/choose).

**AnymeZ** is a Windows-focused fork of [AnymeX](https://github.com/RyanYuuki/AnymeX) built with Flutter. It tracks anime, manga, and novels through [AniList](https://anilist.co/) and [MyAnimeList](https://myanimelist.net/), and tracks movies and TV shows through [Simkl](https://simkl.com/) and [Trakt](https://trakt.tv/).

> [!IMPORTANT]
> **AnymeZ is a tracking tool only.** It does not host, provide, distribute, or endorse any streaming content, media files, or third-party extensions.
>
> Users are responsible for how they use the app and any third-party services or extensions they interact with, and for complying with copyright and intellectual property laws. AnymeZ integrates only with the official APIs of supported tracking services (AniList, MyAnimeList, Simkl, and Trakt). Legal inquiries, including DMCA claims, must be directed to the relevant third-party services rather than AnymeZ or its maintainers. The app is provided as-is without warranties.
>
> By using AnymeZ, you agree to the [Terms of Service and Disclaimer](./TOS.md).

## Downloads

<div align="center">
  <p>
    <a href="https://github.com/RavenDevX/AnymeZ/releases"><img src="https://img.shields.io/github/v/release/RavenDevX/AnymeZ?include_prereleases&color=white&labelColor=black&display_name=tag&style=for-the-badge&label=Latest%20Beta" alt="Latest Beta Release"></a>
  </p>
</div>

See the [Installation Guide](./INSTALLATION.md) for portable ZIP and installer steps, Windows requirements, and local data paths.

## Preview

<p align="center">
  <img src="github_assets/desktop/preview_1.png" width="100%" alt="Desktop interface preview from upstream AnymeX">
  <br>
  <sub>Desktop interface preview from upstream AnymeX. Updated AnymeZ screenshots will be added after the next release.</sub>
</p>

## Windows Features

Based on upstream AnymeX `v3.2.4`, AnymeZ focuses on Windows x64 and adds:

- Windows installer (`inno_bundle` / Inno Setup) with **dual uninstallers** (standard uninstall keeps data, **Full Clean** uninstall removes app + user data) and dedicated `Documents\AnymeZ\` storage
- Dedicated `anymez.exe` binary, Windows-focused update checker pointing to `RavenDevX/AnymeZ`, and an updated About page crediting RyanYuuki and the upstream AnymeX team
- Local media library hub with automatic metadata/cover matching, live search, sorting, and manual cover/series linking (`Fix Match`)
- Offline-first AniList and MyAnimeList sync queue with automatic retry and conflict checks
- Guest MyAnimeList browsing fallback via Tenrai when `MAL_CLIENT_ID` is not set
- Video shader options including Anime4K Ultra, a bilateral denoise pre-pass, and D3D11-compatible upscalers (`ArtCNN`, `CuNNy`, `FSRCNNX`, `RAVU`, `KrigBilateral`, and `SSimDownscaler`)
- Unobstructed live preview when adjusting Color & Shaders (dark overlay scrim removed and controls auto-hidden while open)
- Subtitle handling improvements including header-aware fetching, UTF-8/Latin-1/WebVTT normalization, English-first track ranking, and automatic subtitle toggle by audio language
- 30-second background next-episode preloader and desktop mini-player (PiP) when leaving playback
- Browser-style Back/Forward navigation history, mouse side-button navigation, and a pinned sidebar Settings button
- Quick list navigation controls (auto-scroll to active item, Go to Top, jump-to-entry modal, Go to Bottom, and Episode Range defaulting to **All**)
- Light, OLED, and Liquid Mode fixes, faithful custom and monochrome colors, and a 50% to 150% theme brightness slider
- Desktop runtime fixes (automatic extension bridge initialization, saved Aniyomi repo hydration, and Downloads sidebar icon contrast)
- Redesigned desktop **About** and **Donate & Support** pages with centered layout, offline avatar fallback, and clear upstream attribution

## Documentation

- [Installation Guide](./INSTALLATION.md) for Windows setup and requirements
- [Development Guide](./DEVELOPMENT.md) for building from source and running the Windows GitHub Actions workflow
- [Terms of Service and Privacy Statement](./TOS.md)
- **Bug Reports & Updates:** [Telegram](https://t.me/AnymeZ/1) or [GitHub Issues](https://github.com/RavenDevX/AnymeZ/issues/new/choose)

## Visitors

<img src="https://count.getloli.com/@AnymeZ?name=anymez&theme=rule34&padding=8&offset=0&align=top&scale=1&pixelated=1&darkmode=auto" alt="AnymeZ visitor counter">

## Upstream Credits & Community

AnymeZ builds directly on [AnymeX](https://github.com/RyanYuuki/AnymeX) by Ryan Yuuki and its contributors. You can support the upstream project and join its community channels below:

<a href="https://ko-fi.com/ryanyuuki7" target="_blank"><img height="36" style="border:0px;height:36px;" src="https://storage.ko-fi.com/cdn/kofi1.png?v=3" border="0" alt="Support upstream AnymeX on Ko-fi"></a>

- Upstream repository: [RyanYuuki/AnymeX](https://github.com/RyanYuuki/AnymeX)
- Discord: [discord.gg/GKVvSyXDUD](https://discord.gg/GKVvSyXDUD)
- Telegram: [t.me/AnymeX_Discussion](https://t.me/AnymeX_Discussion)
- Reddit: [r/AnymeX_](https://www.reddit.com/r/AnymeX_/)

<a href="https://github.com/RyanYuuki/AnymeX/graphs/contributors">
  <img alt="Upstream AnymeX contributors" src="https://img.shields.io/github/contributors/RyanYuuki/AnymeX?style=flat-square&label=Upstream%20Contributors&labelColor=%230f1318&color=%230f1318">
</a>
<br>
<a href="https://github.com/RyanYuuki/AnymeX/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=RyanYuuki/AnymeX" alt="Upstream AnymeX Contributors">
</a>

## Trakt Notice

AnymeZ uses Trakt but is not endorsed or certified by Trakt.

## License

AnymeZ is licensed under the MIT License, keeping the original AnymeX copyright notice (`Ryan _`). See [LICENSE.md](./LICENSE.md) for the full text.
