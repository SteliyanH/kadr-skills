---
name: kadr
description: Write Swift that composes, edits and exports video with kadr, the declarative video library for iOS 17, macOS 14, tvOS 17 and visionOS 1. Use when code imports Kadr or a project depends on github.com/SteliyanH/kadr, and when asked for video work in a Swift app such as merging or trimming clips, transitions, music, text or logo overlays, captions, slow motion, filters and LUTs, slideshows, picture-in-picture, a video editor screen, or exporting an MP4.
---

# kadr

kadr describes a video as a value, the way SwiftUI describes a view, and
renders it with AVFoundation. These notes are for kadr 1.5; nothing public
breaks within 1.x.

<!-- check: name=overview -->
```swift
import Kadr

let file = try await Video {
    VideoClip(url: clipURL).trimmed(to: 0...4)
    Transition.dissolve(duration: 0.5)
    ImageClip(photo, duration: 3)
}
.overlay(TextOverlay("Hello", style: TextStyle(fontSize: 96, weight: .bold)).position(.bottom))
.audio(url: musicURL)
.preset(.cinema)          // 1920×1080, 24 fps
.export(to: outputURL)
```

## Setting up

If the project doesn't use kadr yet, say so and ask before adding a
dependency. To add it, in Xcode choose File › Add Package Dependencies with
`https://github.com/SteliyanH/kadr.git`, or in `Package.swift`:

<!-- check: skip -->
```swift
.package(url: "https://github.com/SteliyanH/kadr.git", from: "1.5.0"),
// and in the target: .product(name: "Kadr", package: "kadr")
```

kadr needs Xcode 26 (Swift 6.2) and has no other dependencies. Companion
packages, only when the task needs them:
[kadr-ui](https://github.com/SteliyanH/kadr-ui) (SwiftUI preview, timeline and
editor views), [kadr-photos](https://github.com/SteliyanH/kadr-photos) (Photos
library clips and picker), [kadr-captions](https://github.com/SteliyanH/kadr-captions)
(SRT and WebVTT files, burned-in captions),
[kadr-audio](https://github.com/SteliyanH/kadr-audio) (music library,
voiceover) and
[kadr-persistence](https://github.com/SteliyanH/kadr-persistence) (save and
open compositions).

## Decide the output shape first

Without `.preset(_:)`, a video exports **vertical**, 1080×1920. Every clip is
scaled to fill the frame and centred, so a landscape clip in a vertical video
loses its sides. Pick the preset from where the video is going:

| Preset | Size | Frame rate | Codec |
|---|---|---|---|
| `.auto` (default), `.tiktok` | 1080×1920 | 30 | H.264 |
| `.reelsAndShorts` | 1080×1920 | 30 | HEVC |
| `.square` | 1080×1080 | 30 | H.264 |
| `.cinema` | 1920×1080 | 24 | H.264 |
| `.custom(width:height:frameRate:codec:)` | any | any whole number | `.h264` or `.hevc` |

## How a video is put together

- **Clips play in order.** `VideoClip(url:)` for a file, `ImageClip(image,
  duration:)` for a still. Modifiers: `.trimmed(to: 2...8)`, `.speed(0.5)`,
  `.reversed()`, `.muted()`, `.withAudio(url)`, `.filter(...)`,
  `.transform(...)`.
- **A `Transition` goes between two clips:** `.dissolve(duration:)`,
  `.fade(duration:)` or `.slide(direction: .fromLeft, duration:)`. A dissolve
  overlaps its clips, so the video gets shorter by its length; so does a slide,
  and a fade does not. `Video.duration` counts it that way.
- **`.at(time:)` puts a clip on a layer above**, starting at that time, instead
  of after the previous clip. Use it for picture-in-picture and green screen.
- **Overlays go on the whole video:** `.overlay(TextOverlay(...))` and
  `ImageOverlay(image)`, placed with `.position(.normalized(x:y:))` (from the
  top-left, 0...1), and timed with `.visible(during: 1...4)`.
- **Sound:** `.audio(url:)`, or `.audio { AudioTrack(url:).volume(0.6).fadeOut(2).ducking(0.25) }`.
- **Output:** `.preset(_:)`, `.quality(.fileSize(bytes:))`, `.captions([...])`.
- **Then use it:** `makePlayerItem()` to preview without writing a file,
  `export(to:)` for the file, `exporter(to:)` for progress and cancelling,
  `thumbnail(at:)` for a still.

A `Video` is a value: build it in a function or computed property from your
model, and nothing is read or rendered until you preview or export it.

Loudness is in kadr itself: `try await Loudness.measure(url:)` reads a
file's integrated loudness, and `AudioTrack(url:).normalized(from: measurement,
to: .social)` levels it to a target (`.social` is −14 LUFS; also `.podcast`,
`.broadcast`, `.custom(lufs)`).

## Drawing your own frames

When a built-in filter, transition or overlay won't do, write the drawing
yourself instead of a custom `AVVideoCompositing`. Each runs per frame in
kadr's compositor, on Core Image:

<!-- check: top-level -->
```swift
import CoreImage

struct Warm: VideoEffect, VideoEffectRenderer {
    func render(_ image: CIImage, context: EffectContext) -> CIImage {
        image.applyingFilter("CITemperatureAndTint", parameters: [
            "inputNeutral": CIVector(x: 6500, y: 0),
            "inputTargetNeutral": CIVector(x: 5000, y: 0),
        ])
    }
}
```

- **`VideoEffect`** changes frames: `.effect(Warm())` on a `VideoClip`,
  `ImageClip` or `TitleSequence`, on a `Track` (its clips together), or on the
  `Video` (every clip composited, before overlays). Slow setup, such as loading
  a model, goes in `prepare(for:in:)`, which runs once.
- **`RenderableClip`** is a clip whose frames come from code,
  **`OverlayRenderable`** an overlay drawn by code, and **`TransitionEffect`**,
  used through `EffectTransition`, a transition drawn by code.
- A clip or overlay type kadr can't draw throws on export, and `diagnose()`
  reports it first.

More in [Video Effects](references/video-effects.md).

## Rules that are easy to get wrong

- **`Transform` arguments go in declaration order:**
  `Transform(center:rotation:scale:anchor:)`, each optional.
  `Transform(scale: 0.5, center: …)` does not compile.
- **Keyframe times are clip-relative.** `.at(0.0, …)` in a keyframe is the
  clip's first frame, not the start of the video.
- **A rate in a variable needs `Speed`:** `.speed(0.5)` works for a literal,
  but `.speed(.flat(rate))` for a variable and `.speed(.curved(animation))`
  for a changing rate. The range is 0.25 to 4.
- **Transitions sit between two clips**, never first or last, and must be
  shorter than the clips on both sides.
- **An `ImageClip` fills the frame**, cropping its edges, as a video clip
  does. To show a whole photo, add `.background(color)`: it's fitted on that
  colour instead. (Before kadr 1.3.2 images were stretched.)
- **`try` goes outside the builder.** Make a throwing value such as
  `try LUT(url:)` before `Video { … }` and use it inside.
- **Lists work in the builder:** `Video { urls.map { VideoClip(url: $0) } }`,
  and so do `if` and `for`.
- **Times are seconds or `CMTime`.** Pass a `CMTime` or `CMTimeRange` where a
  cut must land on an exact frame.
- **`export(to:)` overwrites** the file at that URL, and is `async` and
  throwing: call it from `.task`, a `Task` or an `async` test. Every error is
  a `KadrError`, whose `localizedDescription` can be shown to people.
- **Overlays don't export on the iOS Simulator.** An export with any overlay
  throws there, before rendering; it works on devices and on macOS. Previews
  are not affected. To check an export, run it on macOS (see below).

Don't drop down to `AVMutableComposition`, `AVVideoComposition` or
`AVAssetExportSession` for something kadr already does: check the
[Cookbook](references/cookbook.md) first, and for drawing of your own, write
a `VideoEffect` (above).

## Check the video you made

First ask kadr. `diagnose()` reads the sources' metadata, without rendering,
and lists what will make the export differ from what you wrote, each with a
fix: a 60 fps source in a 30 fps export, HDR converted to SDR, a missing file,
overlays on the Simulator, a clip or overlay kadr can't draw:

<!-- check: name=diagnoseFirst -->
```swift
for diagnostic in await video.diagnose() where diagnostic.severity >= .warning {
    print(diagnostic)   // one line: kind, clip, what will happen, and the fix
}
```

Fix every `error` and `warning`, or tell the person why not, before you
export. Match on `diagnostic.kind` in code, not on the message. More in
[Checking a Composition Before Export](references/diagnostics.md).

Then you can't watch the result, so check the exported file instead of
assuming. Export, then read the file back and save frames to look at:

<!-- check: name=checkExport -->
```swift
let output = try await video.export(to: FileManager.default.temporaryDirectory.appendingPathComponent("check.mp4"))

let info = try await VideoClip(url: output).metadata
print(info.displaySize, info.duration.seconds, info.hasAudio)   // expect the preset's size

for seconds in [0.5, 2.0, 4.5] {                 // a moment in each clip and transition
    let frame = try await VideoClip(url: output).thumbnail(at: seconds)
    let png = output.deletingPathExtension().appendingPathExtension("\(seconds).png")
    try savePNG(frame, to: png)
    print(png.path)                              // open each one and look at it
}
```

`savePNG` and a ready-made test are in
[Checking an export](references/checking-an-export.md). Check:

- **The numbers:** `displaySize` is the preset's size; the duration is the
  clips' total, less each dissolve and slide, which is what `video.duration`
  says; `hasAudio` is true if you added sound.
- **The frames:** each clip is upright and the subject isn't cut off by the
  fill; text is readable and inside the frame; overlays appear only while
  `visible(during:)` says; a transition frame shows both clips.

Run the check on macOS, from a test target or `swift test`, so overlays render.
Look at the source files too when an output frame looks wrong:
`VideoClip(url:).metadata` reports a clip's stored and on-screen size, and the
[kadr CLI](https://github.com/SteliyanH/kadr-cli) (`kadr inspect clip.mov`)
also reports rotation, a variable frame rate and HDR.

## References

Read the one that matches the task. They are kadr's own articles, copied from
the 1.5.0 release.

- [Getting Started](references/getting-started.md): adding the package,
  preview, export with progress and cancelling, errors
- [Cookbook](references/cookbook.md): seventeen short recipes (merge, trim,
  crossfade, slideshow, music, mute, slow motion, reverse, text, watermark,
  picture-in-picture, green screen, filters and LUTs, crop, file size,
  thumbnails, subtitles)
- [Keyframe Animation](references/keyframe-animation.md): animating transform,
  opacity and filters over a clip
- [Multi-Track Composition](references/multi-track-composition.md): layers and
  named tracks
- [Slideshows](references/slideshows.md): photos with slow zooms, title cards
  and music that fits
- [Video Effects](references/video-effects.md): `VideoEffect`,
  `RenderableClip`, `OverlayRenderable` and `TransitionEffect`, drawing of
  your own on clips, Tracks and the whole video
- [Custom Compositors](references/custom-compositors.md): Core Image work on
  a clip's frames, and blending parallel layers
- [Checking a Composition Before Export](references/diagnostics.md):
  `diagnose()`, each check, and how to read the result
- [Frame Accuracy](references/frame-accuracy.md): exact times and frame
  boundaries
- [Known Platform Issues](references/known-platform-issues.md): the Simulator
  problems and their workarounds
- [Checking an export](references/checking-an-export.md): the check above in
  full, as a test

Every public type is documented on the
[Swift Package Index](https://swiftpackageindex.com/SteliyanH/kadr/documentation/kadr).
