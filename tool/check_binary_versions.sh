#!/bin/sh
# Check shipped binaries embed the rapier3d version pinned in Cargo.lock.
# Wire into CI after building/fetching prebuilt binaries:
#   sh tool/check_binary_versions.sh
# Exits non-zero on mismatch. Note: this checks the rapier3d version
# string only, not symbol freshness.
set -u
cd "$(dirname "$0")/.."

expected=$(awk '/^name = "rapier3d"$/{getline; gsub(/version = "|"/,""); print; exit}' native/rapier_ffi/Cargo.lock)
if [ -z "$expected" ]; then echo "rapier3d not found in Cargo.lock"; exit 2; fi
echo "Cargo.lock rapier3d: $expected"

fail=0
check() {
  f="$1"
  [ -f "$f" ] || { echo "SKIP (missing): $f"; return; }
  # rapier3d::VERSION is formatted at runtime, so match the embedded
  # cargo registry path "rapier3d-<version>/" instead.
  found=$(strings "$f" 2>/dev/null | grep -Eo 'rapier3d-[0-9]+\.[0-9]+\.[0-9]+' | head -1 | sed 's/rapier3d-//')
  if [ -z "$found" ]; then
    echo "WARN (no version string): $f"
  elif [ "$found" = "$expected" ]; then
    echo "OK   $found  $f"
  else
    echo "FAIL $found != $expected  $f"; fail=1
  fi
}

check prebuilt/rapier_ffi.dll
check android/src/main/jniLibs/arm64-v8a/librapier_ffi.so
check android/src/main/jniLibs/armeabi-v7a/librapier_ffi.so
check android/src/main/jniLibs/x86_64/librapier_ffi.so
check web/rapier_ffi.wasm
for f in ios/rapier_physics/rapier_ffi.xcframework/*/librapier_ffi.a \
         macos/rapier_physics/rapier_ffi.xcframework/*/librapier_ffi_macos.a; do
  check "$f"
done
exit $fail
