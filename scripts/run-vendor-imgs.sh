#!/bin/sh
# Waits for the rebuild chain, then builds only the Android partitions the
# Sailfish port uses from Android: vendor_dlkm and system_dlkm (vendor and odm come from an Android 16 ROM).
while systemctl --user is-active -q sfos-chain; do sleep 60; done
H=~/sailfish/hadk
balooctl6 suspend >/dev/null 2>&1
cd ~/sailfish
HABUILD_NAME=sfos-hal HABUILD_PODMAN_ARGS="--memory 11g --memory-swap 44g --oom-score-adj 1000" ~/sailfish/habuild bash -c "source build/envsetup.sh >/dev/null 2>&1; lunch lineage_asteroids-bp4a-userdebug >/dev/null 2>&1; export USE_CCACHE=1; (time make -j4 vendor_dlkmimage system_dlkmimage) > /hadk/vendor-imgs.log 2>&1; echo EXIT=\$? >> /hadk/vendor-imgs.log; echo PEAK=\$(( \$(cat /sys/fs/cgroup/memory.peak) / 1048576 ))MB >> /hadk/vendor-imgs.log; grep -E \"^oom_kill \" /sys/fs/cgroup/memory.events >> /hadk/vendor-imgs.log" < /dev/null
balooctl6 resume >/dev/null 2>&1
echo "$(date) vendor images: $(grep "^EXIT=" $H/vendor-imgs.log)" >> ~/sailfish/build-history.log
