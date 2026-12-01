# Checking an export

An agent can't watch a video, and a composition that compiles can still come
out sideways, cropped, silent or a second short. Check the exported file: read
its size and length back, and save frames as images you can open.

## Save a frame as a PNG

`thumbnail(at:)` returns a `PlatformImage`, which is `UIImage` on iOS and
`NSImage` on macOS. This writes either to a PNG:

<!-- check: top-level -->
```swift
import Foundation
import ImageIO
import Kadr
import UniformTypeIdentifiers

func savePNG(_ image: PlatformImage, to url: URL) throws {
    #if canImport(UIKit)
    let cgImage = image.cgImage
    #else
    let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
    #endif
    guard let cgImage,
          let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)
    else { throw CocoaError(.fileWriteUnknown) }
    CGImageDestinationAddImage(destination, cgImage, nil)
    guard CGImageDestinationFinalize(destination) else { throw CocoaError(.fileWriteUnknown) }
}
```

Take frames from the **exported file**, with `VideoClip(url: output).thumbnail(at:)`,
not from the `Video` you built: only the file has the overlays drawn into it,
and its thumbnails are exact frames, upright.

## As a test

Put the check in a test so it runs again after every change. Replace the
`Video` with the one your code builds, and the expected numbers with yours:

<!-- check: test -->
```swift
import Foundation
import Kadr
import Testing

struct ExportCheck {
    @Test func exportLooksRight() async throws {
        let video = Video {
            ImageClip(SampleMedia.image(index: 0), duration: 2)
            Transition.dissolve(duration: 0.5)
            ImageClip(SampleMedia.image(index: 1), duration: 2)
        }
        .overlay(TextOverlay("Title").visible(during: 0...1))
        .preset(.square)

        let output = try await video.export(to: FileManager.default.temporaryDirectory.appendingPathComponent("export-check.mp4"))

        let info = try await VideoClip(url: output).metadata
        #expect(info.displaySize == Preset.square.resolution)
        #expect(abs(info.duration.seconds - 3.5) < 0.1)     // 2 + 2, less the 0.5 s dissolve

        // One frame in each clip and one mid-dissolve. Open them and look.
        for seconds in [0.5, 1.75, 3.0] {
            let png = output.deletingPathExtension().appendingPathExtension("\(seconds).png")
            try savePNG(try await VideoClip(url: output).thumbnail(at: seconds), to: png)
            print("frame at \(seconds) s: \(png.path)")
        }
    }
}
```

Run it on macOS (`swift test`, or a macOS test destination). On the iOS
Simulator an export with overlays throws before it renders. If the app is
iOS-only, the code that builds the `Video` can live in a local Swift package
that also supports macOS, as kadr does, so its tests run with `swift test`.

## What to look for

**Numbers**

- `displaySize` equals the preset's `resolution`. If not, the preset wasn't
  applied where you thought.
- The duration is the sum of the clips after trims and speed changes, less the
  length of each dissolve and slide: the `duration` of the `Video` you built.
- `hasAudio` is true if you added music, a voiceover or a clip with sound.

**Frames.** Pick times in the middle of each clip, in the middle of each
transition, and while each overlay is on screen. Avoid the very last instant;
pick a frame just before the end.

- Each clip is upright. A sideways clip means a source with a rotation; check
  the source as below.
- The subject is in the frame. Clips are scaled to fill, so a landscape clip in
  a vertical video loses its sides; change the preset, or use `crop` to choose
  which part to keep.
- Text is readable and inside the frame, and overlays appear only during their
  `visible(during:)` range.
- A frame in a transition shows both clips.

## When a source is the problem

`VideoClip(url:).metadata` reports a source's duration, stored size, on-screen
size (`displaySize`, with its rotation applied), frame rate and whether it has
sound.

The [kadr command-line tool](https://github.com/SteliyanH/kadr-cli) reads more
from a file without decoding it: rotation and mirroring, a frame rate that
varies (phones drop frames in low light while still declaring 30 fps), and HDR.
It also saves exact frames:

<!-- check: skip -->
```sh
kadr inspect clip.mov            # or --json
kadr thumb out.mp4 --at 1.75     # writes out-1.75s.png
```
