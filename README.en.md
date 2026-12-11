[简体中文](README.md) | **English**

# Strawberry Music Player — Community Build (Windows)

> **⚠️ This is an unofficial community build. It is not affiliated with the
> Strawberry project or its author Jonas Kvinge.**
> Upstream: <https://github.com/strawberrymusicplayer/strawberry> · Website: <https://www.strawberrymusicplayer.org/>

> **🤖 Building, troubleshooting and documentation for this project were
> assisted by AI**, specifically **MiMo** (Xiaomi LLM Core Team) and
> **DeepSeek Harness** (the agent runtime). A human made the requests, reviewed
> the results and took the final decisions. See [Credits & disclosure](#credits--disclosure).

Strawberry is an open source music player and collection organiser aimed at
music collectors and audiophiles, written in C++ / Qt 6 / GStreamer and
licensed under GPL-3.0-or-later.

This repository provides a Windows build of version 1.2.31 compiled from the
upstream source tarball, together with a number of local improvements (see
[Changes over upstream](#changes-over-upstream)).

---

## Downloads

| File | Description |
|---|---|
| `StrawberrySetup-1.2.31-win64.exe` | **Installer** — installs to the user profile, creates Start menu and Desktop shortcuts and an uninstaller. **No administrator rights required.** |
| `Strawberry-1.2.31-win64-portable.zip` | **Portable** — extract and run, makes no changes to the system |

Both packages include the full runtime (Qt 6, GStreamer and the decoder
plugins), the Simplified Chinese translation, and bundled fonts.

## Changelog

### build 4 (2026-12-11)

- **Plugin interface v2.** `StrawberryPluginHost` gained 14 virtual functions,
  all **appended after** the existing ones: transport control
  (`PlayPause/Play/Pause/Stop/Next/Previous`), volume and mute
  (`Volume/SetVolume/IsMuted/SetMuted`), and current-playlist access
  (`QueueCount/QueueCurrentIndex/QueueItemAt/PlayQueueIndex`). `api_version()`
  returns `2`. Nothing existing moved, so **plugins built for build 3 keep
  working unchanged**, the lyrics plugin included. See the [plugin
  section](#plugins) for the ABI promises.
- **`DataDirectory()` fixed.** It returned a path under `AppData\Roaming`, but
  the application keeps its database, cover art and caches under
  `AppData\LocalLow`. A plugin that followed the documentation wrote into a
  directory nothing else reads. It now returns the directory the application
  actually uses.
- **The source patch was broken, now fixed.** `patches/
  strawberry-1.2.31-community.patch` had CRLF endings while every file it
  patches uses LF, so `git apply` failed on all 24 files — meaning **nobody
  could rebuild from source the way the README describes** before build 4. It
  is now stored with LF, and verified by applying it to a clean 1.2.31 tree:
  all 24 files reproduce byte-for-byte.
- **Plugin development moved to its own repository:**
  <https://github.com/DannyParticle/strawberry-plugin-sdk> — interface header,
  example plugin, build template.

### build 3 (2026-12-10)

- **HTTPS streaming and radio fixed (the important one).** Every HTTPS stream
  failed with `Internal data stream error / streaming stopped, reason error
  (-5)` because the GIO TLS trust store could not be loaded. The packages now
  ship the GIO TLS modules, the GnuTLS runtime, the p11-kit trust module, a CA
  bundle and compiled GSettings schemas, and the engine points at them.
  Previously only plain-HTTP radio worked.
- **Full GStreamer plugin set.** The complete gst-plugins-bad bundle is
  included (`faac`/`fdkaac` excepted), so MPEG-TS demuxing, HLS, DASH and
  Smooth Streaming work.
- **Volume persistence tightened again:** values the engine reports for its own
  reasons are no longer saved as if the user had chosen them.
- The lyrics plugin host moved out of this repository and is distributed
  separately.

### build 2 (2026-12-10)

- **Fixed radio streams that would not play**: added AAC decoding
  (`libgstfaad`, based on faad2) and streaming protocol support (HLS / DASH /
  Smooth Streaming). These plugins were missing, so a large number of AAC and
  `.m3u8` stations could not be decoded. All additions are
  GPL-2.0-or-later / LGPL-2.1-or-later and therefore GPLv3-compatible;
  `fdk-aac` and `faac` are still excluded (incompatible licences)
- **Fixed persistence of volume and similar settings**: the engine reports
  volume changes for its own reasons (pipeline creation, fades, audio device
  switches) and the old logic persisted those **transient** values as if they
  were user settings, which made the volume come back at an odd low value on
  every launch. Now only a change the user actually made is stored
- **The executables are now self-signed** with a self-signed code signing
  certificate (`CN=Strawberry Community Build`), which reduces SmartScreen's
  unknown-publisher prompt. The certificate is **not publicly trusted**; to
  remove the prompt entirely, import `strawberry-community.cer` into
  "Trusted Root Certification Authorities" and "Trusted Publishers"

### build 1 (2026-12-08)

First public build.

---


---

## ⚠️ Notes (please read)

### 1. Self-signed certificate — SmartScreen will still warn

The executables **are code-signed**, with a self-signed certificate
(`CN=Strawberry Community Build`). A self-signed certificate is **not publicly
trusted**, so on a machine that has never imported it, Windows Defender
SmartScreen still shows "Windows protected your PC"; choose **Run anyway**.

To remove the prompt entirely, import `strawberry-community.cer` from the
repository root into **both** Trusted Root Certification Authorities and
Trusted Publishers:

```powershell
certutil -addstore -user -f Root               strawberry-community.cer
certutil -addstore -user -f TrustedPublisher   strawberry-community.cer
```

Alternatively you can turn off "Check apps and files" in Windows Security —
**at the cost of Windows no longer warning about other unknown software, so
weigh that yourself**.

### 2. This is a self-built version — judge the risk yourself

- The whole build is reproducible (see [Build instructions](#build-instructions));
  the source comes from the upstream official release tarball
- **Please audit the source yourself before using it** — do not blindly trust
  third-party binaries
- The upstream website likewise warns that Strawberry should only be obtained
  from official channels

### 3. Privacy and data

**The program directory contains no user data whatsoever** — this was verified
file by file: the packaged archives contain no `.db` / `.ini` / `.log` /
credential / token files.

At runtime Strawberry creates the following data **on the system** (the installer
deliberately leaves it in place on uninstall, so as not to delete your music
library):

| Location | Contents | How to remove completely |
|---|---|---|
| `HKCU\Software\strawberry\Strawberry` | All settings; if you signed in to streaming services, **account tokens / session keys** | Delete the registry key |
| `%LOCALAPPDATA%\strawberry\` | Collection database, playlists | Delete the directory |
| `%LOCALAPPDATA%\Temp\strawberry\` | Network cache (album art, lyrics) | Delete the directory |

**If you redistribute these packages**, confirm that none of the three is inside
your archive. Both packages in this repository are confirmed clean.

### 4. Upstream API credentials are compiled in

The upstream source tarball `strawberry-1.2.31.tar.xz` ships
`src/apicredentials.h`, containing API credentials for Last.fm / Spotify /
Tidal / Genius / Discogs / Musixmatch and others, plus a **plaintext**
`API_CREDENTIALS_ENCRYPTION_KEY` that decrypts the rest.

- Upstream distributes this so the online services work out of the box;
  **every official binary contains the same**
- **This repository gitignores `apicredentials.h`**, so the plaintext key is
  never committed
- The compiled `strawberry.exe` does contain these values — that is true of
  every Strawberry build and cannot be avoided without breaking the online
  services. Nothing belonging to the *user* is included.
- If you publish source yourself, exclude that file too

### 5. Bundled fonts and their licences

The portable and installer builds ship these fonts under `fonts\`, used by
**Strawberry only** — they are never installed into the Windows font folder:

| Font | Licence | Source |
|---|---|---|
| LXGW WenKai (霞鹜文楷) | [SIL OFL 1.1](https://github.com/lxgw/LxgwWenKai/blob/main/LICENSE) | lxgw/LxgwWenKai v1.530 |
| MiSans | [MiSans Font Licence](https://hyperos.mi.com/font/) (Xiaomi, free for commercial use) | GitHub mirror |
| HarmonyOS Sans SC | [HarmonyOS Sans free font licence](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/harmonyos-sans-font) (Huawei) | GitHub mirror |
| Ubuntu / Ubuntu Mono | [Ubuntu Font Licence 1.0](https://ubuntu.com/legal/font-licence) | google/fonts |

MiSans and HarmonyOS Sans are only distributed through interactive download
pages, so third-party mirrors are used here. **The fonts remain the property of
their original owners.** If you care about provenance, download from the
official sites and replace the files under `fonts\`.

### 6. Feature differences from the official build

- **Not enabled**: MTP device sync, iPod classic support, QtSparkle auto-update
- **Auto-update does not work**: the upstream update feed points at a Patreon
  sponsorship page, so even the official build's "Check for updates" cannot
  download anything. Updating this build requires recompiling
- Streaming services (Tidal / Spotify / Qobuz / Subsonic / Plex / Jellyfin)
  work normally

---

## Changes over upstream

The following modifications were made to the upstream 1.2.31 source. Declared
here as required by GPL-3.0 §5a. The full diff is in `patches/`.

| Change | Reason |
|---|---|
| `dist/windows/app.manifest` + `windres.rc.in` | **Added an application manifest** (PerMonitorV2 DPI awareness, Common Controls v6, UTF-8 code page, long paths). Without it Windows bitmap-stretches the window at scale factors above 100%, which makes the **UI blurry** and breaks the taskbar icon |
| `src/main.cpp` | The single-instance check no longer silently refuses to start. Previously, when it detected "another instance" but could not reach it, it just returned — so **clicking the icon did nothing** |
| `src/core/fontsettings.*` (new) | Font setting reading and application |
| `src/settings/appearancesettingspage.*` | New "Fonts" settings group: global / playlist / collection, each with separate Latin and CJK faces plus size, with live preview |
| `src/constants/appearancesettings.h` | New font settings keys |
| `src/main.cpp` / `playlistview.cpp` / `collectionview.cpp` | Apply the corresponding fonts at startup |
| `data/style/strawberry.css` | Fixed a malformed resource URL and an invalid `background-repeat` value, restoring the **strawberry background image** |
| `src/constants/mainwindowsettings.h` | Sponsor message no longer shown by default |
| `src/plugins/*` (new) | **Plugin system**: interface, loader and plugin manager dialog |

Fonts use Qt's `QFont::setFamilies()` fallback chain so **Latin and CJK can use
different faces**, and the **weight is never touched** — a regular face is not
synthesised into a fake bold.

---

## Usage

### Fonts

Settings → Appearance → Fonts:

- Each row is **[enabled] [Latin font] [CJK font] [size]**; unticked means
  "follow the system default"
- Live preview while adjusting; takes effect on save (including open lists),
  no restart needed
- Latin and CJK are matched per character; the weight stays as it is

### Plugins

Drop a plugin DLL into the `plugins\` directory and restart Strawberry. Menu
"Plugins → Plugin manager" shows what was loaded.

#### Plugin development

Headers, a minimal example project and the CMake template live in a separate
repository:

**<https://github.com/DannyParticle/strawberry-plugin-sdk>**

`StrawberryPluginHost` is the **stable boundary** between a plugin and the
application:

| Method | Purpose |
|---|---|
| `main_window()` | Main window pointer |
| `CurrentTrack()` / `PositionMs()` / `IsPlaying()` | Read playback state |
| `SeekToMs()` | Seek the player |
| `AddMenu(title)` | Add a custom menu to the menu bar |
| `AddDockWidget(...)` / `RemoveDockWidget(...)` | Add/remove dock widgets (the main carrier for plugin UI) |
| `DataDirectory()` / `ApplicationDirectory()` | Data / application directory |

#### ABI stability promise

Plugins keep working across versions because of these rules:

1. **The interface only grows** — virtual functions in `strawberryplugin.h` are
   **never removed, reordered or re-signed**; new capabilities are appended at
   the end
2. **The IID is versioned** — the `1.0` in
   `org.strawberrymusicplayer.StrawberryPlugin/1.0` is the interface version.
   Only a breaking change bumps it to `/2.0`, at which point old plugins are
   reported as incompatible instead of crashing
3. **Plugins do not link against the application** — they only see the abstract
   interface; host capabilities are injected at runtime through
   `StrawberryPluginHost`
4. **Use `Application*` sparingly** — it exposes internal types and is the part
   most likely to change with upstream. **Prefer `StrawberryPluginHost`**, which
   exists for exactly this purpose

> ⚠️ **Historical note**: builds 1 and 2 used `Initialize(Application*)`; build 3
> onwards uses `Initialize(Application*, StrawberryPluginHost*)`. Under the x64
> calling convention old plugins still load (the extra argument is ignored) but
> they **do not receive the host**, so `AddMenu` / `AddDockWidget` are
> unavailable. Rebuild plugins that were compiled against the old header.

#### Building a plugin

```bash
cmake -S . -B build -G Ninja \
      -DCMAKE_PREFIX_PATH="<Qt6 CMake dir>" \
      -DSTRAWBERRY_PLUGIN_SDK="<SDK include dir>"
cmake --build build
```

The resulting `myplugin.dll` goes into the `plugins\` directory.

> A plugin's Qt version, compiler and CRT must match the application, otherwise
> it fails to load. The current build is **Qt 6.12.1 + MinGW-w64 GCC 16.2
> (UCRT64)**.

New features can be added as plugins without recompiling Strawberry itself.

**Design points**: a plugin that fails to load is only logged and never blocks
startup; a missing `plugins\` directory is not an error.

---

## Build instructions

Environment: Windows x64, MSYS2 UCRT64 toolchain (gcc 16.2 / Qt 6.12 /
GStreamer 1.28).

**Two environment constraints you must respect**, otherwise compilation and
linking fail:

1. **The toolchain and the build tree must live on a pure ASCII path** —
   MinGW's `as.exe` / `ld.exe` cannot handle non-ASCII paths (they turn the
   characters into `?????`)
2. **The build process must be able to write into the working area** — if
   building in a restricted sandbox, use `subst` to map the working area to a
   drive letter

```
# Dependencies (MSYS2 UCRT64)
pacman -S mingw-w64-ucrt-x86_64-toolchain \
          mingw-w64-ucrt-x86_64-qt6-base mingw-w64-ucrt-x86_64-qt6-tools \
          mingw-w64-ucrt-x86_64-gstreamer mingw-w64-ucrt-x86_64-gst-plugins-base \
          mingw-w64-ucrt-x86_64-gst-plugins-good mingw-w64-ucrt-x86_64-gst-plugins-ugly \
          mingw-w64-ucrt-x86_64-taglib mingw-w64-ucrt-x86_64-sqlite3 \
          mingw-w64-ucrt-x86_64-uchardet mingw-w64-ucrt-x86_64-chromaprint \
          mingw-w64-ucrt-x86_64-icu mingw-w64-ucrt-x86_64-openssl \
          mingw-w64-ucrt-x86_64-boost mingw-w64-ucrt-x86_64-fftw \
          mingw-w64-ucrt-x86_64-libebur128 mingw-w64-ucrt-x86_64-kdsingleapplication \
          mingw-w64-ucrt-x86_64-sparsehash mingw-w64-ucrt-x86_64-libcdio

# getopt_long on Windows needs the wide-character flavour (mingw-w64's narrow
# one is not compatible); use nanoporetech/getopt-win32 (LGPL-3.0) built as
# libgetopt.dll

cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
      -Dgetopt_DIR=<dir with the getopt CMake config> \
      -DENABLE_MTP=OFF -DENABLE_GPOD=OFF -DENABLE_QTSPARKLE=OFF
cmake --build build --parallel
```

Packaging scripts are in `scripts/`: `deploy.ps1` (assembles the runtime),
`strawberry-installer.nsi` (the NSIS installer script).

---

## Licence

Strawberry is licensed under **GPL-3.0-or-later**; see `LICENSE`.

**Redistribution obligations** (GPLv3 §6): if you distribute binaries from
this build you must also provide the corresponding complete source — that is
the upstream 1.2.31 source, this repository's changes and the build scripts.
Uploading only the executable without source is a violation.

The licence list for dependencies is in `LICENSES.md`. Note in particular:

- **`a52dec` is GPL-2.0-only, which is incompatible with GPL-3.0** — it
  provides AC3 decoding (`libgsta52dec.dll`). That plugin is deliberately
  excluded from the packages in this repository
- `libx264` is marked `custom` (GPL-2+ / commercial dual licence); verify its
  terms yourself before redistributing publicly

**Trademarks**: the GPL does not grant trademark rights. If you use the
"Strawberry" name and icon, make it clear this is an **unofficial community
build** so nobody mistakes it for an official product.

---

## Credits & disclosure

### AI assistance

The following parts of this project were produced with AI assistance and are
declared here for transparency:

| Area | What was done |
|---|---|
| Build environment and debugging | Setting up the MSYS2 toolchain on Windows, diagnosing hard-link, path-encoding and sandbox problems |
| Feature work | Font settings (separate Latin and CJK faces), plugin system, startup fix, stylesheet fix |
| Privacy and compliance review | Credential leak scanning, licence compatibility checks, privacy residue checks |
| Documentation | README, LICENSES, build notes, patch curation |

**AI tools used**:

- **MiMo** — the large language model from Xiaomi's LLM Core Team, doing most
  of the code writing and analysis
- **DeepSeek Harness** — the agent runtime, providing tool calls, task
  orchestration and file operations

**Done by a human**: making the requests, choosing between options, reviewing
the results and taking the final decisions.

> Disclosure: AI-generated content may contain errors. **Review the source and
> documentation yourself before use**; no warranty is given for AI-generated
> content. This statement is here both for transparency and so that users know
> how the artefact was produced and can judge it accordingly.

### Thanks

- [Strawberry Music Player](https://github.com/strawberrymusicplayer/strawberry)
  and its author Jonas Kvinge — the upstream software built here,
  GPL-3.0-or-later
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) — SIL OFL 1.1
- [Ubuntu Font](https://github.com/google/fonts) — Ubuntu Font Licence 1.0
- MiSans (Xiaomi) and HarmonyOS Sans (Huawei) — their respective free font
  licences
- [getopt-win32](https://github.com/nanoporetech/getopt-win32) — LGPL-3.0,
  wide-character getopt for Windows
- NSIS, MSYS2, Qt, GStreamer and the wider open source ecosystem
