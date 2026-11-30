#!/bin/sh
# Builds lightsd (hybris/mw/lightsd) in the Platform SDK.
~/sailfish/sfossdk "cd \$ANDROID_ROOT && yes yes | rpm/dhd/helpers/build_packages.sh -o --mw=lightsd --spec=rpm/lightsd.spec"
