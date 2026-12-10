# Header-only stand-in for vcpkg's directxtk, used by the clang-cl cross build (BUILD-1.7.md).
# CommonLibSSE-NG only includes <SimpleMath.h>, which is header-inline, so building DirectXTK
# (whose shader step needs fxc.exe, absent from an xwin sysroot) can be skipped.
# Point DIRECTXTK_INCLUDE_DIR at a DirectXTK checkout's Inc/ folder.
if(NOT TARGET Microsoft::DirectXTK)
  if(NOT DIRECTXTK_INCLUDE_DIR)
    message(FATAL_ERROR "Set DIRECTXTK_INCLUDE_DIR to <DirectXTK checkout>/Inc")
  endif()
  add_library(Microsoft::DirectXTK INTERFACE IMPORTED)
  set_target_properties(Microsoft::DirectXTK PROPERTIES INTERFACE_INCLUDE_DIRECTORIES "${DIRECTXTK_INCLUDE_DIR}")
endif()
set(directxtk_FOUND TRUE)
