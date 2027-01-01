# Motive

Motive is a motion graphics editor for Android, iOS, Mac, Windows and Linux. It
opens Alight Motion projects (XML and `.amproj`), edits them on the same kind of
timeline, and saves them in a form Alight Motion can open again.

Motive is an independent project. It is not made, endorsed or supported by
Alight Creative, the makers of Alight Motion.

It is at version 0.2.0. Expect bugs, and keep a backup of projects you care
about (Settings > Backup & Restore).

## What it does

- Imports projects from a file or a share link, and edits their layers,
  keyframes, effects, text, shapes and sound.
- Exports MP4 (H.264 or H.265), GIF, an image sequence, a single PNG frame,
  XML and `.amproj` packages.
- Keeps earlier versions of each project, and backs up all of them to one ZIP.
- Has a home screen in English or Indonesian. The editor is in English.

## Install

Download the file for your device from
[Releases](https://github.com/coflyn/Motive/releases) and follow
[guide.md](guide.md). It covers Android, iPhone, Mac, Windows and Linux. The
iPhone app is unsigned, so you sign it yourself while sideloading it.

At launch Motive asks GitHub whether there is a newer release. It never
installs anything by itself.

## Known limits

- The Mac app cannot read WebM video.
- The Windows app cannot read 10-bit video. H.265 export there needs a
  graphics card or an installed extension that encodes it.
- The Linux app needs FFmpeg 5.1 or newer installed.
- The iOS app has only been tested in the Simulator, not on a real iPhone.

## Where projects are kept

On Mac, Windows and Linux they are in `Documents/Motive`. On a phone they are
inside the app, so uninstalling it deletes them. Back them up first.

## Build

The UI is Flutter (`app/`). The project format is in `core/` and the renderer
in `render/`, both in Rust. The build scripts are in `tools/`, each with its
requirements at the top. They need Alight Motion's effect and shape files,
which are not in this repository.

[CONTRIBUTING.md](CONTRIBUTING.md) explains how to set it up, report a bug or
send a change.

## Release

Pushing a version tag such as `v0.2.0` makes GitHub Actions build the APK, the
unsigned IPA, the Mac DMG, the Windows installer and the Linux archive, and
publish them as a release. The steps before tagging are at the top of
[release.yml](.github/workflows/release.yml).

## License

Copyright (C) 2026 coflyn. Motive's code is under the
[GNU General Public License, version 3](LICENSE). You may use, change and share
it. If you share a changed version, share its source code under the same license.

Alight Motion's effect and shape files are not part of this repository, and this
license does not cover them.
