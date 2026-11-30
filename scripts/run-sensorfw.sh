#!/bin/sh
L=~/sailfish/hadk/sensorfw.log; : > $L
for s in rpm/sensorfw-qt5.spec rpm/sensorfw-qt5-binder.spec; do
  ~/sailfish/sfossdk "cd \$ANDROID_ROOT && yes yes | rpm/dhd/helpers/build_packages.sh -o --mw=sensorfw --spec=$s" >> $L 2>&1 || { echo "FAILED $s" >> $L; exit 1; }
done
echo ALLOK >> $L
