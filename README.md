# Soarr for Android

Soarr, the manager for your self-hosted media stack, on Android: Sonarr, Radarr, Lidarr, Whisparr, Chaptarr,
Mylar3, Tankarr, NZBGet, SABnzbd, qBittorrent, Transmission, Deluge and rTorrent, Prowlarr, Jackett and
Newznab / Torznab indexers, Bazarr, Seerr, Tautulli and Tracearr, Proxmox and Unraid, and any other web page you
want at hand. Talks only to your own servers (Discover's online lists only when you switch them on).

It is [Soarr](https://github.com/DaDosDude/Soarr) (Sailfish OS) itself: the same pages, the same logic and the same
network core, drawn with Android's Material look. What Soarr can do, this can do: see its README for the full list.

- Library, details, monitoring, interactive search, add, queue, wanted, history, calendar
- Downloads: everything downloading on all your downloaders on one screen
- Discover (optional, off by default): movies and series (TMDB), music (ListenBrainz), books (Open Library), comics
  (ComicVine, your own key), manga (AniList), each added through your own service
- Add a server once and tick what runs on it; an outside address for when you are away (VPN); `.local` names
- Magnet links, `.torrent` and `.nzb` files opened or shared from other apps go to your downloader
- Web interfaces in the browser or inside Soarr
- Backup and restore of all settings in one password-protected file (in Downloads; a Sailfish backup restores here)
- Swipe left to Discover and Downloads, right to go back, as on Sailfish

## Install

The APK from the [releases page](https://github.com/DaDosDude/Soarr-Android/releases) (arm64, Android 9 and later).

## Build

Needs Qt 6.8 for Android, the Android SDK and NDK r26b, JDK 17 and KDAB's OpenSSL libraries for Android. Paths
default to `~/.cache` (see the top of `build-android.sh`):

```sh
python3 -m venv ~/.cache/soarr-android-qt/venv && ~/.cache/soarr-android-qt/venv/bin/pip install aqtinstall
~/.cache/soarr-android-qt/venv/bin/aqt install-qt linux desktop 6.8.3 linux_gcc_64 -O ~/.cache/soarr-android-qt/Qt
~/.cache/soarr-android-qt/venv/bin/aqt install-qt all_os android 6.8.3 android_arm64_v8a -m qtwebview qtimageformats \
    -O ~/.cache/soarr-android-qt/Qt
# SDK: platforms;android-34 build-tools;34.0.0 ndk;26.1.10909125 platform-tools in ~/.cache/soarr-android-sdk
./build-android.sh            # build-android/soarr.apk; "install" also installs it with adb
```

Optional: put a TMDB API key or read access token in `tmdb.key` to build it in (never in git).

## How it is made

- `qml/js`, `qml/pages`, `qml/components`: Soarr's own, copied unchanged by `./sync-from-soarr.sh` (from `../Soarr`);
  `qml-overrides/` replaces a few pages where Android works differently (the restore page uses the file picker)
- `qml/Sailfish/Silica`: Sailfish's Silica components drawn with Material (top bar with ⋮ for the pull-down menu,
  long-press menus, Undo for deletions, swipes); `qml-android/`: Android's WebView for pages inside Soarr
- `src/`: Soarr's C++ core on Qt 6, plus `silica.*` (the native part of the components)
- `android/`: the manifest, the icon, and the Java parts (links from other apps, backups in Downloads)

Tests: `tests/run_page_tests.sh` and `tests/run_api_tests.sh` run Soarr's own page and API tests against this tree.

## License

GPLv3 or later, see [LICENSE](LICENSE). Copyright (C) 2026 DosDude.

This product uses the TMDB API but is not endorsed or certified by TMDB.

Service icons: [dashboard-icons](https://github.com/homarr-labs/dashboard-icons) by Homarr Labs, Apache License 2.0
(see `qml/images/services/LICENSE`); Tankarr's icon is drawn from its own logo
([Tankarr](https://github.com/Renzodef/tankarr), GPL-3.0). Interface icons:
[Material Symbols](https://github.com/google/material-design-icons) by Google, Apache License 2.0 (see
`qml/images/theme/LICENSE`). The APK includes OpenSSL (Apache License 2.0), built by
[KDAB](https://github.com/KDAB/android_openssl). All product names and logos belong to their owners and only
identify the services.
