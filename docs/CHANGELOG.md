# Changelog

All notable changes to `p4jb` will be documented in this file.

---

## [Unreleased]

### Added
- Added isolated PS4 `14.04` and `14.05` GoldHEN hosts vendored from `KAR0218/KAR0218.github.io` (`main` @ `d0fc38b`) without modifying `g2all/wobkot/` or legacy firmware folders:
  - Added `1404/` (`Afterglow-AfUnix` — `index.html`, `cache.html`, `Cache.manifest`, `payload.bin`, `rpc_worker.js`, `js/*`, `js/stages/*`) for PS4 `14.04` GoldHEN and `1405/` (`Exlpo` — `index.html`, `cache.html`, `Cache.manifest`, `f.ttf`, `goldhen.bin`, `main.js`, `rpc_worker.js`) for PS4 `14.05` GoldHEN; applied the lightweight TANIN light theme (`#dce2ea` geometric gradient, `../tanin-logo.png`, `.tanin-footer`) and Persian RTL UI localization (keeping technical `X1408S-*` log lines LTR) across `1404/*.html` and `1405/*.html`, and registered `../tanin-logo.png` in both `Cache.manifest` files (`tanin-theme v2`) while leaving all exploit JS, DOM IDs, and binaries untouched.
  - Added `font/ttf` MIME type and static cache support for `.ttf` (`1405/f.ttf`) across `lib/static-server.ts`, `server.py`, and `scripts/server.ps1`.
  - Extended `tests/static-server.test.ts` with `.ttf` MIME/`Cache-Control` checks, `/1404/` and `/1405/` HTTP checks, and manifest integrity assertions for `1404/Cache.manifest` and `1405/Cache.manifest`.
- Redesigned root `index.html` and `style.css` button layout into three structured rows (`.btn-row`):
  - Top row: 3 gold two-line hero buttons (`.btn.btn-multi.btn-hero`) — `Wobkot` (`PS4: 5.05 & 7.00–14.02 GoldHEN` → `g2all/index.html`), `Afterglow-AfUnix` (`PS4: 14.04 GoldHEN` → `1404/index.html`), and `Exlpo` (`PS4: 14.05 GoldHEN` → `1405/index.html`).
  - Middle row: all 5 legacy buttons (`5.05 FW v2.5`, `6.72 FW GoldHEN`, `6.72 FW v3.0`, `9.00 FW GoldHEN`, `9.00 FW v3.0`) on a single horizontal row using `.btn.btn-compact` (`198px` width, `17px` font) so they fit cleanly on `1280px` PS4 viewports without altering sub-host `.btn` dimensions.
  - Bottom row: `Restore Host`, removing nested `<a><button>` markup in root `index.html`.
- Updated `docs/PRD.md`, `docs/DESIGN_SYSTEM.md`, `docs/UX_FLOWS.md`, `docs/ARCHITECTURE.md`, `docs/ERROR_HANDLING.md`, `docs/TESTING.md`, `docs/DECISIONS.md` (Decision 006), `README.md`, and `AGENTS.md` to document `14.04`/`14.05` hosts and the new root layout.
- Added cross-platform 1–2 click local host launchers and offline setup guide (no changes to PS4 host HTML/CSS/JS/manifest files):
  - Upgraded `server.ts` with automatic free-port selection (`8080..8099` when `PORT` is unset) and clear LAN `PS4 URL` startup banner.
  - Added zero-dependency `server.py` (matching MIME types, `Cache-Control`, auto-port, and offline LAN IP detection) for iPhone (`a-Shell`), Android (`Termux`), Windows, and Linux.
  - Added `scripts/server.ps1` zero-install Windows PowerShell (`TcpListener`) fallback to `start-windows.bat` (requires neither Node, Python, internet, nor Administrator privileges) and optional auto-install of `python3` in `start-linux.sh`.
  - Added `start-windows.bat`, `start-linux.sh`, and `scripts/setup-termux.sh` (1-tap `Start-PS4-Host` / `Update-PS4-Host` Termux:Widget shortcuts).
  - Rewrote `README.md` with concise Persian setup guides for Online, Windows, Linux, Android, and iPhone, and updated `docs/ENVIRONMENT.md`.
- Configured production deployment target `https://github.com/taninbabol1/taninbabol1.github.io` (live at `https://taninbabol1.github.io/`) and updated project documentation for multi-maintainer handoff.

### Changed
- Synced upstream `GamerHack/GamerHack.github.io` (`upstream/main` @ `d108ce5`) for `g2all/wobkot/` while preserving the unified `TANIN` theme and Persian RTL messages:
  - Added `g2all/wobkot/lapse.js` and `g2all/wobkot/thread.js`, registered them in `g2all/wobkot.manifest` (`# static-bg v7`), updated `g2all/wobkot/main.js` (auto-creating hidden `#console` and deferring `main()`), and added `script.onload` calling `setTimeout(main, 100)` in `g2all/index.html`.
- Removed top host-title `<h1>` headings and `<hr>` dividers across 19 HTML pages (keeping empty `#msgs` containers and hidden counters on `672goldhen/index.html` so hover/status scripts keep working), cleared `onmouseout` title resets, and bumped offline manifests (`# static-bg v4` / `v5`).
- Localized status messages across all host pages (`505/`, `672/`, `672goldhen/`, `900goldhen/`, `900v3/`, `g2all/`, `restore/`) to Persian (`لطفا صبر کنید`, `عملیات موفقیت آمیز بود.`, `دستگاه کپی خور شده هست.`, `عملیات شکست خورد ، لطفا کنسول خود را خاموش و روشن کنید.`) and bumped offline manifests (`# static-bg v3` / `v4`).
- Unified the lightweight TANIN visual theme across all 20 HTML host pages (fixing `wobkot` out-of-memory crashes on PS4):
  - Replaced heavy full-screen `img.png` (`2720x1530` ≈ `16.6 MB` decoded RAM) with a pure-CSS light geometric background (`#f4f6f9`), transparent vector-rendered `tanin-logo.png` (`310x425`, `11.4 KB`, rendered at 300 DPI from `tanin logo 17.ai`), and large fixed `.tanin-footer` (`01132365317` / `taninbabol`).
  - Applied the shared background, dark text (`#0f172a`), amber/slate overrides for legacy inline `yellow`/`white` tags, and footer across root `style.css`, `g2all/style.css`, and all 20 HTML pages; updated legacy manifests to `# static-bg v2` and `g2all/` manifests to `# static-bg v3`.
- Synced `wip/debug-wobkot-bg-v9` with upstream `GamerHack/GamerHack.github.io` (`upstream/main` @ `4faab22`, GoldHEN `v2.4b19.3`) and replaced the video/GIF background system with a pure static background image:
  - Updated GoldHEN across `505/`, `672/`, `672goldhen/`, `900goldhen/`, `900v3/`, and `g2all/` from `v2.4b19` to `v2.4b19.3` (`goldhen_2.4b19.3.bin`) while keeping `TANIN` branding and the removed donations section in `index.html`.
  - Removed `bg-video.js`, `public/assets/aistudio/*`, all `<script src="...bg-video.js">` tags across all 20 HTML pages, and all `#p4jb-bg-*` CSS rules.
  - Added lossless `img.png` (`1024x576`, `120 KB`) as the pure `html` background in `style.css` (no dark scrim) and updated all 8 `*.manifest` files to `# static-bg v1` caching `../img.png` and `../style.css`.
- Updated background media assets (`public/assets/aistudio/`) with the revised corporate motion-graphics TANIN video and poster, and bumped all 8 `*.manifest` files to `# bg-video v9`:
  - Audio-stripped `tanin-bg.webm` (`1920x1080` VP9, `10.01s`, `471 KB`), audio-stripped `tanin-bg.mp4` (`1280x720` H.264 Main L3.1 `+faststart`, `10.00s`, `580 KB`), `tanin-poster.jpg` (`1280x720` JPEG, `57 KB`), and full 10s offline loop `tanin-bg.gif` (`560x315`, `5 fps`, `50 frames`, `64 colors`, `1.8 MB`).
- Replaced background video and image assets across all 20 HTML host pages with the new white geometric TANIN branding media and bumped all 8 `*.manifest` files to `# bg-video v8`:
  - Replaced `Tanin1080p_b1930797.webm` with audio-stripped `public/assets/aistudio/tanin-bg.webm` (`1920x1080` VP9, `10.01s`, `444 KB`), regenerated audio-stripped `public/assets/aistudio/tanin-bg.mp4` (`1280x720` H.264 Main L3.1 `+faststart`, `10.00s`, `485 KB`), regenerated `public/assets/aistudio/tanin-poster.jpg` (`1280x720` JPEG, `45 KB`) from the uploaded `.webp` image, and built full 10s offline loop `public/assets/aistudio/tanin-bg.gif` (`560x315`, `6 fps`, `60 frames`, `96 colors`, `1.8 MB`).
  - Updated `.p4jb-bg-scrim` in `style.css` from `rgba(10, 12, 18, 0.35)` to `rgba(10, 12, 18, 0.55)` to preserve white/yellow text readability over the bright background.
  - Updated `bg-video.js`, `tests/static-server.test.ts`, and `docs/DESIGN_SYSTEM.md` references to `tanin-bg.webm`.
- Synced upstream `GamerHack/GamerHack.github.io` (`upstream/main` @ `be801d1`) while preserving all `TANIN` branding and hybrid online/offline background playback (`bg-video.js`, `tanin-bg.gif`, `tanin-poster.jpg`, `../style.css`):
  - Updated GoldHEN across `505/`, `672/`, `672goldhen/`, `900goldhen/`, `900v3/`, and `g2all/` from `v2.4b18.14` to `v2.4b19` (`goldhen_2.4b19.bin`).
  - Replaced `g2all/900/`, `g2all/css/`, and `g2all/slopkit/` (and their cache pages/manifests) with the unified `g2all/wobkot/` engine (`g2all/cachewobkot.html`, `g2all/wobkot.manifest` using forward slashes `/`) for firmware `9.00`–`14.02`, and bumped all 8 offline manifests to `# bg-video v7`.
  - Updated `g2all/505/exploit.js`, `g2all/700/lapse.js`, added upstream `g2all/GoldHEN.svg` and `g2all/style.css` (keeping `../style.css` linked on `g2all/` pages to preserve the background layer), and updated `tests/static-server.test.ts` and `/docs`.
- Switched `bg-video.js` and all 10 `*.manifest` files (`# bg-video v6`) to a hybrid online/offline background architecture for PS4 WebKit:
  - Generated optimized `public/assets/aistudio/tanin-bg.gif` (`560x315`, 32 frames, `~1.6 MB`) from `Tanin1080p_b1930797.webm` and cached `tanin-bg.gif` + `tanin-poster.jpg` in all 10 `*.manifest` files (replacing unplayable-offline `.webm`/`.mp4` AppCache entries).
  - Updated `bg-video.js` to serve direct `<video>` when online (`tanin-bg.mp4` on PS4, `.webm`/`.mp4` on desktop) and automatically fall back to `tanin-bg.gif` when `navigator.onLine === false`, on `<video>` `error`, or if `<video>` fails to buffer within `2500ms` (covering offline fake-DNS PS4 setups).
  - Added `.gif` static server response test and hybrid/manifest assertions in `tests/static-server.test.ts`.
- Updated `bg-video.js`, `style.css`, and all 10 `*.manifest` files (`# bg-video v5`) for PS4 WebKit compatibility and offline AppCache playback across all hosts including `g2all/`:
  - Forced `tanin-bg.mp4` (`H.264 Main L3.1`) priority on `PlayStation 4` User-Agents and added `XMLHttpRequest -> Blob URL` (`URL.createObjectURL` / `webkitURL`) loading with automatic direct-URL fallback so `<video>` plays from AppCache offline without `206 Partial Content` failures.
  - Deferred async video XHR (`80ms`) to avoid competing with exploit bootstrap scripts on `g2all/` and legacy firmware pages.
  - Replaced unsupported `pointerdown` with `click`/`mousedown`/`touchstart`/`keydown` gesture recovery (keeping listeners active until playback starts) and removed `contain: strict` and initial `opacity: 0` on `#p4jb-bg-video` in `style.css`.
  - Added ES5 syntax/PS4-compat and manifest integrity tests in `tests/static-server.test.ts`.
- Synced upstream `GamerHack/GamerHack.github.io` (`upstream/main` @ `52edf4c`) into `p4jb` via `upstream-main`, preserving all `TANIN` branding and local customizations, and updated `tests/static-server.test.ts` root title assertion to match `TANIN`.
- Optimized background video delivery, decoding, and playback without modifying core exploit files:
  - Re-encoded `public/assets/aistudio/Tanin1080p_b1930797.webm` (2-pass 1080p VP9 CRF 37, GOP 24, stripped unused audio stream: reduced from `2.0 MB` to `1.04 MB`), generated `public/assets/aistudio/tanin-bg.mp4` (`758 KB` 720p H.264 Main `+faststart` fallback for Safari/PS4 WebKit), and generated `public/assets/aistudio/tanin-poster.jpg` (`55 KB` 720p frame-0 poster).
  - Upgraded `bg-video.js` (ES5) with `canPlayType` codec selection, runtime source fallback to poster background, GPU/smooth opacity reveal (`is-ready`), `visibilitychange`/`pagehide` pause-resume, `prefers-reduced-motion` support, PiP/remote-playback suppression, and gesture autoplay retry.
  - Optimized `#p4jb-bg-layer` and `#p4jb-bg-video` in `style.css` with poster fallback background, `translateZ(0)`, `contain: strict`, `user-select: none`, and `0.25s` opacity fade-in.
  - Added `ETag`, `Last-Modified`, conditional `304 Not Modified`, and differentiated `Cache-Control` (`public, max-age=3600` for media/binaries, `no-cache` for HTML/CSS/JS/manifests) in `lib/static-server.ts` with corresponding tests in `tests/static-server.test.ts`.
  - Registered `tanin-bg.mp4` and `tanin-poster.jpg` across all 10 `*.manifest` offline caches and bumped cache version comment to `# bg-video v3`.
- Added `Designed by : Tanin` heading using `.brand-tanin` above the `Special Thanks to:` footer in `g2all/index.html`.
- Renamed the root `GoldHEN Multi FW` button in `index.html` to `5.05 to 14.02 FW`.
- Styled `TANIN` credit in root `index.html` with `.brand-tanin` in `style.css` (crimson-to-cyan gradient, tracking, underline, and glow) and changed `@GamerHack93` link color to `#ffffff`.
- Synced upstream `GamerHack/GamerHack.github.io` (`upstream/main` @ `6017271`) into `p4jb` via `upstream-main` while preserving all local customizations (`bg-video.js`, `style.css` video layer, `index.html` `histlength` fix, static dev server, tests, and `/docs`):
  - Updated GoldHEN across `505/`, `672/`, `672goldhen/`, `900goldhen/`, `900v3/`, and `g2all/` from `v2.4b18.13` to `v2.4b18.14` (`goldhen_2.4b18.14.bin`).
  - Extended `g2all/` auto-host firmware support through `14.02`, updated `g2all/slopkit/` (`chain_lapse.js` for `11.50`–`11.52`, unified `jb.js` for `12.00`–`14.02`), removed obsolete `chain_poops.js` / `jb2.js`, and added `1202.bin`, `1252.bin`, `1304.bin`, and `1402.bin` patches.
  - Updated `tests/static-server.test.ts` and `/docs` to reference `goldhen_2.4b18.14.bin` and firmware `14.02`.

### Removed
- Removed all `Designed by` and `Special Thanks to:` bottom credit `<h1>` headings across all 21 host, cache, and restore HTML pages (along with the unused `.brand-tanin` rule in `style.css`), leaving zero text at the bottom of pages and bumping all 10 `*.manifest` files to `# bg-video v4`.
- Removed the `For Donations (Only in Cryptocurrencies)` button and `#crypto` view from root `index.html` (adjusting footer `margin-top` to `338px` to preserve vertical layout alignment).

### Fixed
- Removed legacy `img.jpg` background image (`style.css`, `bg-video.js` `poster`, all `*.manifest` files, and `img.jpg` file) and switched `html` fallback background to `#0a0c12` (bumping manifests to `# bg-video v2`) so the old controller image no longer flashes before the background video loads.
- Fixed `Uncaught SyntaxError: missing ) after argument list` in root `index.html` line 8 (`history.go(-histlength);`).

### Added
- Added looping full-viewport background video (`public/assets/aistudio/Tanin1080p_b1930797.webm`) across all host pages via `bg-video.js` and `style.css` (`#p4jb-bg-layer`, `#p4jb-bg-video`, `.p4jb-bg-scrim`), registered in all `*.manifest` offline caches, with HTTP `Range` (`206`) and `video/webm` support in `lib/static-server.ts`.
- Added zero-dependency Node.js static HTTP dev/preview server (`server.ts`, `lib/static-server.ts`, `package.json`, and `tests/static-server.test.ts`) serving all PS4 host files on port `3000` with proper `.js`/`.mjs`, `.manifest`, and `.bin`/`.elf` MIME types.
- Created complete project documentation suite following The Vibe Coding Blueprint:
  - Root `AGENTS.md` with AI coding agent rules and mandatory Git/branching constraints.
  - `docs/PRD.md`, `docs/DESIGN_SYSTEM.md`, `docs/UX_FLOWS.md`, `docs/ARCHITECTURE.md`, `docs/TESTING.md`, `docs/ERROR_HANDLING.md`, `docs/ENVIRONMENT.md`, `docs/DEPLOYMENT.md`, `docs/DECISIONS.md`, and `docs/CHANGELOG.md`.
- Configured `upstream-main` branch tracking `upstream/main` (`GamerHack/GamerHack.github.io`) for safe upstream syncs alongside personal `main`.

---

## [Baseline — Upstream Fork]

### Inherited from `GamerHack/GamerHack.github.io`
- Root firmware selector (`index.html`, `style.css`) with crypto donation toggle.
- Multi-firmware auto-detecting GoldHEN host (`g2all/`) supporting PS4 `5.05`, `5.07`, and `7.00`–`14.00` with GoldHEN `v2.4b18.13` and per-family AppCache manifests.
- Dedicated `505/` Host v2.5, `672goldhen/` & `672/` Host v3.0, and `900goldhen/` & `900v3/` Host v3.0 with system utilities, Fan Threshold selector, Linux loaders, Web-Activator, and Game Mods.
- User's Guide restore hosts (`restore/`) for `505`, `672`, `672goldhen`, `900goldhen`, and `900v3`.
