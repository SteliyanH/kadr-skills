import Foundation
import Kadr

// The names the skill's snippets use for the reader's own media. They only
// need to compile: the snippets are built, not run.

var clipURL: URL { URL(fileURLWithPath: "/tmp/clip.mov") }
var musicURL: URL { URL(fileURLWithPath: "/tmp/music.m4a") }
var outputURL: URL { URL(fileURLWithPath: "/tmp/output.mp4") }
var photo: PlatformImage { SampleMedia.image() }
var video: Video { SampleMedia.video() }
