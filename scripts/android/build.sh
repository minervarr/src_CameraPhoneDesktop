#!/usr/bin/env bash
# Android build helper for the self-contained v1 webcam app.
#
#   ./scripts/android/build.sh            # assembleDebug
#   ./scripts/android/build.sh release    # assembleRelease
#   ./scripts/android/build.sh tasks      # configuration check
#
# The project lives in android/ in this repo. It does not build
# libs/camera_without_blood and does not need ONNX Runtime/ncnn/matroska/FLAC.
set -euo pipefail
cd "$(dirname "$0")/../.."

VARIANT=${1:-debug}
TASK_ARGS=()
case "$VARIANT" in
    debug)   TASK=assembleDebug ;;
    release) TASK=assembleRelease ;;
    tasks)   TASK=tasks; TASK_ARGS=(--dry-run) ;;
    clean)   TASK=clean ;;
    *)       printf 'build: unknown variant %s (debug|release|tasks|clean)\n' "$VARIANT" >&2; exit 2 ;;
esac

[[ -d android ]] || { printf 'build: android/ is missing; Phase 1A work\n' >&2; exit 1; }

export ANDROID_HOME=${ANDROID_HOME:-$HOME/Android/Sdk}
export ANDROID_SDK_ROOT=${ANDROID_SDK_ROOT:-$ANDROID_HOME}

if [[ -x android/gradlew ]]; then
    ( cd android && ./gradlew "$TASK" "${TASK_ARGS[@]}" --no-daemon )
elif [[ -f android/gradlew ]]; then
    ( cd android && sh ./gradlew "$TASK" "${TASK_ARGS[@]}" --no-daemon )
elif command -v gradle >/dev/null 2>&1; then
    ( cd android && gradle "$TASK" "${TASK_ARGS[@]}" --no-daemon )
elif [[ -f ../matrix_player/android/gradlew ]]; then
    sh ../matrix_player/android/gradlew -p android "$TASK" "${TASK_ARGS[@]}" --no-daemon
else
    printf 'build: no Gradle wrapper or system gradle found.\n' >&2
    printf '       Commit android/gradlew or install Gradle.\n' >&2
    exit 1
fi

if [[ "$VARIANT" == "debug" || "$VARIANT" == "release" ]]; then
    printf '\nbuild: APK(s) under android/app/build/outputs/apk/%s/\n' "$VARIANT"
fi
