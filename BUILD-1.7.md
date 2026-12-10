# Building for Skyrim SE/AE 1.7.x

Skyrim 1.7.x (e.g. 1.7.104) uses a new Address Library v5 format. Rebuilding **ENB Helper SE**
against **CommonLibSSE-NG 13.1.0** adds native 1.7.x (SKSE 2.3.x) compatibility while keeping
every exported ENB helper C symbol (`IsLoaded`, `GetCurrentWeather`, `GetOutgoingWeather`,
`GetWeatherTransition`, `GetSkyMode`, `GetTime`, `GetCurrentLocationID`, `GetWorldSpaceID`,
`GetClassification`, `GetCurrentWeatherClassification`, `GetOutgoingWeatherClassification`,
`GetPlayerCameraTransformMatrices`) intact.

Changes on this branch:

- `CMakeLists.txt`: optional `ENBHELPER_COMMONLIB_ROOT` to build against a CommonLibSSE-NG 13.1.0
  checkout, C++23 standard, and skip MSVC-only `/WX` + LTO under `clang-cl` (original build unchanged
  when `ENBHELPER_COMMONLIB_ROOT` is unset).
- `src/main.cpp` & `src/functions.cpp`: update `SKSE::PluginVersionData` to CommonLibSSE-NG 13.1 API
  (`UsesAddressLibrary()`, `UsesUpdatedStructs()`, `RUNTIME_SSE_LATEST`), use runtime-safe
  `GetPlayerRuntimeData().currentLocation`, replace removed `SKSEAPI` macro with `__cdecl`,
  and pass `false` to `SKSE::Init(a_skse, false)` to preserve the custom spdlog sink.
- `cmake/cross/directxtkConfig.cmake`: header-only stand-in for `Microsoft::DirectXTK`.

## Cross-compiling on macOS/Linux (clang-cl + xwin), as used for the release DLL

```bash
TC=$PWD/CommonLibSSE-NG/cmake/toolchain-linux-clangcl.cmake
cmake -S ENBHelperSE -B enb-build -G Ninja -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_TOOLCHAIN_FILE=$TC -DXWIN_SYSROOT=$PWD/xwin-out \
      -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreadedDLL \
      -DBUILD_TESTS=OFF -DENABLE_SKYRIM_VR=OFF \
      -DENBHELPER_COMMONLIB_ROOT=$PWD/CommonLibSSE-NG \
      -Dspdlog_DIR=$PWD/deps-install/lib/cmake/spdlog \
      -Ddirectxtk_DIR=$PWD/ENBHelperSE/cmake/cross \
      -DDIRECTXTK_INCLUDE_DIR=$PWD/DirectXTK/Inc \
      -DRAPIDCSV_INCLUDE_DIRS=$PWD/rapidcsv/src \
      "-DCMAKE_CXX_FLAGS=-I$PWD/xbyak"
cmake --build enb-build
# -> enb-build/ENBHelperSE.dll
```

Tested live on Skyrim 1.7.104 with SKSE 2.3.1: loads (`loaded correctly`), initializes cleanly
(`ENBHelperSE.log`: `loaded`), and exports all 12 ENB helper C functions.
