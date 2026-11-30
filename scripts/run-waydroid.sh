#!/bin/sh
# Builds Waydroid and its dependencies from pdx246's forks in hybris/mw, in the
# Platform SDK, with the steps of sailfishos-sony-pdx246 build-packages-sdk.sh
# (upstream_mw, waydroid, runner). Log: ~/sailfish/hadk/waydroid-build.log.
L=~/sailfish/hadk/waydroid-build.log
: > $L
sdk(){ echo "=== $(date +%T) $*" >> $L
  ~/sailfish/sfossdk "cd \$ANDROID_ROOT && $*" >> $L 2>&1 || { echo "=== FAILED: $*" >> $L; echo "$(date) waydroid FAILED at $*" >> ~/sailfish/build-history.log; exit 1; }; }
BP="yes yes | rpm/dhd/helpers/build_packages.sh"
clean(){ sdk "git -C hybris/mw/$1 submodule update -q --force upstream && git -C hybris/mw/$1/upstream clean -fdxq"; }
patches(){ sdk "cd hybris/mw/$1 && for p in \$(sed -n 's/^Patch[0-9]*:[[:space:]]*//p' $2); do echo applying \$p; git -C upstream apply ../rpm/\$p || exit 1; done"; }

clean dnsmasq-pdx246
sdk "$BP -o -N --mw=dnsmasq-pdx246 --spec=rpm/dnsmasq.spec"
clean dnsmasq-pdx246

clean gbinder-python
sdk "$BP -o -N --mw=gbinder-python --spec=rpm/gbinder-python.spec"
clean gbinder-python

clean waydroid-sensors
patches waydroid-sensors rpm/waydroid-sensors.spec
sdk "$BP -o -N --mw=waydroid-sensors --spec=rpm/waydroid-sensors.spec"
clean waydroid-sensors

sdk "git -C hybris/mw/waydroid/upstream checkout -q -f 1.6.3 && git -C hybris/mw/waydroid/upstream clean -fdxq"
patches waydroid rpm/waydroid.spec
sdk "$BP -o -N --mw=waydroid --spec=rpm/waydroid.spec"
sdk "git -C hybris/mw/waydroid/upstream checkout -q -f 1.6.3 && git -C hybris/mw/waydroid/upstream clean -fdxq"

sdk "$BP -o -N --mw=waydroid-runner --spec=rpm/waydroid-runner.spec"
echo "=== all done" >> $L
echo "$(date) waydroid ok" >> ~/sailfish/build-history.log
