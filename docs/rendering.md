# Rendering

How a frame from the camera becomes a blurred image on screen. The parts are in
[architecture.md](architecture.md).

## How it sits in the capture session

`LMCaptureVideoPreviewLayer` mimics `AVCaptureVideoPreviewLayer`'s interface and
behaviour, but not how it works. Apple's layer is an output of the session,
with access to API nobody else has: inspect a session's connections and it is
listed next to the `AVCaptureVideoDataOutput`s.

This layer adds an `AVCaptureVideoDataOutput` to the session it is handed, and
renders each frame from `captureOutput(_:didOutput:from:)`. If the session
already has an `AVCaptureVideoDataOutput`, the layer *hijacks* it and forwards
the delegate callback on, so your own `captureOutput(_:didOutput:from:)` is
still called.

Only what is implemented is exposed: `init(session:)`, `session`, `blur`,
`setBlur(_:animated:)` and `videoGravity`. The coordinate conversion helpers
are not.

## Each frame

1. The sample buffer's pixel buffer is wrapped in a `MTLTexture` through a
   `CVMetalTextureCache`, with no copy.
2. It is downsampled by a factor of 4 into the first of two offscreen render
   targets.
3. The separable Gaussian is applied by ping-ponging between the two render
   targets, twice in each direction.
4. The result is drawn into the layer's drawable, aspect-filled and rotated 90
   degrees by the quad's texture coordinates.

The layer renders at the screen's native scale, so a 1080p buffer from the
camera is drawn 1:1 with no extra scaling.

**When the blur is 0, nothing is filtered**: an `AVCaptureVideoPreviewLayer`
sublayer is shown instead, cheaper on both the CPU and the GPU, and the display
link is paused.

## The Gaussian blur

1. Separable filters
2. Bilinear interpolated texture sampling
3. Downsampling
4. Dynamic texture lookup

The kernels are not computed at runtime. `docs/matlab/LMCaptureVideoPreviewLayer.m`
generates eleven, one per blur step between 0 and 1, and their weights and
offsets are kept in `LMCaptureVideoPreviewLayerGaussianFilterKernel.swift`.
Animating the blur walks through them. The script's plots are next to it.

## References

- [Real-Time Rendering, 3rd Edition, 10.9 Image Processing (p.468-472)](http://www.realtimerendering.com)
- [Intel, An investigation of fast real-time GPU-based image blur algorithms](https://software.intel.com/en-us/blogs/2014/07/15/an-investigation-of-fast-real-time-gpu-based-image-blur-algorithms)
- [GPU Gems 3, Chapter 40. Incremental Computation of the Gaussian](http://http.developer.nvidia.com/GPUGems3/gpugems3_ch40.html)
- [Rastergrid, Efficient Gaussian blur with linear sampling](http://rastergrid.com/blog/2010/09/efficient-gaussian-blur-with-linear-sampling/)
- [Xissburg, Faster Gaussian Blur in GLSL](http://xissburg.com/faster-gaussian-blur-in-glsl/)
