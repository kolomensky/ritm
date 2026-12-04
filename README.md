# MusicONE for iOS

MusicONE is a Flutter music player for iPhone. This MVP imports audio selected by the user from the iOS Files picker and copies it into the app's private storage for offline playback. It does not connect to a cloud account.

## Included

- Dark local music library with multi-file import from Files and iCloud Drive.
- Private offline copies, local playback, and delete action.
- Background audio and lock-screen playback controls via `audio_service` and `just_audio`.
- File picker filters for MP3, FLAC, ALAC/M4A, AAC, and WAV.

## Run on the iOS Simulator

The iOS project is in `ios/`. In this workspace, Flutter is installed at `/Users/kolomensky/Documents/Codex/2026-12-03/flutter-sdk/flutter` and Xcode is at `/Applications/Xcode.app`.

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
export PUB_CACHE="$PWD/work/pub-cache"
export PATH="$PWD/work/bin:/Users/kolomensky/Documents/Codex/2026-12-03/flutter-sdk/flutter/bin:$PATH"
flutter pub get
flutter analyze
flutter run -d "iPhone 17 Pro"
```

`work/bin/xcrun` ensures Flutter's isolated native build hook uses the installed Xcode SDK while this Mac's active `xcode-select` still points to Command Line Tools. The iOS `audio` background mode is enabled in `ios/Runner/Info.plist`.

## Screens

Design sources live in `design/` (`*.dc.html`); tokens are in `lib/design/ritm_theme.dart`.

- Library: albums by artist, artists, all tracks, search.
- Album: track list, play, shuffle, delete track or album.
- Player: seek, previous/next, shuffle, repeat, queue.
- Disk and Profile: layout only. Yandex Disk sign-in and downloads are the next stage; both screens offer import from Files meanwhile.

## Known gaps

Yandex Disk integration, playlists, favorites and AirPlay output picker are not implemented yet. MP3, FLAC, and ALAC are accepted by the picker, but playback of each format, background behavior, Bluetooth, and AirPlay still need validation on a physical iPhone.
