# Source this file and call "engine_python <Mac|Linux|Win64>" to find the Python that ships with the
# engine at UNREAL_ENGINE_PATH. rclcpp's Python modules only load in the Python they were built with, so
# an archive serves the engines with that Python: 3.11 up to UE 5.8, 3.13 in UE 5.9.
#
# Sets and exports (paths are relative to UNREAL_ENGINE_PATH, so callers can prefix either form of it):
#   UE_PYTHON_VERSION   e.g. 3.13
#   UE_PYTHON_TAG       e.g. 313
#   UE_PYTHON_BIN       folder with the interpreter and shared library
#   UE_PYTHON_SDK       folder with the headers (and, on Windows, the import library)

engine_python() {
  local platform="$1"
  local versions="$UNREAL_ENGINE_PATH/Engine/Source/ThirdParty/Python3/python_versions.sh"
  local subdir="$platform"
  UE_PYTHON_VERSION="3.11"
  if [ -f "$versions" ]; then
    # UE 5.9 put the version in the path, and ships this script to say which one to use.
    source "$versions"
    python_versions "$platform" || return 1
    UE_PYTHON_VERSION="$PYTHON_VERSION"
    subdir="${PYTHON_BIN_REL#Binaries/ThirdParty/Python3/}"
  fi
  UE_PYTHON_TAG="${UE_PYTHON_VERSION//./}"
  UE_PYTHON_BIN="Engine/Binaries/ThirdParty/Python3/$subdir"
  UE_PYTHON_SDK="Engine/Source/ThirdParty/Python3/$subdir"
  export UE_PYTHON_VERSION UE_PYTHON_TAG UE_PYTHON_BIN UE_PYTHON_SDK

  local library
  case "$platform" in
    Mac)   library="$UE_PYTHON_BIN/libpython$UE_PYTHON_VERSION.dylib" ;;
    Linux) library="$UE_PYTHON_BIN/lib/libpython$UE_PYTHON_VERSION.so" ;;
    Win64) library="$UE_PYTHON_BIN/python$UE_PYTHON_TAG.dll" ;;
  esac
  if [ ! -f "$UNREAL_ENGINE_PATH/$library" ]; then
    echo "Unreal's python3 is missing or unexpected version (expected $library)"
    return 1
  fi
  echo "Using Unreal Python: $UE_PYTHON_VERSION ($UE_PYTHON_BIN)"
}
