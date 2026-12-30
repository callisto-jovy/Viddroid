# Viddroid

Viddroid is a desktop application, which allows to stream, download and bookmark tv-shows, movies, and anime.

By itself, Viddroid includes some streaming providers. More can be added with
[custom scripts](docs/scripting.md), which are written in Dart.

As this project could get pretty big, help is always appreciated.

## Platforms

Viddroid supports all major desktop operating systems, with hardware accelerated video playback, thanks
to [media_kit](https://github.com/alexmercerind/media_kit)! Further, Viddroid supports AndroidTV and thereby Chromecast.

| **Platform** | **Support** |
|--------------|-------------|
| Windows      | Ready       | 
| Linux        | Ready       | 
| macOS        | Ready       |
| AndroidTV    | Ready       |

## Features
- No advertisements, whatsoever.
- Bookmark your favorite movies / shows.
- Download and stream your favorite movies and shows.
- Desktop support for all major operating systems (Windows, MacOS, Linux).
- No tracking, no analytics.
- Android TV support.

## Overview

![search idle](.github/search_01.png)
![search](.github/search_02.png)
![tv screen](.github/tv_01.png)
![movie screen](.github/movie_01.png)
![player idle](.github/player_01.png)
![player options](.github/player_02.png)
![player playing](.github/player_03.png)
![player subtitles](.github/player_04.png)
![settings snapshot](.github/settings_01.png)

## Roadmap

- [x] Basic structure
- [x] Providers and extractors
- [x] Functional and beautiful enough UI
- [x] Downloading media
- [x] Setting's structure
- [x] Custom proxies
- [ ] Download progress indicators
- [x] Subtitles
- [ ] Interactive UI
- [ ] Media bookmarking
- [x] Custom providers and extractors, [written in Dart](docs/scripting.md)
- [ ] Detach the providers from the codebase
  and turn them into extensions (e.g. [Cloudstream](https://github.com/recloudstream/cloudstream))
- [ ] Translations
