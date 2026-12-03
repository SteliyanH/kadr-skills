# Changelog

The skill's version is the kadr release it was checked against.

## [1.4.0] - 2026-12-03

### Changed

- Checked against kadr 1.4.0. The references are copied from it, including
  the new article "Checking a Composition Before Export".
- The skill runs `video.diagnose()` before exporting and fixes what it
  reports, then checks the exported file as before.
- A new rule: an `ImageClip` fills the frame, and `.background(color)` shows
  the whole image (kadr 1.3.2).

## [1.3.1] - 2026-12-01

### Changed

- Checked against kadr 1.3.1. The references are copied from it, and the
  skill now says a slide shortens the video as a dissolve does.

## [1.3.0] - 2026-12-01

### Added

- The `kadr` Agent Skill, checked against kadr 1.3.0: building a video, the
  presets, the rules that are easy to get wrong, and checking an exported file
  by reading it back and saving frames.
- kadr's articles as references, copied from the 1.3.0 release.
- A Claude Code plugin and marketplace, and a Cursor rule generated from the
  skill.
