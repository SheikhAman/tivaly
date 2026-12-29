<div align="center">

<img src="assets/app_icon.png" width="112" height="112" alt="Tivaly Logo" />

# Tivaly

**Cross-Platform Live TV & IPTV Streaming Player — Built for Web, Android, iOS & Windows**

A production-grade Flutter streaming experience powered by **MediaKit**, **GetX (MVC+S)**, **Hive offline caching**, and a custom **Vercel Edge HLS CORS Proxy** — engineered for instant playback, responsive theater layouts, and zero clutter.

[![Live Web App](https://img.shields.io/badge/Live%20Demo-tivaly.vercel.app-6366F1?style=for-the-badge&logo=vercel&logoColor=white)](https://tivaly.vercel.app)
[![Download Android APK](https://img.shields.io/badge/Download-Android%20APK-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/SheikhAman/tivaly/releases/latest/download/tivaly-android.apk)
[![Download Windows ZIP](https://img.shields.io/badge/Download-Windows%20x64-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/SheikhAman/tivaly/releases/latest/download/tivaly-windows-x64.zip)
[![Latest Release](https://img.shields.io/github/v/release/SheikhAman/tivaly?style=for-the-badge&color=E50914&label=Release&cacheSeconds=60)](https://github.com/SheikhAman/tivaly/releases/latest)
[![CORS Proxy](https://img.shields.io/badge/Edge%20Proxy-Live-1CE783?style=for-the-badge&logo=vercel&logoColor=black)](https://vercel-proxy-one-neon.vercel.app)
[![Flutter](https://img.shields.io/badge/Flutter-3.41%20Stable-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)

[Live Demo](#live-demo) &bull; [Key Features](#key-features) &bull; [Downloads](#downloads--platforms) &bull; [How It Works](#how-it-works) &bull; [Architecture](#architecture) &bull; [Project Structure](#project-structure) &bull; [Tech Stack](#tech-stack) &bull; [Play Store & Legal](#play-store--legal-disclaimer)

</div>

---

## Live Preview

<div align="center">

<picture>
  <source srcset="screenshots/tivaly_showcase.webp" type="image/webp" />
  <img src="screenshots/tivaly_showcase.gif" width="100%" alt="Tivaly Cross-Platform Showcase" />
</picture>

<br />
<sub><b>Animated Showcase</b> — Brand Hero &bull; Real Web Live Player &bull; Architecture Highlights &bull; Multi-Platform Downloads</sub>

</div>

<br />

<div align="center">

<img src="screenshots/tivaly_player_web.jpg" width="100%" alt="Tivaly Live Web Player with Up Next Sidebar" />

<br />
<sub><b>Live Web Player</b> — Clean <code>/player</code> URL, direct-first HTTPS playback with automatic Vercel Edge CORS fallback, and collapsible Theater Mode (<code>T</code> / <code>F</code>)</sub>

</div>

<br />

<div align="center">

<picture>
  <source srcset="screenshots/tivaly_mobile_showcase.webp" type="image/webp" />
  <img src="screenshots/tivaly_mobile_showcase.gif" width="100%" alt="Tivaly Mobile Portrait & Landscape Showcase" />
</picture>

<br />
<sub><b>Mobile Experience</b> — Dual portrait player views, auto-reconnect fallback controls, and landscape live playback (exact <code>1280×640</code> frame)</sub>

</div>

---

## Live Demo

| Surface | URL | Notes |
| :--- | :--- | :--- |
| **Web App (Production)** | [https://tivaly.vercel.app](https://tivaly.vercel.app) | Flutter 3.41 CanvasKit release, clean path URLs (no `#`), SPA rewrite |
| **HLS CORS Edge Proxy** | [https://vercel-proxy-one-neon.vercel.app](https://vercel-proxy-one-neon.vercel.app) | Vercel Edge Function rewriting `.m3u8` playlists & streaming `.ts` segments with CORS |
| **Source Playlists** | [iptv-org/iptv](https://github.com/iptv-org/iptv) | Public open-source M3U playlists (14 curated packs built in) |

> **Browser Note:** Web playback automatically attempts direct HTTPS streaming first, then falls back seamlessly through the Vercel Edge CORS proxy if a broadcaster blocks browser requests or serves `http://`.

---

## Key Features

### Playback Engine
- **Cross-Platform HLS/M3U8 Player (`media_kit`)**: Hardware-accelerated native playback on Android, iOS, and Windows (`libmpv`), plus `hls.js` on Web.
- **Smart Web Playback Recovery**: Handles `media_kit` web `width`/`height` resize streams, filters spurious browser `DOMException` load races, and uses direct-first with automatic CORS proxy fallback.
- **Auto-Reconnect & Stall Watchdog**: Retries dropped streams automatically (up to 2 attempts) and detects frozen live playback before showing a clean, user-friendly fallback card.
- **Lazy Dead-Link Filtering (`DeadChannelService`)**: Hides failing streams automatically with a 6-hour cooldown persisted in `GetStorage` — never probes 11,000+ links on startup, and restores channels automatically on refresh or recovery.

### Responsive UI/UX (Midnight Royal Design System)
- **Adaptive Theater Layouts**:
  - **Mobile Portrait**: Compact header, 16:9 video strip, sleek action rail, and infinite-scrolling **Up Next** list.
  - **Mobile Landscape**: True immersive fullscreen (`immersiveSticky`) with system bars hidden — never falls into the desktop sidebar layout.
  - **Desktop / Wide Web**: Split theater view with collapsible **Up Next** sidebar (**Theater Mode** via `×`, fullscreen icon, or **`T`/`F`** keys).
- **Auto-Sliding Hero Banner**: 4 curated slides (Live TV, Sports, Movies & Drama, Kids & Cartoons) with custom vector artwork clusters, clickable dot indicators, and 5-second auto-advance (pauses on hover).
- **Compact Discovery Rails**: Slim **Continue Watching** cards and horizontal **Browse Categories** grid with real vector SVG flags (`country_flags`) — zero emoji tofu boxes on Web.
- **Branded Loading & Caching**: Consistent `loading_animation_widget` animations across splash, lists, buttons, and player HUD, plus `CachedChannelLogo` with branded Tivaly logo shimmer and resolution-capped disk/memory caching.

### Power User Features
- **Full Custom Playlist CRUD**: Add, edit, and delete custom M3U playlists (Hive-persisted) with inline field validation (`errorText`).
- **Quick Zap & Keyboard Shortcuts**: Slide-over channel zapper (auto-closes on select), stream inspector (raw URLs gated behind `kDebugMode` for production safety), and desktop hotkeys (`Space`, `↑`/`↓`, `←`/`→`, `M`, `A`, `Z`, `I`, `T`/`F`, `Esc`).
- **Seamless Infinite Pagination**: 20-item initial batch with silent scroll-triggered auto-loading across channel grids and player playlists.

---

## Downloads & Platforms

| Device | Download | How to Install | Best For |
| :--- | :--- | :--- | :--- |
| **Web (Any Device)** | [![Open Web App](https://img.shields.io/badge/Open-tivaly.vercel.app-6366F1?style=flat-square&logo=vercel&logoColor=white)](https://tivaly.vercel.app) | **No install** — just open in Chrome/Edge/Safari | Instant streaming on any device |
| **Android Mobile / Tablet** | [![Download Android APK](https://img.shields.io/badge/Android-tivaly--android.apk-3DDC84?style=flat-square&logo=android&logoColor=white)](https://github.com/SheikhAman/tivaly/releases/latest/download/tivaly-android.apk) | Download `.apk` → tap to install (enable "Install unknown apps" if asked) | **Best mobile experience** (zero CORS, all channels) |
| **Windows Desktop (PC / Laptop)** | [![Download Windows ZIP](https://img.shields.io/badge/Windows%2010%2F11-tivaly--windows--x64.zip-0078D6?style=flat-square&logo=windows&logoColor=white)](https://github.com/SheikhAman/tivaly/releases/latest/download/tivaly-windows-x64.zip) | Download `.zip` → **Extract All** → double-click **`tivaly.exe`** | **Best desktop experience** (zero CORS, Theater Mode) |
| **iOS (iPhone / iPad)** | [View Releases](https://github.com/SheikhAman/tivaly/releases) | Build locally via `flutter build ipa --release` | Native iOS playback |

> **Auto-Built via GitHub Actions:** Every version tag (`v*`) automatically compiles and attaches `tivaly-android.apk` (Mobile) and `tivaly-windows-x64.zip` (Desktop) to [GitHub Releases](https://github.com/SheikhAman/tivaly/releases/latest).

---

## How It Works

### How Users Use Tivaly
1. **Launch & Browse**: Opens into the Midnight Royal dashboard with 14 ready-to-watch packs (*Worldwide, Bangladesh, Movies, Kids, Sports, News, Music, Entertainment, India, Pakistan, UK TV, USA TV, Documentary, Animation*).
2. **Pick or Add Playlists**: Tap any category to browse channels instantly (20 per batch with seamless scroll loading), or tap **`+ Add Playlist`** to add your own M3U provider link. Manage custom lists anytime in **Settings → My Playlists** (Edit / Delete).
3. **Watch Anywhere**: Tap any channel to launch the player.
   - On **Mobile**, rotate for true fullscreen or swipe vertically for brightness/volume.
   - On **Web / Desktop**, press **`T`** or **`F`** to toggle Theater Mode (full-width video without sidebar).
4. **Auto-Recovery**: Unavailable streams are hidden temporarily (6h cooldown) and can be re-checked anytime via pull-to-refresh. Favorites are never silently removed.

### Visual Flow Diagrams

#### System Architecture (Modular GetX MVC+S)

```mermaid
flowchart TD
    subgraph UI ["Presentation Layer (Views & Widgets)"]
        Home["HomeView<br>(Hero, Continue Watching, Categories)"]
        Chan["ChannelView<br>(Search & 20-Item Pagination)"]
        Player["PlayerView<br>(Theater Mode, Zapper, Inspector)"]
        Settings["SettingsView<br>(Theme, My Playlists CRUD, Cache)"]
    end

    subgraph Logic ["State Layer (GetX Controllers)"]
        HC["HomeController"]
        CC["ChannelController"]
        PC["PlayerController"]
        DCS["DeadChannelService<br>(6h Cooldown Cache)"]
    end

    subgraph Data ["Data & Caching Layer"]
        IP["IptvProvider<br>(Dio + Hive 6h Cache)"]
        PP["PlaylistProvider<br>(Hive CRUD)"]
        M3U["M3uParser<br>(Isolate on Native)"]
    end

    subgraph Playback ["Playback & Edge Delivery"]
        MK["MediaKit (libmpv / hls.js)"]
        VP["Vercel Edge CORS Proxy<br>(.m3u8 Rewrite + .ts Stream)"]
    end

    Home --> HC
    Chan --> CC
    Player --> PC
    Settings --> HC
    HC --> PP
    CC --> IP
    IP --> M3U
    CC <--> DCS
    PC <--> DCS
    PC --> MK
    MK -- "Web HTTP / CORS Fallback" --> VP
```

#### Smart Web Playback Flow

```mermaid
flowchart LR
    A["User Selects Channel"] --> B{"Platform == Web?"}
    B -- "No (Android / iOS / Windows)" --> C["Direct Stream via libmpv"]
    B -- "Yes (Web)" --> D{"Starts with http://?"}
    D -- "Yes" --> E["Route via Vercel Edge Proxy"]
    D -- "No (https://)" --> F["Try Direct HTTPS Stream"]
    F -- "Success" --> G["Playing (width/height emitted)"]
    F -- "CORS / Load Error" --> E
    E -- "Rewritten .m3u8 + CORS" --> G
    E -- "Failed After Retries" --> H["Mark Dead (6h Cooldown)<br>+ Friendly Fallback Card"]
```

---

## Project Structure

```text
├── assets/
│   ├── app_icon.png                 # 1024x1024 master Tivaly icon (pure black bg)
│   └── logos/                       # Vector SVG logo explorations & HTML preview
├── vercel-proxy/                    # Deployed Vercel Edge HLS CORS proxy
├── cloudflare-proxy/                # Alternative Cloudflare Workers CORS proxy
├── deno-proxy/                      # Alternative Deno Deploy proxy
├── web/
│   ├── index.html                   # Clean Flutter Web shell
│   ├── vercel.json                  # SPA path-routing rewrite (/(.*) -> /index.html)
│   └── icons/                       # PWA & favicon assets
├── windows/                         # Native runner configured with BINARY_NAME "tivaly"
└── lib/
    ├── main.dart                    # MediaKit, Hive, URL strategy & service bootstrap
    └── app/
        ├── core/
        │   ├── network/             # Dio client, interceptors, exceptions, connectivity
        │   ├── routes/              # Clean path routes & GetX bindings
        │   ├── services/            # DeadChannelService, Storage, Locale, Theme
        │   ├── utils/               # Snackbars, validators, formatters
        │   ├── values/              # Midnight Royal colors, sizes, strings, typography
        │   └── widgets/             # CachedChannelLogo, LoadingView, GlassContainer, etc.
        ├── data/
        │   ├── helpers/             # M3uParser (isolate-friendly parsing)
        │   ├── models/              # CategoryModel, ChannelModel
        │   └── providers/           # IptvProvider, PlaylistProvider, FavoritesProvider
        └── modules/
            ├── splash/              # Branded wave-loader splash screen
            ├── dashboard/           # Adaptive bottom pill nav / desktop side rail
            ├── home/                # HeroBanner, ContinueWatchingRail, CategoryCard
            ├── channel/             # Searchable 20-item paginated channel browser
            ├── player/              # VideoPlayerWidget, HUD, Zapper, Inspector, UpNextList
            ├── favorites/           # Persistent saved channels
            ├── search/              # Global channel search
            ├── settings/            # Dynamic accent seeds, My Playlists CRUD, cache control
            └── common/              # Fallback & utility views
```

---

## Tech Stack

| Layer | Package / Tool | Version | Role |
| :--- | :--- | :--- | :--- |
| **Framework** | Flutter (Stable) | `3.41.x` | Cross-platform UI (CanvasKit on Web, Skia/Impeller on Native) |
| **State & Routing** | `get` | `^4.7.3` | Reactive state management, DI, and clean routing |
| **Video Engine** | `media_kit` / `media_kit_video` | `^1.2.6` / `^2.0.1` | Cross-platform HLS/M3U8 playback (`libmpv` + `hls.js`) |
| **Networking** | `dio` | `^5.9.2` | HTTP client with timeouts & playlist fetching |
| **Offline Cache** | `hive` / `hive_flutter` | `^2.2.3` / `^1.1.0` | 6-hour playlist cache, favorites, history, custom playlists |
| **Preferences** | `get_storage` | `^2.1.1` | Theme, accent seed, and dead-channel cooldown TTL map |
| **Images & Flags** | `cached_network_image` / `country_flags` | `^3.4.1` / `^1.1.1` | Cached logos & crisp vector SVG country flags |
| **Motion & Polish** | `loading_animation_widget` / `shimmer` | `^1.3.0` / `^3.0.0` | Branded logo shimmer & modern wave/arc loaders |
| **Edge Proxy** | Vercel Edge Functions | Runtime `edge` | Rewrites `.m3u8` URLs and injects CORS headers |

---

## Quick Start (Local Development)

```bash
# 1. Clone the repository
git clone https://github.com/SheikhAman/tivaly.git
cd tivaly

# 2. Install dependencies
flutter pub get

# 3. Run on your target platform
flutter run -d chrome      # Web (uses deployed Vercel Edge proxy on fallback)
flutter run -d android     # Android (direct native playback)
flutter run -d windows     # Windows Desktop (requires VS 2022 C++ Build Tools)
```

### Deploying Your Own CORS Proxy (Optional)

```bash
cd vercel-proxy
npx vercel login
npx vercel --prod
```

Then build Web pointing to your proxy:

```bash
flutter build web --release --no-wasm-dry-run --dart-define=WEB_STREAM_PROXY=https://<your-proxy>.vercel.app
```

---

## Play Store & Legal Disclaimer

**Can this app be published on Google Play?**
Yes — **as a neutral media player** (similar to VLC, TiviMate, or IPTV Smarters). However, bundling third-party live TV playlists directly in a store release can cause policy rejection or DMCA claims if a stream is copyrighted.

**Recommended Play Store Checklist:**
1. Ship the store build as an **empty/neutral player** (or include only verified public-domain/open-license test streams) and let users add their own M3U playlist links.
2. Replace the boilerplate `applicationId` (`com.sheikhaman.getx_mvc_boilerplate`) with a unique reverse-domain ID (e.g., `com.<yourname>.tivaly`).
3. Include a visible **Disclaimer** stating that Tivaly does not host, provide, or broadcast any media content.
4. Provide a valid **Privacy Policy URL** and avoid copyrighted TV channel logos in store listing screenshots.

> **Disclaimer:** Tivaly is a media player application. It does not host, store, or stream any copyrighted video content. Public channel lists referenced in development are sourced from the community-maintained [iptv-org/iptv](https://github.com/iptv-org/iptv) repository. Users are responsible for the content they access through custom playlists.

---

## License

Distributed under the [MIT License](LICENSE).
Copyright &copy; 2026 Sheikh Aman.
