# Open Camera 48MP for the Poco X3 Pro (vayu)

A vibecoded fork of [Open Camera](https://opencamera.org.uk/) (upstream: https://git.code.sf.net/p/opencamera/code)
that adds full-resolution 8000x6000 ("48 MP") photos from the Sony IMX582 Quad-CFA main camera
on the Poco X3 Pro, tested on LineageOS 22.2.

It installs as a separate app, "Open Camera 48MP" (`net.sourceforge.opencamera.qcfa`), next to
regular Open Camera.

## Requirements

- Root, to set this property once (it persists across reboots):

  ```
  setprop persist.vendor.camera.privapp.list net.sourceforge.opencamera.qcfa
  ```

  (The value is a comma-separated list of packages, so add to it if other apps are already listed.)
  Without it, Android's camera framework rounds the full-size stream down to 4000x3000.

## How it works

The camera HAL does not advertise 8000x6000. It only produces a real full-resolution readout in
Xiaomi's vendor session operating mode `36865` (ALGO_UP_QCFA), with the stream layout MIUI Camera uses:

- preview (4:3)
- YUV 8000x6000 (the only target of the still capture request)
- YUV 4000x3000 (required by the HAL usecase, never used)

The still request also sets the vendor tag `xiaomi.remosaic.enabled = true`.

The HAL hands over an almost unprocessed image in this mode (MIUI does the rest in its own
algorithm engine). So the app:

- swaps the chroma planes, which the HAL reports the wrong way round in this mode,
- removes noise: a sigma filter on luma whose threshold is estimated from the image (skipped
  when the noise is low, e.g. in good light), plus a chroma box blur,
- encodes to JPEG and writes full Exif data.

All of this runs on a background thread and takes about 2.5 s per photo (about 1 s in good light).

## Changes compared with upstream

- `CameraController2`: QCFA detection via the `org.codeaurora.qcamera3.quadra_cfa.*` vendor tags,
  the 8000x6000 picture size, the vendor session, YUV to JPEG conversion with denoise and Exif,
  and background processing.
- The Camera2 API is always used, because the 48 MP mode only exists there and this phone doesn't
  report the LIMITED hardware level that Open Camera normally requires.
- Different applicationId and app name. The foojay toolchain plugin was removed from
  `settings.gradle` because it is incompatible with Gradle 9.

## Building

```
nix-shell sdk.nix --run './gradlew assembleDebug'
```

(`sdk.nix` provides Android SDK 37 and JDK 17.)

## Known limitations

- Only the back main camera, only photo mode. Video snapshots use 4000x3000.
- No burst/HDR/NR modes at 8000x6000.
- The full-resolution readout is noisier than the binned 12 MP mode, especially in low light.

License: GPL-3.0, like upstream Open Camera.
