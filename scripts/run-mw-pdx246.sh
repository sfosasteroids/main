#!/bin/sh
# Builds pdx246's middleware forks (checked out in hybris/mw by hand, see
# README) in the Platform SDK, like sailfishos-sony-pdx246 build-packages-sdk.sh.
L=~/sailfish/hadk/mw-pdx246.log
: > $L
step(){ echo "=== $(date +%T) $*" >> $L
  ~/sailfish/sfossdk "cd \$ANDROID_ROOT && yes yes | rpm/dhd/helpers/build_packages.sh -o $*" >> $L 2>&1 || { echo "$(date) mw-pdx246 FAILED at $*" >> ~/sailfish/build-history.log; exit 1; }; }
step --mw=libhybris --spec=rpm/libhybris.spec
step --mw=pulseaudio-modules-droid
step --mw=pulseaudio-modules-droid-hidl
step --mw=geoclue-providers-hybris --spec=rpm/geoclue-providers-hybris-binder.spec
step --mw=ofono-binder-plugin-ext-qti --spec=rpm/ofono-binder-plugin-ext-qti.spec
step --mw=libncicore --spec=rpm/libncicore.spec
step --mw=nfcd-binder-plugin --spec=rpm/nfcd-binder-plugin.spec
step --mw=droid-bthelper --spec=rpm/droid-bthelper.spec
step --mw=audiosystem-passthrough
step --mw=ngfd-plugin-droid-vibrator --spec=rpm/ngfd-plugin-droid-vibrator.spec
step --mw=lightsd --spec=rpm/lightsd.spec
echo "$(date) mw-pdx246 ok" >> ~/sailfish/build-history.log
