#!/bin/sh
# Builds the Sailfish OS image (build_packages.sh -i) in the Platform SDK.
# mic mounts proc/sys/dev in its chroot: CAP_SYS_ADMIN inside the user namespace.
# A previous image of the same name: mic will not overwrite it.
podman unshare rm -rf ~/sailfish/hadk/SailfishOScommunity-release-5.2.0.22-asteroids-asteroids1
SFOSSDK_PODMAN_ARGS="--cap-add SYS_ADMIN --cap-add MKNOD" ~/sailfish/sfossdk "cd \$ANDROID_ROOT && export RELEASE=5.2.0.22 EXTRA_NAME=-asteroids1 && yes yes | rpm/dhd/helpers/build_packages.sh -i" > ~/sailfish/hadk/image.log 2>&1
rc=$?
grep -aE "^Error|resolver problem" ~/sailfish/hadk/image.log | grep -qv "%pack script" && rc=1
echo "$(date) image build EXIT=$rc" >> ~/sailfish/build-history.log
