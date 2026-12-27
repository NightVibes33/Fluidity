#!/usr/bin/env bash
# Build and package Fluidity for a physical iOS device.
# The Xcode/iOS SDK is supplied by the Ubuntu ARM64 iDroid action in CI.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SCHEME="${SCHEME:-Fluidity}"
CONFIG="${CONFIG:-Release}"
SDK="${SDK:-iphoneos}"
ARCHS="${ARCHS:-arm64e}"
IPHONEOS_DEPLOYMENT_TARGET="${IPHONEOS_DEPLOYMENT_TARGET:-27.0}"
DERIVED="$ROOT/build/DerivedData"
PRODUCT_DIR="$DERIVED/Build/Products/${CONFIG}-iphoneos"
APP_PATH="$PRODUCT_DIR/Fluidity.app"
IPA_OUT="$ROOT/build/Fluidity-iPhone16-iOS27.0.1-24A446-unsigned.ipa"
PROFILE_MANIFEST="$ROOT/resources/device_profiles/iphone17,3-24a446.json"

case "$SDK" in
    iphoneos*) ;;
    *)
        echo "error: this script packages a physical-device IPA; SDK=$SDK" >&2
        exit 2
        ;;
esac

mkdir -p "$ROOT/build"

echo "==> xcodebuild ($SCHEME / $CONFIG / $SDK / $ARCHS)"
xcodebuild \
    -project Fluidity.xcodeproj \
    -scheme "$SCHEME" \
    -sdk "$SDK" \
    -configuration "$CONFIG" \
    -destination "generic/platform=iOS" \
    -jobs 1 \
    -derivedDataPath "$DERIVED" \
    ARCHS="$ARCHS" \
    IPHONEOS_DEPLOYMENT_TARGET="$IPHONEOS_DEPLOYMENT_TARGET" \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    build

if [[ ! -d "$APP_PATH" ]]; then
    echo "error: built app not found at $APP_PATH" >&2
    exit 1
fi

if [[ ! -f "$PROFILE_MANIFEST" ]]; then
    echo "error: iPhone 16 profile manifest not found at $PROFILE_MANIFEST" >&2
    exit 1
fi

# Keep the exact profile identity auditable in the generated IPA. The runtime
# uses the compiled profile/offset tables; this JSON is a provenance manifest.
mkdir -p "$APP_PATH/DeviceProfiles"
cp "$PROFILE_MANIFEST" "$APP_PATH/DeviceProfiles/iphone17,3-24a446.json"

STAGE="$(mktemp -d -t fluidity-ipa)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/Payload"
cp -R "$APP_PATH" "$STAGE/Payload/Fluidity.app"

rm -f "$IPA_OUT"
(cd "$STAGE" && zip -qry "$IPA_OUT" Payload)

test -s "$IPA_OUT"
echo "==> wrote $IPA_OUT"
