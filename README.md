# Fluidity

Fluidity is a focused iOS app for tuning SpringBoard's app open/close animation
speed live. It uses the Terminus kernel exploit.

## Supported devices

Animation settings are available only on the exact device/build
pairs with a verified offset table:

| Device | iOS version | Build |
| --- | --- | --- |
| iPhone 16 (`iPhone17,3`) | 27.0.1 | `24A446` |
| iPhone Duo (`iPhone19,4`) | 27.1 | `24A94425` |
| iPhone 18 Pro (`iPhone19,2`) | 27.0.1 | `24A446` |
| iPhone 17 Pro (`iPhone18,1`) | 27.2.1 | `24B156` |

## Usage

1. Build and install `Fluidity.xcodeproj` on a supported device.
2. Choose the open and close animation speeds (`1.00x` is stock; lower values
   are slower and smoother, higher values are faster).
3. Tap **Apply to SpringBoard**.

Fluidity resolves KASLR, initializes the kernel read/write primitive, connects
to its in-process foreground worker, and uses RemoteCall to divide SpringBoard's
live `SBFluidSwitcherAnimationSettings` response values by the chosen speed. No
respring is required.

You can change values and apply again while Fluidity remains open. If an apply
fails, reboot before retrying. A log is written to `Documents/Fluidity.log` and
can be viewed from the Status section of the app.

## Building

- Open `Fluidity.xcodeproj` in Xcode and set your development team.
- The target builds for `arm64e` and iOS 27.0+.
- The kernelcache is downloaded on demand from Apple's firmware CDN by the
  vendored `libgrabkernel2` and cached under the app's Caches directory.

For the experimental fast CI path, run the **Build Fluidity iOS 27 IPA
(Ubuntu ARM64/iDroid)** workflow manually or push to `main`. It uses an
Ubuntu ARM64 GitHub runner plus the iDroid Xcode guest with the
`toolchain-xcode-27.3` toolchain, then uploads an unsigned IPA and its SHA-256
file. The same packaging command is available locally through `./build.sh` on
an environment that provides `xcodebuild` and the iOS SDK.

## Layout

- `Fluidity/FluidityApp.swift`, `ContentView.swift` — SwiftUI interface
- `Fluidity/FluidityRun.m`, `bridging_header.h` — apply pipeline and UI phases
- `Fluidity/remotecall/duo_milestone.{h,m}` — RemoteCall core and animation-speed logic
- `Fluidity/remotecall/duo_worker_io.{h,m}` — authenticated worker I/O
- `Fluidity/remotecall/offsets_24a94425.h` — exact target layouts, including
  the iPhone 16 legacy 39-bit RemoteCall row
- `sources/krw`, `sources/kaslr` — Terminus kernel read/write and KASLR recovery
- `resources/` — ANE HWX templates
- `third_party/` — libgrabkernel2 and partial (MIT)

The iPhone 16 row is accompanied by the pinned profile metadata in
`resources/device_profiles/iphone17,3-24a446.json`. The CI package copies that
manifest into `Fluidity.app/DeviceProfiles/` for auditability. The profile is
derived from the exact IPSW/kernelcache identity; RemoteCall execution still
needs a clean on-device validation run.

## Offset provenance

- [OffsetFinder2](https://github.com/c22dev/OffsetFinder2) regenerates the
  Terminus ANE/KRW target-profile row from an exact IPSW or kernelcache. It is
  useful for the carrier, scratch, and host-statistics fields, but it does not
  automatically discover every RemoteCall process/thread anchor.
- Terminus's `tools/remotecall_layout` probes are useful for compiling XNU
  structure layouts from a matching KDK. The iPhone 16 RemoteCall anchors in
  this app are the exact `iPhone17,3` / `24A446` row already carried by the
  Terminus fork, with the kernelcache identity pinned in the metadata above.

## Credits

Based on Terminus by 0xjohnny.

- 0xjohnny for the ANE kernel exploit
- ecc521 for the freed-page KASLR slide resolver
- forcequit for the RemoteCall work
- htrowii for ANE research
- weezerOSINT and Zword
- Alfie CG for libgrabkernel2
- opa334 for XPF and Dopamine
- wh1te4ever for darksword-kexploit-fun
- Siguza for libkrw

## License

Fluidity is licensed under the GNU General Public License 3.0. See
[`LICENSE.txt`](LICENSE.txt). Vendored dependencies keep their own licenses in
`third_party/`.
