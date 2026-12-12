# OpenCV for iPhone

`opencv2.framework` is the arm64 iPhone slice of the official OpenCV 4.13.0
iOS framework release. It is statically linked into the iPhone app; the iOS
Simulator build excludes the native stitching bridge.

- Source: <https://github.com/opencv/opencv/releases/tag/4.13.0>
- Original archive SHA-256: `7ac1a77d21aa9556422e08d8b7ffcc30dfa9ebc0351a0ff32216395e8b14bede`
- License: [Apache License 2.0](LICENSE)
- Rebuild this folder: `scripts/prepare-opencv.sh`

The framework is kept in the repository so an iPhone build does not download
dependencies during Xcode compilation.

## Repository cost

The thinned archive is about 57 MB, so every full clone fetches it. It is marked
as binary in `.gitattributes` and never diffed or merged.

Removing that cost requires a coordinated history rewrite, because the blob is
already in the published commits:

```sh
git lfs migrate import --include="ThirdParty/OpenCV/**"
git push --force-with-lease origin main
```

For later binaries, adding `filter=lfs` to a `.gitattributes` line before the
first commit keeps them out of the ordinary object store from the start. A
Swift Package binary target hosted as a release asset, with its checksum, is the
other option; it still needs the rewrite to stop clones from fetching this copy.
