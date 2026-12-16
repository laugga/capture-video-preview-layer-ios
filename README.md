# Capture Video Preview Layer

A preview layer for an `AVCaptureSession` that blurs the video on the GPU, in
real time: use `LMCaptureVideoPreviewLayer` as you would AVFoundation's
`AVCaptureVideoPreviewLayer`, and animate its `blur`.

![The Example app blurring the camera in and out](docs/figures/blur-in-out-example.gif)

It was developed for [Lightmate](https://lightmate.app/ "Lightmate")'s iOS app,
to replace `AVCaptureVideoPreviewLayer`. It is mainly an R&D project, with many
optimisations still needed before it is ready for production, shared for what
it teaches.

## What it does

- `LMCaptureVideoPreviewLayer(session:)`: a `CAMetalLayer` that previews a
  capture session, with an interface close to `AVCaptureVideoPreviewLayer`'s
- `blur`, in `[0,1]`, set like `opacity`, or animated with
  `setBlur(_:animated:)`: a separable Gaussian in the Metal Shading Language
- At a blur of 0 it shows Apple's own layer, so an unblurred preview costs no
  more than one
- The Example app: press to blur in, drag up to ease it off, release to blur
  out, and pause the session

How a frame is rendered is in [`docs/rendering.md`](docs/rendering.md).

## Using it

iOS 17 or later, with a Metal GPU. There is no Swift package release yet: the
only one, `0.1.0`, is the old CocoaPod. Until there is, depend on `dev`:

```swift
.package(url: "https://github.com/laugga/capture-video-preview-layer-ios.git", branch: "dev")
```

and add `.product(name: "CaptureVideoPreviewLayer", package:
"capture-video-preview-layer-ios")` to your target. The repository was
`VisualEffectCaptureVideoPreviewLayer`, and the package `LMCaptureVideoPreviewLayer`:
point the dependency at the URL above and `import CaptureVideoPreviewLayer`.

```swift
import CaptureVideoPreviewLayer

let videoPreviewLayer = LMCaptureVideoPreviewLayer(session: captureSession)
view.layer.addSublayer(videoPreviewLayer)

videoPreviewLayer.blur = 1.0
videoPreviewLayer.setBlur(0.0, animated: true)
```

Keep the layer's `frame` in sync with the view that hosts it, usually from
`layoutSubviews()`. It adds an `AVCaptureVideoDataOutput` to the session, or
takes over the one already there and forwards its delegate callback to you.

## Getting started

Run `make` to see every command, and `make run` to
launch the Example app on a simulator.

## Learn more

- [`AGENTS.md`](AGENTS.md): how to work in this repository, for people and agents
- [`docs/`](docs): how it is built and released

## License

MIT, in [`LICENSE`](LICENSE).
