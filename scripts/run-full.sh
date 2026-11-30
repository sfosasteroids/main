#!/bin/sh
# Full rebuild after the pdx246 adoption (2026-11-22): Android side (kernel with
# CONFIG_LSM, patched init/apexd, droidmedia, Halium audio compat, dlkm images),
# then droid-hal, pdx246 middleware, droid-config, droidmedia/gst-droid,
# droid-hal-version, image. Stops at the first failure.
H=~/sailfish/hadk; log(){ echo "$(date) full: $*" >> ~/sailfish/build-history.log; }
sdk(){ name=$1; shift; ~/sailfish/sfossdk "cd \$ANDROID_ROOT && yes yes | rpm/dhd/helpers/build_packages.sh $*" > $H/$name.log 2>&1 || { log "$name failed"; exit 1; }; log "$name ok"; }
balooctl6 suspend >/dev/null 2>&1
cd ~/sailfish
HABUILD_NAME=sfos-hal HABUILD_PODMAN_ARGS="--memory 11g --memory-swap 44g --oom-score-adj 1000" ~/sailfish/habuild bash -c "source build/envsetup.sh >/dev/null 2>&1; lunch lineage_asteroids-bp4a-userdebug >/dev/null 2>&1; export USE_CCACHE=1; (time make -j4 hybris-hal libdroidmedia minimediaservice minisfservice libminisf vendor_dlkmimage system_dlkmimage) > /hadk/hybris-hal.log 2>&1; echo EXIT=\$? >> /hadk/hybris-hal.log; echo PEAK=\$(( \$(cat /sys/fs/cgroup/memory.peak) / 1048576 ))MB >> /hadk/hybris-hal.log" < /dev/null
balooctl6 resume >/dev/null 2>&1
grep -q "^EXIT=0" $H/hybris-hal.log || { log "hybris-hal failed"; exit 1; }
log "hybris-hal ok"
rm -rf $H/.mb2
sdk droid-hal -d
~/sailfish/run-mw-pdx246.sh || exit 1
sdk droid-config -c
sdk gg --gg
sdk version -v
~/sailfish/run-img.sh
grep -q "EXIT=0" <(tail -1 ~/sailfish/build-history.log) && log "all done" || log "image failed"
