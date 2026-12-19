# Changelog

All notable changes to TeAr. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/).

To release: rename `[Unreleased]` to `[X.Y.Z] - YYYY-MM-DD`, start a new empty
`[Unreleased]` above it, commit, then tag `vX.Y.Z`. The version comes from the
tag alone (`cmake/Version.cmake`), and is the one stamped into saved states
and presets. The release workflow publishes that section as the release
notes, and stops before building if the tag has no section here
(`.github/changelog-notes.sh`).

## [Unreleased]

## [0.6.2] - 2026-12-19

### Added

- **GUI size.** A gear in the top bar opens the settings: the size of the
  window and everything in it, 50 to 200 % in steps of 10. Saved for every
  instance; open windows follow at once.
- **Makefile** (Linux). `make` builds the plugin in Release; `make install`
  also copies it in: VST3 to `~/.vst3`, CLAP to `~/.clap`. `make uninstall`
  removes it.

## [0.6.1] - 2026-12-11

### Fixed

- The Linux x86_64 build is made on Ubuntu 24.04 again, as the arm64 one
  already was: built on GitHub's newest Ubuntu, it asked for glibc 2.43 and did
  not load on older systems. It now runs with glibc 2.39 or later
  (Ubuntu 24.04, Debian 13 and later).

## [0.6.0] - 2026-11-28

### Added

- **MPE output**: an **MPE** switch in the header, off by default. On, each
  note goes out on a channel of its own (2 to 16, the MPE lower zone) with its
  own pitch bend, and TeAr announces the zone (pitch bend range ±48
  semitones) before its first note and at each transport start. The synth
  must be in MPE mode; the arpeggiators' **Ch** boxes then do nothing. Fifteen
  notes sound at once; a sixteenth shares the channel of the oldest. MPE
  belongs to your setup, not to a pattern: a preset never switches it, and it
  is saved with the project.
- **Links** in the pattern language (syntax version 3), between two steps:
  `3~5` glides from 3 to 5 in one note, `3^5` is a legato (one attack, the
  pitch jumps to 5 on its step). The glide starts at the step written just
  before the sign (`3___~__4`), chords glide voice by voice
  (`{135}~{246}`), and a rest between the two cancels the link. Links play
  with MPE on; with MPE off they are ignored (`3~5` plays as `3 5`).
- The language reference (PDF) documents links and MPE.
- The window shows the exact build: `0.6.0` on a release, `0.6.0-3-gabc1234`
  for a build made three commits after it.

### Changed

- Chord-tone brackets `< … >` (syntax 3, shared with Otomatotamoto) are
  accepted and play the host chord's notes as without them: TeAr has no chord
  tones of its own to give them. They used to be an error (unknown
  character); unbalanced or nested brackets still are.
- A long version (a development build's `0.6.0-3-gabc1234`) is no longer cut
  in the top bar.
- A link sign with no step before it (`~3`), after a prefix, or two in a row
  is now an error; 0.5.0 ignored the prefix form `~3`. A sign at the very end
  of a pattern is ignored, with a warning. In syntax 2, `~` and `^` are still
  skipped as before.
- The version comes from the git tag only (`cmake/Version.cmake`), no longer
  from `project()` in `CMakeLists.txt`; the release workflow checks that what
  it built matches the tag.
- macOS builds run on GitHub's `macos-15` runners (`macos-14` is no longer
  offered); still universal, still for macOS 10.13 and later.

## [0.5.0] - 2026-10-30

Releases up to 0.5.0 predate this file: their notes are on the
[releases page](https://github.com/odoare/TeAr/releases).

[Unreleased]: https://github.com/odoare/TeAr/compare/v0.6.2...HEAD
[0.6.2]: https://github.com/odoare/TeAr/compare/v0.6.1...v0.6.2
[0.6.1]: https://github.com/odoare/TeAr/compare/v0.6.0...v0.6.1
[0.6.0]: https://github.com/odoare/TeAr/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/odoare/TeAr/releases/tag/v0.5.0
