# AGENTS.md

A map of this repository for agents and contributors; the detail is in the
files it points to.

## Commands

`make help` lists every target, and the make guide in
[laugga/ops-templates](https://github.com/laugga/ops-templates/blob/main/docs/make.md) says what each means. **Run `make check test` before each push**; CI runs
it on every pull request into `dev` and `main`, as one job, `Build and test`, the check *Require CI* requires. Each step prints one line, and a
step that fails prints its errors and the path of its log in `build/logs/`.

## Where it came from

Generated from [laugga/ops-templates](https://github.com/laugga/ops-templates)
as the kind `library-swift`, with every name an answer from the repository's row.
`.copier-answers.yml` is Copier's: edit it only through Copier. The template's
files are never edited here, and one that differs from its kind's is reported
as a warning: a change every repository of this kind should get is a pull
request to ops-templates and arrives with `copier update`, and one only this
repository needs goes in its own files.

## This repository

`capture-video-preview-layer-ios` is Capture Video Preview Layer, a Swift package with the module
`CaptureVideoPreviewLayer`, and its Example app, `CaptureVideoPreviewLayerExample`, which a reviewer
installs to see the library on a device. Every name is the row's
([ops-templates' names](https://github.com/laugga/ops-templates/blob/main/docs/names.md)), and every bundle identifier is under
`com.laugga.capture-video-preview-layer`: the Example app's is
`com.laugga.capture-video-preview-layer-example`.

**`LMCaptureVideoPreviewLayer`** is a preview layer for an `AVCaptureSession`
with a Metal blur, a `CAMetalLayer` that stands in for AVFoundation's
`AVCaptureVideoPreviewLayer`. Nothing depends on it, and its only release,
`0.1.0`, is the old CocoaPod, so its public API is unpublished.
**The repository is public**: no secrets, no internal URLs. The design, its
conventions and its traps are in [`docs/architecture.md`](docs/architecture.md);
how a frame is blurred is in [`docs/rendering.md`](docs/rendering.md).

## Layout

| Path | What it is |
|---|---|
| `Package.swift` | The package: iOS 17 minimum, two targets and a test target |
| `Sources/CaptureVideoPreviewLayer/`, `Tests/CaptureVideoPreviewLayerTests/` | The library, with its `.metal` shaders, and its tests, which run at the root: the Example scheme has no testables |
| `Sources/CaptureVideoPreviewLayerShaderTypes/` | The C header both Swift and the shaders read; a layout they share goes there, never in a Swift copy |
| `Example/` | The Example app, its scheme `Example` in every library, named per [ops-templates' names](https://github.com/laugga/ops-templates/blob/main/docs/names.md), *A library's Example app*; it has its own `Makefile`, and the root's `deploy-preview` delegates to it. Its _Write Version_ build phase alone sets its version |
| `Example/CaptureVideoPreviewLayerExample/App/`, `Example/CaptureVideoPreviewLayerExample/Catalog/`, `Example/CaptureVideoPreviewLayerExample/Scenarios/` | The Example app's code; the catalog is what a reviewer can inspect, and each scenario file is one state worth reviewing; a file added there is picked up |
| `Example/CaptureVideoPreviewLayerExample/Resources/`, `Example/Support/` | What the Example app ships: `Assets.xcassets`, and `PrivacyInfo.xcprivacy`, which declares each required-reason API the Example app and `CaptureVideoPreviewLayer` use. Then what only its build reads: `CaptureVideoPreviewLayerExample-Info.plist`, its Info.plist, which the build never generates; `Team.xcconfig`, the Apple team; and the export options |
| `docs/` | [The design and its traps](docs/architecture.md), [the render pipeline](docs/rendering.md), [the try-it build](docs/deployment.md); `docs/matlab/`, the script that generates the kernel tables; `docs/figures/`, the README's GIF |
| `CHANGELOG.md` | Written by hand: a change a user of the package would notice gets a line under `Unreleased` |
| `make/`, `scripts/` | The targets, and the scripts they run, from ops-templates: never edit; `Makefile` includes `make/` and adds this repository's own targets |
| `CLAUDE.md` | The one line that loads this file into every Claude Code session; from ops-templates: never edit |
| `.swiftlint.yml` | The lint configuration; a rule of this repository's own goes under `custom_rules`, with a message that says what it holds and why |
| `.swiftlint-baseline.json` | The findings the library came with, in `LMCaptureVideoPreviewLayer.swift`, `…Utilities.swift` and the Example's scenario, written by `make lint-baseline-update`; it only shrinks. A length finding is frozen by its exact count, so one line more or less there fails `make lint` again: split it, or write the baseline again |
| `.coverage-floor` | The line coverage `make test` holds; `make coverage-floor-update` raises it |
| `.github/workflows/` | `ci.yml`, the gate |

## The gate, and the try-it build

**The gate is a Mac, as `Sources/` may import an Apple SDK**: `ci.yml`, with
`make build` and `make test` running `xcodebuild` on an iOS Simulator. It covers
the package, not the Example app. `xcodebuild` takes the package's scheme,
`CaptureVideoPreviewLayer`; a package with more than one product has another, which
`xcodebuild -list` prints and `SCHEME` in the `Makefile`, above its `include`, sets.
Build the Example yourself when you change the library: `make -C Example build`.
The shaders need Xcode's Metal toolchain, a separate component:
`xcodebuild -downloadComponent MetalToolchain` when the build fails on them.

**`make deploy-preview` uploads the Example app** for a pull request's
`## Try it`: what it builds, where it goes and what the machine needs are in
[`docs/deployment.md`](docs/deployment.md).
