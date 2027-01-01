# RVC Native iOS arm64 build

CPU-only iOS static-library build of the RVC Native C API from [`w-okada/voice-changer`](https://github.com/w-okada/voice-changer), branch `v.3`. The upstream branch resolved to commit `0907c0c8089aa62c79e95a885483b9190167843e` when this pipeline was prepared; each workflow log and summary records the exact fetched commit.

## Included source

`fetch_upstream.sh` retries the sparse clone up to three times, then copies the 18 CPU C API headers (`rvcn.h` and its 17 supporting headers) plus `rvcn_c.cpp`, `rvcn_stream.cpp`, and `rvcn_internal.hpp` from `src/engines/rvc/`. The source snapshot is intentionally fetched during the workflow rather than duplicated in this repository. Missing required files stop the build. The platform-specific TensorRT, DirectML, Metal, and ROCm backends are not compiled or copied.

The CMake build uses C++20, `-O3 -DNDEBUG`, `-march=armv8-a`, `-ffp-contract=off`, and libc++. It builds `librvcn.a` and a C ABI link smoke test. The smoke test does not run inference because model files are not part of this test repository.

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
xcrun nm -gU build/iphoneos/lib/librvcn.a | grep rvcn_stream_
```

GitHub Actions runs on `macos-15` for pushes to `main` and `workflow_dispatch`. It verifies the required stream API symbols, then uploads `librvcn-ios-arm64` and a separate `rvcn-ios-arm64-source` snapshot artifact for integration into VoiceTone. No model is included.

## License

The upstream RVC Native source is distributed under the MIT License. See [`LICENSE`](LICENSE) for the full notice. This repository's build scripts are provided under the same license notice for this integration test.
