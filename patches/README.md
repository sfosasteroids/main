# AOSP patches

These patches go on top of mer-hybris's
[hybris-patches](https://github.com/mer-hybris/hybris-patches) (hybris-23.2).
Apply them with `apply.sh <ANDROID_ROOT>`. Each directory is a project path
in the tree.

| Project | Patch | Why |
|---|---|---|
| system/core | 0001 init: default mount namespace and linkerconfig | `SetupMountNamespaces()` is disabled on hybris. Without this patch the post-fs-data linker configuration is never generated, so nothing started after post-fs-data can link against APEX libraries. From sailfishos-sony-pdx246. |
| system/core | 0002 init: kill a service's process group | Stopping a service killed only its main process. The rest of the group kept running: Qualcomm's `early_eth.sh` polled every 50 ms forever and cost about 6 h of CPU per 60 h. |
| system/apex | 0001 apexd: decompressed APEX and SELinux | From sailfishos-sony-pdx246. |
| frameworks/av | 0001 Camera: expose the physical cameras of logical multi-cameras | All lenses available to droidmedia (camera API1). From sailfishos-sony-pdx246. |
| external/droidmedia | 0002–0004 | Qualcomm NV12 decoder output layout (stride, slice height), for correct video colours. From sailfishos-sony-pdx246. 0001 is already in the `android16-qpr2` branch. |

The device tree, hardware/nothing, hybris-boot and kernel changes are not
patches here. They are branches of the sfosasteroids forks that
`local_manifests/asteroids.xml` points at.
