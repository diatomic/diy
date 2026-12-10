set(log OFF CACHE BOOL "")
set(profile OFF CACHE BOOL "")

include("${CMAKE_CURRENT_LIST_DIR}/configure_common.cmake")

# Use the bundled fmt: a system (conda) fmt.dll is Release-only and breaks Debug.
set(CMAKE_DISABLE_FIND_PACKAGE_fmt ON CACHE BOOL "")
