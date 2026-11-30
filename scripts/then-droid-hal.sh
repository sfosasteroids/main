#!/bin/sh
# Waits for the sfos-hal build; if it succeeded, packages droid-hal in the SDK.
while podman container exists sfos-hal; do sleep 60; done
grep -q "^EXIT=0" ~/sailfish/hadk/hybris-hal.log || { echo "$(date) hybris-hal failed, droid-hal not run" >> ~/sailfish/build-history.log; exit 1; }
rm -rf ~/sailfish/hadk/.mb2
~/sailfish/sfossdk "cd \$ANDROID_ROOT && rpm/dhd/helpers/build_packages.sh -d" > ~/sailfish/hadk/droid-hal.log 2>&1
rc=$?
echo "$(date) droid-hal packaging EXIT=$rc" >> ~/sailfish/build-history.log
