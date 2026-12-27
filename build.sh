#!/usr/bin/env bash
# Build an unsigned arm64e iOS 27 IPA through the iDroid Xcode guest.
#
# Result:
#   build/Fluidity-iPhone16-iOS27.0.1-24A446-unsigned.ipa

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"

export SCHEME="${SCHEME:-Fluidity}"
export CONFIG="${CONFIG:-Release}"
export SDK="${SDK:-iphoneos}"
export ARCHS="${ARCHS:-arm64e}"
export IPHONEOS_DEPLOYMENT_TARGET="${IPHONEOS_DEPLOYMENT_TARGET:-27.0}"

exec "$ROOT/scripts/build.sh"
