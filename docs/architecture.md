# Architecture

How Capture Video Preview Layer is put together. Keep it to what a newcomer needs before
changing it: the parts, which may use which, and the patterns used, each named.

## The parts

A Swift package with one library, and an iOS app that shows it working.

| Part | Is | May use |
|---|---|---|
| `Sources/CaptureVideoPreviewLayer/` | the library | UIKit, Foundation |
| `Tests/CaptureVideoPreviewLayerTests/` | its tests | the library |
| `Example/` | the Example app, one scenario a screen | the library, UIKit |

## Patterns

None yet.
