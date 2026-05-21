#!/usr/bin/env bash
# Locate all UHD installations and print cmake flags for each.

mapfile -t LIBS < <(find / -name "libuhd.so" 2>/dev/null | sort)

if [[ ${#LIBS[@]} -eq 0 ]]; then
    echo "No libuhd.so found on this system" >&2
    exit 1
fi

for LIB in "${LIBS[@]}"; do
    BUILD_DIR=$(dirname "$(dirname "$LIB")")
    SRC_INCLUDE=$(dirname "$BUILD_DIR")/include

    # Resolve the versioned symlink to get the actual version number
    VERSIONED=$(find "$(dirname "$LIB")" -name "libuhd.so.*.*.*" 2>/dev/null | head -1)
    VERSION=$(echo "$VERSIONED" | grep -oP '\d+\.\d+\.\d+' | head -1)
    [[ -z "$VERSION" ]] && VERSION="unknown"

    # Check whether an include dir actually exists at the expected location
    INCLUDE_OK="(not found)"
    [[ -d "$SRC_INCLUDE" ]] && INCLUDE_OK="$SRC_INCLUDE"

    echo "Version        : $VERSION"
    echo "UHD_BUILD_DIR  : $BUILD_DIR"
    echo "UHD_SRC_INCLUDE: $INCLUDE_OK"
    echo ""
    echo "cmake flags:"
    echo "  -DUHD_BUILD_DIR=$BUILD_DIR \\"
    echo "  -DUHD_SRC_INCLUDE=$INCLUDE_OK"
    echo "---"
done
