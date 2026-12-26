# Error Handling

> **Baseline Notice:** This document catalogs how the current `p4jb` baseline detects, reports, and recovers from failures across AppCache, UA routing, script loading, and exploit execution.

---

## 1. Error Categories & System Behavior

Because `p4jb` runs purely client-side in the PS4 WebKit browser (where DevTools console is unavailable to end users), errors are surfaced either directly inside DOM status elements (`#msgs`, `#msgs2`) or via `alert()` dialogs (`g2all/700/alert.js`, `g2all/900/alert.js`).

---

## 2. User-Agent & Firmware Validation Errors

### Non-PS4 Browser (`g2all/index.html`)
- **Trigger:** `navigator.userAgent` does not match `/PlayStation 4[ /]([\d.]+)/i`.
- **UI Message:** `"Only for PS4 with Firmware 5.05 and 7.00 to 14.02"` (rendered into `#msgs` on `DOMContentLoaded`).
- **Recovery:** Open the page from a PlayStation 4 browser, or use a dedicated host / spoof UA for desktop testing.

### Unsupported PS4 Firmware (`g2all/index.html`)
- **Trigger:** PS4 UA detected, `applicationCache.status == '0'`, and `fwNum` does not fall into supported ranges (`5.05`/`5.07`, `7.00–8.52`, `9.00–9.60`, `10.00–11.02`, `11.50–14.02`—for example, `6.72` or unlisted minor versions).
- **UI Message:** `Unsupported Firmware: <span style="color: red;"><fwVersion></span>`.
- **Recovery:** Use dedicated `672/` or `672goldhen/` from root `index.html`, or verify firmware support.

### Strict Firmware Guard (`1404/index.html`)
- **Trigger:** `navigator.userAgent` does not parse to exact PS4 firmware `14.04`.
- **UI Message:** `"ONLY PLAYSTATION 4 FIRMWARE 14.04 IS SUPPORTED"` (hides spinner `#spin`, shows `#msg`).
- **Recovery:** Open from a PS4 running firmware `14.04`, or select the matching host from root `index.html`.

### Strict BCD Target Errors (`g2all/700/config.js`, `g2all/900/config.js`)
- **Trigger:** `set_target(value)` receives non-integer, out-of-range (`< 0` or `>= 0x20000`), or invalid BCD firmware format.
- **Behavior:** Throws `TypeError` or `RangeError`, caught by `alert.js` and surfaced via `alert()`.

---

## 3. Offline AppCache Errors

### Cache Installation Failure (`505/cache.html`, `g2all/cache*.html`)
- **Trigger:** `window.applicationCache.onerror` fires (network interruption, 404 on a manifest entry, or server issue).
- **UI Message:** `"Error Installing Cache! - Clear and Re-Open Your Browser ..."`
- **Known Baseline Pitfall:** `g2all/*.manifest` files currently use backslashes (`\`) in paths (e.g., `700\alert.js`). On Linux/GitHub Pages hosts, this can trigger 404 errors during cache download and fire `onerror`.
- **Note on `672goldhen/index.html`:** `applicationCache.onerror` still sets `localStorage.cached672 = "yes"`, which can mask cache failure on subsequent visits until browser data is cleared.
- **Recovery:** Clear PS4 Browser Website Data/Cookies, verify network connection (and manifest paths if self-hosting), and revisit the host online.

### Missing Cached Script (`g2all/index.html`)
- **Trigger:** `script.onerror` (`onScriptError()`) when dynamically loading `505/exploit.js`, `700/alert.js`, `900/alert.js`, `css/main.js`, or `slopkit/*.js`.
- **UI Message:** `"Content not Found! - Clear Browser Data and Re-Install Cache ..."`
- **Recovery:** Clear browser cache/data and reinstall offline cache while online.

---

## 4. Exploit & Runtime Errors

### Unhandled JS / Module Errors (`g2all/700/alert.js`, `g2all/900/alert.js`)
- **Trigger:** Global `error` or `unhandledrejection` events during PSFree/Lapse execution.
- **Behavior:** Displays `alert()` containing error message, `sourceURL`, `line`, `column`, and `stack` because PS4 browser lacks a user-accessible console.

### Exploit Chain Failure (`g2all/css/main.js`, `g2all/slopkit/jb.js`, `g2all/slopkit/chain_lapse.js`)
- **Trigger:** Exception in `doJb()` or Slopkit exploit chain (`hostFail()`).
- **UI Message:** `"Failed to Load! Restart Your Console ..."` styled in `color: yellow`.
- **Recovery:** Reboot the PS4 console (required after memory corruption / failed kernel state) and retry.

### Isolated Higher-FW Exploit Errors (`1404/`, `1405/`)
- **`1404/index.html` (`loaderError`):** If ES module `./js/jb.js` fails to load (incomplete/corrupt AppCache), hides `#spin` and displays `"LOADER ERROR: js/jb.js COULD NOT BE LOADED"`. Recovery: clear browser data and reinstall cache via `1404/cache.html`.
- **`1405/index.html` (`Exlpo` status & retry):** Logs step tags (`X1408S-*`) into `#log` and updates `#hdr-st`. On `X1408S-RETRY` / `X1408S-NOWIN`, resets progress bar to `0%`, displays `Retry...` / status `RETRY`, and tracks attempts in `sessionStorage.x1408s_try`. On `ERR|FAIL|ABORT|MISS|NOMATCH|THREW|MISMATCH`, marks status `FAIL` (red). Recovery: reload or reboot console.
- **`1404/cache.html` & `1405/cache.html`:** On `applicationCache.error` when uncached (`UNCACHED`), displays `"Cache download failed — Check the host connection and reload this page"`; if already cached, falls back to existing cache (`"Using existing cache"`). Supports `?update=1` to force `applicationCache.update()`.

### Pass / Fail Tracking (`672goldhen/index.html`, `672/index.html`)
- **Behavior:** `localStorage.passcount` and `localStorage.failcount` track exploit attempts and display `Pass = X | Fail = Y` in the page header.

### Already Jailbroken Guard (`g2all/css/main.js`)
- **Trigger:** `fn.setuid.invoke(0) !== -1` indicates kernel patches / GoldHEN are already active.
- **UI Message:** `"GoldHEN is Already Loaded ..."` and skips re-running the kernel exploit (prevents double-exploit panic).

---

## 5. Payload Fetch & Network Failures

### Binary Payload Fetch (`XMLHttpRequest` / `fetch`)
- **Baseline Gap:** Legacy XHR loaders (`505/index.html`, `900goldhen/index.html`, `restore/*/index.html`) check `req.readyState == 4` without explicitly checking `req.status === 200` (if `req.response` is empty/HTML 404, executing it could crash the browser).
- **Rule for Future Customizations:** Always validate `req.status === 200 && req.response && req.response.byteLength > 0` before copying payload bytes into executable memory, and surface a clear `#msgs` error on failure.

### Online-Only Links While Offline
- **Affected Actions:** `PS4 Trainer Web` (`http://ps4trainer.com/Trainer/index.html`) and online Game Mods.
- **Expected Behavior:** Browser displays standard offline connection error; offline core payloads remain unaffected.

---

## 6. Retry & Recovery Guidance Matrix

| Symptom | Cause | User Recovery |
| :--- | :--- | :--- |
| `"Error Installing Cache!"` | Network drop or 404 in `.manifest` | Clear PS4 browser data, check internet, retry |
| `"Content not Found!"` | Partial/stale AppCache | Clear PS4 browser data & re-cache online |
| `"Failed to Load! Restart Your Console ..."` | Kernel/WebKit race failure | Fully restart PS4 and retry |
| Browser "There is not enough free system memory" | WebKit heap spray failure | Dismiss/refresh page or restart PS4 |
| `"ONLY PLAYSTATION 4 FIRMWARE 14.04 IS SUPPORTED"` | `1404/` opened on non-14.04 browser | Return to root `/` and pick matching firmware host |
| `"LOADER ERROR: js/jb.js COULD NOT BE LOADED"` | Partial/corrupt `1404/` AppCache | Clear PS4 browser data & re-cache `1404/cache.html` online |
| `1405/` shows `RETRY` or `FAIL` | FontFace/kernel race did not win | Wait for auto-retry, reload, or reboot PS4 |
| Old UI persists after deploying update | PS4 AppCache didn't detect manifest change | Bump `.manifest` content (e.g., version comment) or clear PS4 browser data |
