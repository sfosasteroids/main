# Sailfish OS for the Nothing Phone (3a) (asteroids)

A community port of [Sailfish OS](https://sailfishos.org) 5.2 to the Nothing
Phone (3a), codename **asteroids** (Qualcomm SM7635, "volcano").

It is built on the hybris-23.2 base (LineageOS 23.2, Android 16 QPR2,
`BP4A`). The device tree comes from NullDebris's LineageOS tree. The kernel
comes from the [Ubuntu Touch port](https://github.com/utasteroids)'s
halium-16.0 trees. Most of the middleware follows the
[Xperia 10 VI port (sailfishos-sony-pdx246)](https://github.com/sailfishos-sony-pdx246),
which is on the same base.

> **Status: work in progress, for developers.** There are no prebuilt images
> yet. Expect to build it yourself and to recover the phone with fastboot.

## What works

| Area | State |
|---|---|
| UI (lipstick, 120 Hz), touch, display, brightness | Works |
| Wi-Fi, hotspot | Works. The hotspot has a known connman firewall issue after Android container restarts. |
| Mobile data (IPv4/IPv6), VoLTE/IMS, calls on both SIMs, call audio | Works |
| SMS (incoming), USSD | Works. Outgoing SMS not tested. |
| Audio (speaker, earpiece, headset), Bluetooth | Works. Bluetooth pairing is only lightly tested. |
| Camera (all lenses, photo and video), video decoding | Works |
| Sensors (sensorfw over AIDL), haptics (RichTap over AIDL) | Works |
| NFC (ST21NFC over AIDL) | Works |
| USB developer mode | Works |
| Suspend | Works |
| Glyph lights | Works through `lightsd` (notifications), with a settings page |
| Fingerprint (under-display) | Not supported. Sailfish OS 5.2 has no UDFPS support. |
| GPS | Not tested yet |

### Android apps

There is no Jolla App Support here. Instead the port has its own Waydroid
setup that behaves like App Support:
- every Android app is a Sailfish OS app of its own, through lipstick's public
  `alien_manager` protocol, with its own window, cover and app-switcher entry;
- Android apps use the Sailfish keyboard;
- Android notifications arrive as Sailfish notifications;
- apps sleep when minimised or when the screen is off;
- calls, audio, haptics, battery and camera are wired to the host.

It uses no Jolla binaries. The pieces:

| Repo | What |
|---|---|
| [android_hardware_waydroid](https://github.com/sfosasteroids/android_hardware_waydroid) (`sailfish-alien`) | hwcomposer with per-app windows, task HAL 1.1, health and audio HALs |
| [waydroid](https://github.com/sfosasteroids/waydroid) (`asteroids`) | Waydroid packaging and patches |
| [waydroid-runner](https://github.com/sfosasteroids/waydroid-runner) (`asteroids`) | Session, launcher integration and starting screen |
| [waydroid-keyboard-bridge](https://github.com/sfosasteroids/waydroid-keyboard-bridge) | Sailfish keyboard, display state and call audio for Android (C daemon) |
| [waydroid-sailfish-keyboard](https://github.com/sfosasteroids/waydroid-sailfish-keyboard) | The Android side of the bridge (input method, system glue) |
| [waydroid-sailfish-overlay](https://github.com/sfosasteroids/waydroid-sailfish-overlay) | The Android parts above, prebuilt, mounted over Waydroid's images. The Android patches and build scripts are under `android/`. |
| [waydroid-asteroids-overlay](https://github.com/sfosasteroids/waydroid-asteroids-overlay) | This phone's display cutout and status-bar band for Android |

An overview and the parity checklist against App Support are in
[docs/waydroid.md](docs/waydroid.md).

## Repositories

| Repo | Branch | What |
|---|---|---|
| **main** (this repo) | `main` | Local manifest, AOSP patches, build scripts, docs |
| [droid-config-asteroids](https://github.com/sfosasteroids/droid-config-asteroids) | `main` | droid-config: sparse files, patterns, kickstart |
| [droid-hal-asteroids](https://github.com/sfosasteroids/droid-hal-asteroids) | `main` | droid-hal packaging (`rpm/` of the tree) |
| [droid-hal-version-asteroids](https://github.com/sfosasteroids/droid-hal-version-asteroids) | `main` | droid-hal-version |
| [android_device_nothing_asteroids](https://github.com/sfosasteroids/android_device_nothing_asteroids) | `sailfish` | Device tree (fork of NullDebris's) |
| [android_hardware_nothing](https://github.com/sfosasteroids/android_hardware_nothing) | `sailfish` | hardware/nothing |
| [kernel-nothing-sm7635](https://github.com/sfosasteroids/kernel-nothing-sm7635), [-modules](https://github.com/sfosasteroids/kernel-nothing-sm7635-modules), [-devicetrees](https://github.com/sfosasteroids/kernel-nothing-sm7635-devicetrees) | `sailfish` | Kernel, vendor modules, device trees (`halium-16.0` is the Ubuntu Touch state) |
| [hybris-boot](https://github.com/sfosasteroids/hybris-boot) | `asteroids` | Partition map and USB peripheral mode in the initrd |
| [libhybris](https://github.com/sfosasteroids/libhybris), [libhybris-source](https://github.com/sfosasteroids/libhybris-source) | `asteroids` | Zero-initialised bionic heap allocations |
| [libgbinder](https://github.com/sfosasteroids/libgbinder) | `asteroids` | Nested calls through binder-bridge (Waydroid camera) |
| [gbinder-python](https://github.com/sfosasteroids/gbinder-python) | `asteroids` | `read_byte_array()` fix |
| [pulseaudio-modules-droid](https://github.com/sfosasteroids/pulseaudio-modules-droid) | `asteroids` | Route and mix-port fixes, BLE device types |
| [audiosystem-passthrough](https://github.com/sfosasteroids/audiosystem-passthrough) | `asteroids` | AIDL IQcRilAudio (call audio) |
| [ngfd-plugin-droid-vibrator](https://github.com/sfosasteroids/ngfd-plugin-droid-vibrator) | `asteroids` | AIDL IVibrator backend |
| [droid-bthelper](https://github.com/sfosasteroids/droid-bthelper) | `asteroids` | Waits for the audio HAL instead of polling |
| [lightsd](https://github.com/sfosasteroids/lightsd) | `main` | Notification light daemon (Glyph) |

The other middleware (ofono-binder-plugin-ext-qti, geoclue-providers-hybris,
libncicore, nfcd-binder-plugin, dnsmasq) comes unmodified from
sailfishos-sony-pdx246, pinned as in its `sailfish.xml`.

The vendor blobs come from
[NullDebris/proprietary_vendor_nothing_asteroids](https://gitlab.com/NullDebris/proprietary_vendor_nothing_asteroids)
and are not redistributed here.

## Building

See [docs/building.md](docs/building.md).

## Credits

This port builds on:
- the mer-hybris and Sailfish OS developers;
- the [sailfishos-sony-pdx246](https://github.com/sailfishos-sony-pdx246) port;
- NullDebris's LineageOS bring-up for the Nothing Phone (3a);
- the [Ubuntu Touch asteroids port](https://github.com/utasteroids);
- the Waydroid and Halium projects.

Each repository keeps its own licence.
