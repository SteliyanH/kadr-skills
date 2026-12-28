# Changelog

The skill's version is the kadr release it was checked against.

## [1.6.1] - 2026-12-28

### Changed

- Checked against kadr 1.6.1, which fixes `.vignette()` (it blacked out the frame)
  and the edges of `.gaussianBlur()`. Use 1.6.1 or later with the Cookbook's
  recipes.

## [1.6.0] - 2026-12-26

### Changed

- Checked against kadr 1.6.0. The references are copied from it, including the
  Cookbook's new recipes.
- New sections: "Split screens and layout" (`Split`, `Grid`, regions, fitting,
  shape masks and blend modes), "SwiftUI views in the video" (`ViewClip`,
  `ViewOverlay`) and "Other outputs" (audio, GIF and animated PNG, frames, and
  a transparent background), each with an example the checks compile.
- Timing a clip: the speed-ramp presets, `freeze(at:for:)`, `kenBurns()` and
  `Slideshow`.
- An `ImageClip` or `VideoClip` can show whole with `.fit(background:)`.

## [1.5.0] - 2026-12-10

### Changed

- Checked against kadr 1.5.0. The references are copied from it, including
  the new article "Video Effects".
- A new section, "Drawing your own frames": write a `VideoEffect` (or a
  `RenderableClip`, `OverlayRenderable` or `TransitionEffect`) instead of a
  custom `AVVideoCompositing`, with a short example that the checks compile.
- Loudness is measured and levelled with kadr itself (`Loudness.measure(url:)`,
  `AudioTrack.normalized(from:to:)`); kadr-audio is for the music library and
  voiceover.
- `diagnose()`'s examples: a clip or overlay kadr can't draw, no longer a
  compositor that won't run (kadr 1.5 runs it on every composition).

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
