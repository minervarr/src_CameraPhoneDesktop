#!/usr/bin/env bash
# Desktop Linux build. Release by default; --debug for symbols/no LTO.
#
#   ./scripts/linux/build.sh --debug
#   ./scripts/linux/build.sh --release -DVCE_SLANGC=/path/to/slangc
#
# The root CMakeLists.txt is created in Phase 1; until then this script fails
# with a clear message instead of pretending to build.
set -euo pipefail
cd "$(dirname "$0")/../.."

BUILD_TYPE=Release
BUILD_DIR=build/linux
CMAKE_ARGS=()

for arg in "$@"; do
    case "$arg" in
        --debug)   BUILD_TYPE=Debug; BUILD_DIR=build/linux_debug ;;
        --release) BUILD_TYPE=Release; BUILD_DIR=build/linux ;;
        --clean)   rm -rf build/linux build/linux_debug ;;
        *)         CMAKE_ARGS+=("$arg") ;;
    esac
done

if [[ ! -f CMakeLists.txt ]]; then
    printf 'build: CMakeLists.txt is missing. This is Phase 1 work; see docs/BOOTSTRAP.md.\n' >&2
    exit 1
fi

if ! command -v cmake >/dev/null; then
    printf 'build: cmake not found\n' >&2
    exit 1
fi
if ! command -v ninja >/dev/null; then
    printf 'build: ninja not found (install ninja or use another generator)\n' >&2
    exit 1
fi

# Resolve slangc here so the first failure is not VceShaders.cmake's hardcoded
# Windows path. -DVCE_SLANGC always wins; $SLANGC is the shell-local override.
SLANGC_ARG=()
if [[ -z "${VCE_SLANGC:-}" && -z "${SLANGC:-}" ]]; then
    if command -v slangc >/dev/null; then
        SLANGC_ARG=(-DVCE_SLANGC="$(command -v slangc)")
    else
        for candidate in /opt/shader-slang-bin/bin/slangc /opt/shader-slang/bin/slangc; do
            if [[ -x "$candidate" ]]; then
                SLANGC_ARG=(-DVCE_SLANGC="$candidate")
                break
            fi
        done
    fi
fi

cmake -S . -B "$BUILD_DIR" -G Ninja -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
      "${SLANGC_ARG[@]}" "${CMAKE_ARGS[@]}"
cmake --build "$BUILD_DIR" -j"$(nproc)"

printf '\nbuild: done -> %s/gui/phonecam-desktop\n' "$BUILD_DIR"
