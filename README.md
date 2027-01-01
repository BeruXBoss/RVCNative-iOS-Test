# RVC Native iOS arm64 and arm64e build

CPU-only iOS static-library build of the RVC Native C API from [`w-okada/voice-changer`](https://github.com/w-okada/voice-changer), branch `v.3`. The upstream branch resolved to commit `0907c0c8089aa62c79e95a885483b9190167843e` when this pipeline was prepared; each workflow log and summary records the exact fetched commit.

## Included source

This repository vendors the 18 CPU C API headers (`rvcn.h` and its 17 supporting headers) plus `rvcn_c.cpp`, `rvcn_stream.cpp`, and `rvcn_internal.hpp` from `src/engines/rvc/`. `fetch_upstream.sh` retries a sparse clone up to three times and refreshes these files from branch `v.3`; missing required files stop the build. The platform-specific TensorRT, DirectML, Metal, and ROCm backends are not compiled or copied.

The CMake build uses C++20, `-O3 -DNDEBUG`, `-march=armv8-a`, `-ffp-contract=off`, and libc++. It builds `librvcn.a` for both arm64 and arm64e, combines the slices into one static archive, and links a C ABI smoke test for each architecture. The smoke test does not run inference because model files are not part of this test repository.

## Build

On a macOS runner with Xcode command-line tools, CMake, and Git:

```sh
./fetch_upstream.sh
cmake -S . -B build/iphoneos \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_SYSROOT=iphoneos \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
  -DCMAKE_BUILD_TYPE=Release
cmake --build build/iphoneos --config Release --verbose
cmake -S . -B build/iphoneos-arm64e \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_SYSROOT=iphoneos \
  -DCMAKE_OSX_ARCHITECTURES=arm64e \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
  -DCMAKE_BUILD_TYPE=Release
cmake --build build/iphoneos-arm64e --config Release --verbose
xcrun lipo -create build/iphoneos/lib/librvcn.a build/iphoneos-arm64e/lib/librvcn.a \
  -output build/librvcn-universal.a
xcrun nm -arch arm64 -gU build/librvcn-universal.a | grep rvcn_stream_
xcrun nm -arch arm64e -gU build/librvcn-universal.a | grep rvcn_stream_
```

GitHub Actions runs on `macos-15` for pushes to `main` and `workflow_dispatch`. It verifies the required stream API symbols, then uploads `librvcn-ios-arm64` and a separate `rvcn-ios-arm64-source` snapshot artifact for integration into VoiceTone. No model is included.

## License

The upstream RVC Native source is distributed under the MIT License. See [`LICENSE`](LICENSE) for the full notice. This repository's build scripts are provided under the same license notice for this integration test.
