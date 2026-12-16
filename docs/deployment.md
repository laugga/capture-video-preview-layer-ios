# Deployment

**`make deploy-preview` builds the Example app and uploads it to Firebase App
Distribution**, so a pull request can carry a link a reviewer installs on a
phone. It is the only deploy: the library has no release of its own yet. The
recipe is the template's, in `Example/make/deploy.mk`. Push first: it refuses
uncommitted or unpushed work.

## What it builds

The `Example` scheme, Debug, signed for development with automatic signing and
the team in `Example/Support/Team.xcconfig`, `JJC3QT2D2L`, exported with
`Example/Support/ExportOptions.plist` (`method = debugging`). **Only devices
registered in that Apple team can install it**; a new tester's device is
registered there by hand. The version comes from `scripts/version.sh`, which
the project's _Write Version_ build phase runs on the built app's Info.plist,
so a build changes no tracked file.

## Where it goes

The Lightmate Development project, `lightmate-development-390f6`, to the app
*CaptureVideoPreviewLayer*, registered for
`com.laugga.capture-video-preview-layer-example`, and the group `internal`. The
ids are the `firebase_development_*` answers in `.copier-answers.yml`, which
`Example/make/deploy.mk` holds and `make deploy-info` prints. The Example app
links no Firebase SDK, so there is no Firebase configuration file.

- **A registered bundle identifier never changes.** A new one is a new app
  registration.
- **The nickname can**, and stays the same as the Example's display name.

## What it needs

Once per machine, none of it committed:

- Xcode signed in with an account on the Apple team.
- The `firebase` CLI with access to the project, by its own login or, on the
  ops host, the `laugga-ops` service account's key. The upload is billed to the
  project it goes to (`GOOGLE_CLOUD_QUOTA_PROJECT`, set by the recipe). Without
  that, a service account's call is billed to its own project, and the ops
  host's uploads got a 403 naming project `656901280286`, `laugga-development`
  (LM-697). Enabling the API there is the wrong fix.
- The `internal` group, which the deploy never creates.
