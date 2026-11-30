# Building

The port is built with:
- the HADK Android tree (hybris-23.2), in an Ubuntu 24.04 container;
- the Sailfish Platform SDK 5.1.0.11, in a second container.

There is no 5.2 SDK. As pdx246 does, the 5.1.0.11 SDK builds a 5.2 image.

The scripts in [`../scripts`](../scripts) are the ones used for the port:
- they run everything in rootless podman under `~/sailfish`;
- `habuild` starts the Android build container (image from
  `Containerfile.habuild`);
- `sfossdk` starts the Platform SDK rootfs.

Paths in them (`~/sailfish/hadk` and so on) are that layout. Adjust them to
yours.

## Hardware

An Android 16 build needs a lot of RAM. On a 23 GB machine with a desktop
session running, use these settings so a global out-of-memory kill takes the
build and not your session:
- a memory cap of 8–11 GB on the container;
- a large swap file;
- `-j4`;
- `--oom-score-adj 1000`.

## 1. Android tree

```sh
mkdir -p ~/sailfish/hadk && cd ~/sailfish/hadk
repo init -u https://github.com/mer-hybris/android.git -b hybris-23.2 --depth=1 --git-lfs
mkdir -p .repo/local_manifests
cp <this repo>/local_manifests/asteroids.xml .repo/local_manifests/
repo sync -c -j8 --no-tags --no-clone-bundle --optimized-fetch --force-sync
```

Don't use `--fetch-submodules`: it checks out submodules that break `lunch`.

Apply mer-hybris's patches, then this port's patches:

```sh
~/sailfish/habuild hybris-patches/apply-patches.sh --mb
<this repo>/patches/apply.sh ~/sailfish/hadk
```

Then build the hybris HAL, droidmedia and the dlkm images:

```sh
HABUILD_PODMAN_ARGS="--memory 8g --memory-swap 44g --oom-score-adj 1000" ~/sailfish/habuild bash -c \
  'source build/envsetup.sh; lunch lineage_asteroids-bp4a-userdebug; make -j4 hybris-hal libdroidmedia minimediaservice minisfservice libminisf vendor_dlkmimage system_dlkmimage'
```

`make droidmedia` builds nothing with this droidmedia version, so name its
modules as above.

## 2. Packages (Platform SDK)

Set up the SDK with:
- tooling `SailfishOS-5.1.0.11`;
- target `nothing-asteroids-aarch64`.

Clone the packaging repos into the tree:
- `rpm/`: [droid-hal-asteroids](https://github.com/sfosasteroids/droid-hal-asteroids), with submodules;
- `hybris/droid-configs`: [droid-config-asteroids](https://github.com/sfosasteroids/droid-config-asteroids), with submodules;
- `hybris/droid-hal-version-asteroids`: [droid-hal-version-asteroids](https://github.com/sfosasteroids/droid-hal-version-asteroids).

Then, in the SDK (`~/sailfish/sfossdk`):

```sh
cd $ANDROID_ROOT
yes yes | rpm/dhd/helpers/build_packages.sh -d          # droid-hal
yes yes | rpm/dhd/helpers/build_packages.sh -c          # droid-config
yes yes | rpm/dhd/helpers/build_packages.sh -m          # middleware
yes yes | rpm/dhd/helpers/build_packages.sh --gg        # droidmedia, gst-droid
yes yes | rpm/dhd/helpers/build_packages.sh -v          # droid-hal-version
```

For a single middleware package from one of the sfosasteroids forks:

```sh
yes yes | rpm/dhd/helpers/build_packages.sh -o -N --mw=<url> --spec=rpm/<pkg>.spec
```

[`scripts/run-mw-pdx246.sh`](../scripts/run-mw-pdx246.sh) and
[`scripts/run-full.sh`](../scripts/run-full.sh) build the whole set in order.

The waydroid package needs its spec's patches applied to its upstream
submodule first. Use [`scripts/run-waydroid-pkg.sh`](../scripts/run-waydroid-pkg.sh);
plain `build_packages.sh` drops them.

## 3. Image

The image is built with `build_packages.sh -i` (see
[`scripts/run-img.sh`](../scripts/run-img.sh)). The SDK container needs
`--cap-add SYS_ADMIN --cap-add MKNOD`. mic also needs a patch to bind device
nodes instead of creating them, because rootless podman can't run `mknod`:
[`scripts/mic-baseimager-nomknod.py`](../scripts/mic-baseimager-nomknod.py).

The image build produces:
- the rootfs tarball `sfe-asteroids-<version>.tar.bz2`;
- `hybris-boot.img`.

## Installing (for developers)

The phone runs a LineageOS-based ROM (Evolution X 16, vendor `BP4A`) on both
slots. Sailfish OS lives on slot A:
- its rootfs is in `/data/.stowaways/sailfishos`, on a userdata formatted as
  plain ext4;
- the slot gets `hybris-boot.img` as boot;
- the ROM's `init_boot`, `vendor_boot` and `dtbo` stay on the slot. The
  ROM's recovery and fastbootd only start with those in place.

There is no installer yet.
