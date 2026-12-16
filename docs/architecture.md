# Architecture

How Capture Video Preview Layer is put together. How a frame is rendered and
blurred is in [rendering.md](rendering.md).

## What it is

`LMCaptureVideoPreviewLayer` is a preview layer for an `AVCaptureSession` with a
GPU blur: a near drop-in for AVFoundation's `AVCaptureVideoPreviewLayer` that
adds one animatable `blur` property in `[0,1]`. It is a `CAMetalLayer`
subclass, and the blur is a separable Gaussian in the Metal Shading Language.
It is, in the author's words, an R&D project.

**Nothing depends on it.** `lightmate-app-ios` uses Apple's own layer, and no
other repository references this one. The only release is the `0.1.0` tag, the
old OpenGL ES CocoaPod, which predates the package, so the public API is
unpublished: no consumer is pinned to it. **The repository is public.**

## The parts

| Part | Is | May use |
|---|---|---|
| `Sources/CaptureVideoPreviewLayer/` | the library: the layer and its render pipeline, the capture session and sample buffer (`…Internal.swift`), textures, metallib loading and pipeline state (`…Utilities.swift`), the shader function names (`…Shaders.swift`), the kernel tables (`…GaussianFilterKernel.swift`) and the `.metal` shaders | UIKit, AVFoundation, Metal, the shader types |
| `Sources/CaptureVideoPreviewLayerShaderTypes/` | a C target whose one job is `include/LMCaptureVideoPreviewLayerStructures.h`: the buffer indices, `VertexData_t` and `FilterUniforms_t`, read by Swift and by the `.metal` file. Its `.c` file is empty on purpose: SwiftPM builds no target without a compilation unit | nothing |
| `Tests/CaptureVideoPreviewLayerTests/` | its tests, a `UIImage` comparison helper, a mock pipeline, and `Samples.xcassets` with the source and reference images | the library |
| `Example/` | the Example app, one scenario a screen | the library, UIKit, AVFoundation |
| `docs/matlab/` | the MATLAB script that generates the kernel tables, and its plots | — |

**`swift build` and `swift test` do not work**: the package needs UIKit,
AVFoundation and a Metal device, so everything goes through `xcodebuild` on an
iOS Simulator, as `make` does.

## Conventions

- **Every type carries the `LM` prefix; the repository and the module do
  not.** The repository is `capture-video-preview-layer-ios` and the module
  `CaptureVideoPreviewLayer`, as the Components row names them; the class is
  `LMCaptureVideoPreviewLayer`, and the mismatch is deliberate. Keep public
  types on `LM`, and files named after the type they hold. (The repository was
  `VisualEffectCaptureVideoPreviewLayer` and the module
  `LMCaptureVideoPreviewLayer` until LM-641; the types were `LAU` before that.)
- **Every Swift file opens with the license header**, as line comments,
  carrying the file name and the module. Copy it into new files.
- **Keep the public surface to what is implemented**: `init(session:)`,
  `session`, `blur`, `setBlur(_:animated:)` and `videoGravity`. No stubs that
  only mirror `AVCaptureVideoPreviewLayer`'s interface. Document it with `///`.
- **Log through the module's `log`** (`os.Logger`, in `…Utilities.swift`), not
  `print`.
- **Anything Swift and the shaders both read goes in
  `LMCaptureVideoPreviewLayerStructures.h`**, valid in both C and the Metal
  Shading Language. Never duplicate a layout as a Swift struct: the shared
  header is what keeps the two sides in agreement.

## The tests

Four tests render a generated frame through the real pipeline and compare it
with reference images. **The references were captured at 2x**, so the tests set
the layer's `contentsScale` to 2 and render it into a 2x image: they run, with
the same result, on any simulator. **They reach into internal API**: they inject
`MockLMCaptureVideoPreviewLayerInternal` through the `internal` property and
call `drawPixelBuffer()` through `@testable import`. Changing either breaks the
tests, though neither is API anyone was meant to use. The Example has its own
stand-in, `MockCaptureVideoPreviewLayerInternal.swift`: change both together.

## The Example app

The only place the layer runs on screen. The project references the package at
the root as a local package, so there is nothing to install.

- **Names** follow ops-templates' *A library's Example app*: the target,
  product and module are `CaptureVideoPreviewLayerExample`, the scheme
  `Example`, the bundle identifier
  `com.laugga.capture-video-preview-layer-example`, and the display name
  `CaptureVideoPreviewLayer`, in `Example/Support/CaptureVideoPreviewLayerExample-Info.plist`,
  which is also the Firebase app's nickname.
- **Layout**: `Example/CaptureVideoPreviewLayerExample/` is a synchronized
  folder, so a file added under it is in the target. In it, the app and scene
  delegates; the catalog, the index the app opens on and nothing else; one
  view controller per scenario under `Scenarios/<Section>/`, each with a
  `#Preview`; and the resources: the asset catalog, the launch storyboard and
  `PrivacyInfo.xcprivacy`, which declares no required-reason API, as neither the
  Example nor the package uses one.
- **Scenarios**: one, `Basics → Default`: a capture session on the back camera,
  press to blur in, drag up to ease it off, release to blur out, and a button
  that pauses the session. Add one by writing its view controller and listing it
  in `Example/CaptureVideoPreviewLayerExample/Catalog/Catalog.swift`; add no section with nothing in it.
- **The Simulator has no camera**, so under `#if targetEnvironment(simulator)`
  the Example feeds the layer a generated colour grid. The camera path runs only
  on a device.

## Gotchas

- **The metallib is looked up in `Bundle.module`, then `Bundle.main`.** SwiftPM
  compiles the `.metal` file into the target's resource bundle. If the layer
  draws nothing, look for `Could not load the default metallib` in the log
  before suspecting the rendering code.
- **The Metal toolchain can be missing.** Recent Xcode ships it as a separate
  component, and without it the shaders do not compile:
  `xcodebuild -downloadComponent MetalToolchain`.
- **The offscreen quads flip the texture coordinates vertically, on purpose**:
  Metal draws a texture's first row at the top of the viewport, so the flip keeps
  each offscreen pass an exact copy of its source. And `render(in:)` flips the
  context, because `getBytes` returns rows top-down. Remove either and the image
  turns upside down on alternate passes, or in snapshots.
- **Round offscreen texture sizes to whole pixels, and clear them.** A
  fractional size left the last column unrasterized, and clamp-to-edge sampling
  smeared that memory into the blur: two renders of one frame differed by 2%.
- **Two flags at the top of `LMCaptureVideoPreviewLayer.swift` choose the
  blur.** `filterBoundsEnabled = false` and
  `filterBilinearTextureSamplingEnabled = true` pick one of three fragment
  functions; the other two are unreachable. Behaviour you cannot reproduce may
  be behind a flag that is off.
- **The kernel tables are generated**, by `docs/matlab/LMCaptureVideoPreviewLayer.m`.
  Regenerate rather than hand-edit, and keep `kFilterKernelMaxSamples` and
  `kFilterKernelMaxWeights` in the shared header large enough for them. The
  script labels each value with a block comment, which swift-format refuses: a
  comment above each table names a row's layout instead.
- **The `CADisplayLink` retains its target**, so a layer is never freed and its
  textures leak when preview layers are made repeatedly, as each visit to a
  scenario does. Known, not yet fixed.
- **`docs/matlab/LMCaptureVideoPreviewLayer` is a Photoshop file with no
  extension**, next to the script of the same name. Leave it alone.
