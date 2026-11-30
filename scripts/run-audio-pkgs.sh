#!/bin/sh
L=~/sailfish/hadk/audio-pkgs.log; : > $L
for a in "--mw=libhybris --spec=rpm/libhybris.spec" "--mw=pulseaudio-modules-droid"; do
  ~/sailfish/sfossdk "cd \$ANDROID_ROOT && yes yes | rpm/dhd/helpers/build_packages.sh -o $a" >> $L 2>&1 || { echo "FAILED $a" >> $L; exit 1; }
done
echo ALLOK >> $L
