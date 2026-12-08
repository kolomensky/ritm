<p align="center">
  <img src="assets/ritm-icon.png" width="96" alt="ritm icon">
</p>

<h1 align="center">ritm</h1>

<p align="center">
  An offline iPhone player for people who still own their music.
</p>

<p align="center">
  <img src="docs/screenshots/library.png" width="240" alt="Library grouped by artist">
  <img src="docs/screenshots/album.png" width="240" alt="Album screen with mini player">
  <img src="docs/screenshots/player.png" width="240" alt="Full-screen player">
</p>

## What it is

ritm is a pet project for music lovers with a large local collection: ripped CDs, Bandcamp purchases, FLAC archives collected over the years. Streaming apps do not play those files, and the stock Music app wants a computer and a sync cable.

ritm takes the files you already have, copies them into its own storage on the iPhone and plays them offline. No account, no subscription, no catalog, no network calls.

It is an MVP built in Flutter for iOS. See [Status](#status) for what works and what does not.

## Features

- **Import from Files** — pick many files at once from the iPhone, iCloud Drive or any provider visible in the Files app.
- **Private offline copies** — imported files are copied into the app's own folder, so playback does not depend on the source.
- **Library built from tags** — albums grouped by artist, an artist list, a flat track list and search. Cover art, album and year come from the file metadata.
- **Formats** — the picker accepts MP3, FLAC, ALAC/M4A, AAC and WAV. The player shows the format of the current track.
- **Player** — seek, previous and next, shuffle, repeat, queue, and a mini player that stays visible across tabs.
- **Background audio** — playback continues with the screen locked, with lock-screen controls.
- **Housekeeping** — delete a single track or a whole album; the library header shows how much space the music takes.

## Screenshots

| Library | All tracks | Album |
|:---:|:---:|:---:|
| <img src="docs/screenshots/library.png" width="230" alt="Library"> | <img src="docs/screenshots/tracks.png" width="230" alt="All tracks"> | <img src="docs/screenshots/album.png" width="230" alt="Album"> |
| Albums grouped by artist | Flat list across the collection | Track list, Play and Shuffle |

| Player | Queue | Profile |
|:---:|:---:|:---:|
| <img src="docs/screenshots/player.png" width="230" alt="Player"> | <img src="docs/screenshots/queue.png" width="230" alt="Queue"> | <img src="docs/screenshots/profile.png" width="230" alt="Profile"> |
| Seek, shuffle, repeat, format badge | What plays next | About the app and import from Files |

The screenshots come from the iOS Simulator. The library in them is synthetic: generated test tones with made-up artists and albums.

## Status

| Area | State |
|---|---|
| Import from Files, local library, search | Works |
| Playback, queue, shuffle, repeat | Works |
| Background audio and lock-screen controls | Works in the simulator; needs validation on a physical iPhone |
| Yandex Disk sign-in and downloads | Not implemented. The Disk screen is layout only and is not shown in the app until it works |
| Playlists, favorites, AirPlay output picker | Not implemented |

Playback of each format, Bluetooth and AirPlay still need testing on a real device.

## Build and run

Requirements: macOS with Xcode, and a Flutter SDK that ships Dart 3.3 or newer.

```sh
flutter pub get
flutter analyze
flutter run -d "iPhone 17 Pro"
```

Any installed simulator name works in place of `iPhone 17 Pro`. Running on a physical iPhone needs your own signing team set in `ios/Runner.xcodeproj`.

If Flutter cannot find the iOS SDK, point the active developer directory at Xcode rather than the Command Line Tools:

```sh
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

## Project layout

```
lib/
  main.dart                 audio session and audio handler setup
  app.dart                  shell: tabs, mini player, bottom navigation
  design/                   theme tokens and shared widgets
  features/
    library/                library store, library and album screens
    player/                 audio handler, player screen, mini player
    disk/                   Disk screen (layout only, not shown in the app)
    auth/                   Profile tab (layout only)
design/                     design sources (*.dc.html)
ios/                        iOS runner project
```

Main dependencies: `just_audio` and `audio_service` for playback, `audio_session` for the audio session, `file_picker` for import, `media_metadata` for tags.

## License

The code is released under the [MIT License](LICENSE).

The bundled fonts, Onest and Unbounded, are not covered by it. They are distributed under the SIL Open Font License 1.1.
