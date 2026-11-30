#!/bin/sh
# Waits for sfos-full, then rebuilds droid-config and the image.
true
~/sailfish/sfossdk "cd \$ANDROID_ROOT && yes yes | rpm/dhd/helpers/build_packages.sh -c" > ~/sailfish/hadk/droid-config.log 2>&1 || { echo "$(date) cfg-img: droid-config failed" >> ~/sailfish/build-history.log; exit 1; }
echo "$(date) cfg-img: droid-config ok" >> ~/sailfish/build-history.log
~/sailfish/run-img.sh
