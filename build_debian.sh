FNM_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$FNM_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <fnm_version> <build_version> [architecture]"
    echo "Example: $0 1.39.0 1 arm64"
    echo "Example: $0 1.39.0 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, armhf, all"
    exit 1
fi

# Upstream tags have a "v" prefix (e.g. v1.39.0).
UPSTREAM_REPO="Schniz/fnm"
UPSTREAM_TAG="v${FNM_VERSION}"
UPSTREAM_URL="https://github.com/${UPSTREAM_REPO}/releases/download/${UPSTREAM_TAG}"

# Map a Debian architecture to upstream's asset name. Upstream publishes no
# i386, armel or riscv64 Linux build. fnm-arm32 is ARMv7 hard-float, which is
# what armhf is.
get_fnm_release() {
    local arch=$1
    case "$arch" in
        "amd64") echo "fnm-linux" ;;
        "arm64") echo "fnm-arm64" ;;
        "armhf") echo "fnm-arm32" ;;
        *)       echo "" ;;
    esac
}

# Depends per arch, measured on upstream's binaries:
# - amd64 is a static-pie executable and arm64 is statically linked: no
#   dependencies at all, so no Depends line (trap 41).
# - armhf is dynamic: libc.so.6 (+ librt, libpthread, libdl, libm, all from
#   libc6) and libgcc_s.so.1, glibc floor 2.18
#   (readelf --dyn-syms -W fnm | grep -o 'GLIBC_[0-9.]*' | sort -uV | tail -1),
#   so it runs on every suite.
get_depends() {
    case "$1" in
        "armhf") echo "libc6 (>= 2.18), libgcc-s1" ;;
        *)       echo "" ;;
    esac
}

# Upstream publishes no checksums file, but GitHub records each asset's
# sha256 in the release metadata: the download must match it.
verify_digest() {
    local file=$1 sum
    sum=$(sha256sum "$file" | cut -d' ' -f1)
    if ! curl -fsSL ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} \
            "https://api.github.com/repos/${UPSTREAM_REPO}/releases/tags/${UPSTREAM_TAG}" \
        | tr -d ' \n' | sed 's/"name":"/\n/g' \
        | grep -q "^${file}\".*\"digest\":\"sha256:${sum}\""; then
        echo "❌ $file does not match the sha256 digest GitHub records for it (or the API was unreachable; set GITHUB_TOKEN)"
        return 1
    fi
}

# Each zip holds a single "fnm" binary at the top level (no directory).
download_release() {
    local release=$1

    rm -rf "$release" || true
    rm -f "${release}.zip" || true

    if ! wget -q "${UPSTREAM_URL}/${release}.zip"; then
        echo "❌ Failed to download ${release}.zip"
        return 1
    fi

    if ! verify_digest "${release}.zip"; then
        rm -f "${release}.zip"
        return 1
    fi

    mkdir -p "$release"
    if ! unzip -q "${release}.zip" fnm -d "$release"; then
        echo "❌ Failed to extract ${release}.zip"
        return 1
    fi
    rm -f "${release}.zip"

    if [ ! -f "$release/fnm" ]; then
        echo "❌ Unexpected zip layout for $release (missing fnm binary)"
        return 1
    fi
    chmod +x "$release/fnm"
}

# Shell completions come from running fnm, and they are the same for every
# architecture, so they are generated once with the binary that runs on this
# machine (the arm binaries can't run in the amd64 build image).
generate_completions() {
    local native_arch native_release

    case "$(uname -m)" in
        x86_64)        native_arch=amd64 ;;
        aarch64|arm64) native_arch=arm64 ;;
        armv7l)        native_arch=armhf ;;
        *) echo "❌ No fnm binary runs on $(uname -m) to generate completions"; return 1 ;;
    esac
    native_release=$(get_fnm_release "$native_arch")

    if ! download_release "$native_release"; then
        echo "❌ Failed to download fnm to generate completions"
        return 1
    fi

    rm -rf completions
    if ! sh debian/gen-completions.sh "$native_release/fnm" completions; then
        echo "❌ Failed to generate shell completions"
        return 1
    fi
    rm -rf "$native_release"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local fnm_release

    fnm_release=$(get_fnm_release "$build_arch")
    if [ -z "$fnm_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, armhf"
        return 1
    fi

    echo "Building for architecture: $build_arch using $fnm_release"

    if ! download_release "$fnm_release"; then
        echo "❌ Failed to prepare fnm binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture.
    # The fixed ~griffo keeps it below a distro's own build of the same version.
    FULL_VERSION="$FNM_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "fnm-$build_arch" \
        --build-arg FNM_VERSION="$FNM_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg FNM_RELEASE="$fnm_release" \
        --build-arg FNM_DEPENDS="$(get_depends "$build_arch")"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "fnm-$build_arch")"
    if ! docker cp "$id:/fnm_$FULL_VERSION.deb" - > "./fnm_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./fnm_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$fnm_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

if ! generate_completions; then
    exit 1
fi

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building fnm $FNM_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # All supported architectures
    ARCHITECTURES=("amd64" "arm64" "armhf")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la fnm_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi

rm -rf completions
